// rv32i_core.sv - Project 18: a small RV32I processor, written to be read.
// Multi-cycle: FETCH reads an instruction, EXEC decodes and executes it,
// MEM does the data access of a load or store. No pipeline, no caches,
// no interrupts and no CSRs. FENCE is a no-op; ECALL, EBREAK and any
// instruction it does not know stop the core with trap = 1.
//
// The bus: the core holds mem_valid high with a stable address until the
// memory or peripheral answers with mem_ready for one clock. mem_wstrb is
// 0 for a read and has one bit per byte lane for a write.
module rv32i_core #(
  parameter logic [31:0] RESET_PC = 32'h0000_0000
) (
  input  logic        clk,
  input  logic        rst,
  output logic        mem_valid,
  output logic [31:0] mem_addr,
  output logic [31:0] mem_wdata,
  output logic [3:0]  mem_wstrb,
  input  logic        mem_ready,
  input  logic [31:0] mem_rdata,
  output logic        trap
);
  // ---------------------------------------------------------- opcodes
  localparam logic [6:0] OP_LUI    = 7'b0110111, OP_AUIPC = 7'b0010111,
                         OP_JAL    = 7'b1101111, OP_JALR  = 7'b1100111,
                         OP_BRANCH = 7'b1100011, OP_LOAD  = 7'b0000011,
                         OP_STORE  = 7'b0100011, OP_IMM   = 7'b0010011,
                         OP_REG    = 7'b0110011, OP_FENCE = 7'b0001111;

  typedef enum logic [1:0] {FETCH, EXEC, MEM, HALT} state_t;
  state_t      state;
  logic [31:0] pc, instr = 32'h0000_0013;   // starts as a NOP (ADDI x0)
  logic [31:0] rf [32];                     // x0 is never written

  // ---------------------------------------------------------- decode
  logic [6:0]  opcode;
  logic [4:0]  rd, rs1, rs2;
  logic [2:0]  f3;
  logic        f7_5;                         // instr[30]: SUB, SRA, SRAI
  logic [31:0] imm_i, imm_s, imm_b, imm_u, imm_j, x1v, x2v;

  assign opcode = instr[6:0];
  assign rd     = instr[11:7];
  assign f3     = instr[14:12];
  assign rs1    = instr[19:15];
  assign rs2    = instr[24:20];
  assign f7_5   = instr[30];
  assign imm_i  = {{20{instr[31]}}, instr[31:20]};
  assign imm_s  = {{20{instr[31]}}, instr[31:25], instr[11:7]};
  assign imm_b  = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8],
                   1'b0};
  assign imm_u  = {instr[31:12], 12'b0};
  assign imm_j  = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21],
                   1'b0};
  assign x1v    = (rs1 == 5'd0) ? '0 : rf[rs1];
  assign x2v    = (rs2 == 5'd0) ? '0 : rf[rs2];

  // ---------------------------------------------------------- ALU
  logic [31:0] op2, alu;
  logic [4:0]  shamt;
  assign op2   = (opcode == OP_REG) ? x2v : imm_i;
  assign shamt = op2[4:0];

  always_comb begin
    unique case (f3)
      3'd0: alu = (opcode == OP_REG && f7_5) ? x1v - op2 : x1v + op2;
      3'd1: alu = x1v << shamt;
      3'd2: alu = {31'b0, $signed(x1v) < $signed(op2)};
      3'd3: alu = {31'b0, x1v < op2};
      3'd4: alu = x1v ^ op2;
      3'd5: alu = f7_5 ? 32'($signed(x1v) >>> shamt) : x1v >> shamt;
      3'd6: alu = x1v | op2;
      3'd7: alu = x1v & op2;
    endcase
  end

  // ---------------------------------------------------------- branches
  logic take;
  always_comb begin
    unique case (f3)
      3'd0:    take = x1v == x2v;                          // BEQ
      3'd1:    take = x1v != x2v;                          // BNE
      3'd4:    take = $signed(x1v) <  $signed(x2v);        // BLT
      3'd5:    take = $signed(x1v) >= $signed(x2v);        // BGE
      3'd6:    take = x1v <  x2v;                          // BLTU
      3'd7:    take = x1v >= x2v;                          // BGEU
      default: take = 1'b0;
    endcase
  end

  // ---------------------------------------------------------- loads, stores
  logic [31:0] ls_addr, ld_shift, ld_val;
  logic [3:0]  st_strb;
  assign ls_addr  = x1v + ((opcode == OP_STORE) ? imm_s : imm_i);
  assign st_strb  = (f3[1:0] == 2'd0) ? 4'b0001 << ls_addr[1:0] :
                    (f3[1:0] == 2'd1) ? 4'b0011 << ls_addr[1:0] : 4'b1111;
  assign ld_shift = mem_rdata >> {mem_addr[1:0], 3'b000};
  always_comb begin
    unique case (f3)
      3'd0:    ld_val = {{24{ld_shift[7]}},  ld_shift[7:0]};     // LB
      3'd1:    ld_val = {{16{ld_shift[15]}}, ld_shift[15:0]};    // LH
      3'd4:    ld_val = {24'b0, ld_shift[7:0]};                  // LBU
      3'd5:    ld_val = {16'b0, ld_shift[15:0]};                 // LHU
      default: ld_val = ld_shift;                                // LW
    endcase
  end

  // ---------------------------------------------------------- the sequence
  logic [31:0] pc4;
  assign pc4 = pc + 32'd4;

  // ---------------------------------------------------------- write-back
  // One write port, in a block of its own, so that the tools build the
  // register file from small RAMs (LUTRAM) rather than 1,024 flip-flops.
  logic        rd_we;
  logic [31:0] rd_val;
  always_comb begin
    unique case (opcode)
      OP_LUI:          rd_val = imm_u;
      OP_AUIPC:        rd_val = pc + imm_u;
      OP_JAL, OP_JALR: rd_val = pc4;
      OP_LOAD:         rd_val = ld_val;
      default:         rd_val = alu;                    // OP_IMM, OP_REG
    endcase
    unique case (state)
      EXEC:    rd_we = opcode == OP_LUI || opcode == OP_AUIPC ||
                       opcode == OP_JAL || opcode == OP_JALR ||
                       opcode == OP_IMM || opcode == OP_REG;
      MEM:     rd_we = mem_ready && opcode == OP_LOAD;
      default: rd_we = 1'b0;
    endcase
  end
  always_ff @(posedge clk)
    if (rd_we && rd != 5'd0) rf[rd] <= rd_val;

  task automatic next(input logic [31:0] npc);  // go and fetch npc
    pc        <= npc;
    mem_addr  <= npc;
    mem_wstrb <= 4'b0000;
    mem_valid <= 1'b1;
    state     <= FETCH;
  endtask

  always_ff @(posedge clk) begin
    if (rst) begin
      state     <= FETCH;
      pc        <= RESET_PC;
      mem_addr  <= RESET_PC;
      mem_wstrb <= 4'b0000;
      mem_valid <= 1'b1;
      trap      <= 1'b0;
    end else begin
      unique case (state)
        FETCH: if (mem_ready) begin
          instr     <= mem_rdata;
          mem_valid <= 1'b0;
          state     <= EXEC;
        end

        EXEC: unique case (opcode)
          OP_LUI, OP_AUIPC, OP_IMM, OP_REG, OP_FENCE: next(pc4);
          OP_JAL:    next(pc + imm_j);
          OP_JALR:   next((x1v + imm_i) & ~32'd1);
          OP_BRANCH: next(take ? pc + imm_b : pc4);
          OP_LOAD, OP_STORE: begin
            mem_addr  <= ls_addr;
            mem_wdata <= x2v << {ls_addr[1:0], 3'b000};
            mem_wstrb <= (opcode == OP_STORE) ? st_strb : 4'b0000;
            mem_valid <= 1'b1;
            state     <= MEM;
          end
          default: begin trap <= 1'b1; state <= HALT; end  // incl. SYSTEM
        endcase

        MEM: if (mem_ready) next(pc4);          // a load writes rd above

        HALT: mem_valid <= 1'b0;
      endcase
    end
  end
endmodule
