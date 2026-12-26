// uart_la.sv - Project 16: a small logic analyzer with a UART port.
// It records W probe signals into block RAM, around a trigger, and sends
// the samples to a computer on request. It works with any FPGA and any
// tool flow, which makes it the open-flow answer to a vendor ILA.
//
// Commands (one letter, then little-endian 16-bit arguments):
//   M lo hi   trigger mask: which probe bits the trigger looks at
//   V lo hi   trigger value: what those bits must be
//   D lo hi   sample every (D + 1) clocks
//   A         arm: start recording and wait for the trigger
//   S         status: replies '0' idle, '1' armed, '2' triggered, '3' done
//   R         read: replies 2 x 2**AW bytes, oldest sample first
// M, V, D and A reply 'K'. The trigger fires when the masked probes
// become equal to the value (not while they stay equal); a mask of 0
// fires at once. A quarter of the buffer holds samples from before the
// trigger.
module uart_la #(
  parameter int unsigned CLK_HZ = 100_000_000,
  parameter int unsigned BAUD   = 115_200,
  parameter int unsigned W      = 16,        // probe width, at most 16
  parameter int unsigned AW     = 10         // 2**AW samples
) (
  input  logic         clk,
  input  logic         rst,
  input  logic [W-1:0] probes,
  input  logic         rx,
  output logic         tx
);
  localparam int unsigned DEPTH = 2**AW;
  localparam int unsigned PRE   = DEPTH / 4;  // samples before the trigger

  // ------------------------------------------------------------ UART
  logic       tick16, rx_valid, tx_valid = 1'b0, tx_ready;
  logic [7:0] rx_data, tx_data = '0;
  baud_gen #(.CLK_HZ(CLK_HZ), .RATE(BAUD * 16)) u_baud (
    .clk(clk), .rst(rst), .tick(tick16));
  uart_rx u_rx (.clk(clk), .rst(rst), .tick16(tick16), .rx(rx),
                .data(rx_data), .valid(rx_valid), .frame_err());
  uart_tx u_tx (.clk(clk), .rst(rst), .tick16(tick16), .data(tx_data),
                .valid(tx_valid), .ready(tx_ready), .tx(tx));

  // ------------------------------------------------------- recording
  typedef enum logic [1:0] {IDLE, ARMED, TRIGGERED, DONE} cap_e;
  cap_e          cap = IDLE;
  logic [15:0]   mask = '0, value = '0, div = '0, div_cnt = '0;
  logic [AW-1:0] wp = '0, trig_addr = '0;
  logic [AW:0]   n_pre = '0, n_post = '0;   // samples so far
  logic          match, match_prev = 1'b0, sample, arm;
  logic [W-1:0]  probes_q = '0;              // registered: one clock late

  always_ff @(posedge clk) probes_q <= probes;
  assign match  = ((16'(probes_q) ^ value) & mask) == '0;
  assign sample = (div_cnt == div);

  always_ff @(posedge clk) begin
    if (rst) begin
      cap <= IDLE;
    end else begin
      div_cnt <= sample ? '0 : div_cnt + 1'b1;
      if (sample) match_prev <= match;
      case (cap)
        IDLE: if (arm) begin
          cap   <= ARMED;
          n_pre <= '0;
          div_cnt <= '0;
          match_prev <= 1'b1;                // a match already true at
        end                                   // arm time is not an edge
        ARMED: if (sample) begin
          wp <= wp + 1'b1;
          if (n_pre != (AW+1)'(PRE)) n_pre <= n_pre + 1'b1;
          else if (mask == '0 || (match && !match_prev)) begin  // trigger
            cap       <= TRIGGERED;
            trig_addr <= wp;
            n_post    <= '0;
          end
        end
        TRIGGERED: if (sample) begin
          wp     <= wp + 1'b1;
          n_post <= n_post + 1'b1;
          if (n_post == (AW+1)'(DEPTH - PRE - 2)) cap <= DONE;
        end
        DONE: if (arm) begin
          cap   <= ARMED;
          n_pre <= '0;
          match_prev <= 1'b1;
        end
      endcase
    end
  end

  // ------------------------------------------------------ sample RAM
  logic          rd_en;
  logic [AW-1:0] rd_addr;
  logic [W-1:0]  rd_data;
  ram_sdp #(.DW(W), .AW(AW)) u_ram (
    .clk(clk),
    .we(sample && (cap == ARMED || cap == TRIGGERED)),
    .waddr(wp), .wdata(probes_q),
    .re(rd_en), .raddr(rd_addr), .rdata(rd_data));

  // ------------------------------------------------- command handling
  typedef enum logic [3:0] {C_CMD, C_ARG0, C_ARG1, C_ACK, C_SEND,
                            C_RD, C_RD_LO, C_RD_HI} cmd_e;
  cmd_e          cs = C_CMD;
  logic [7:0]    cmd = '0, arg_lo = '0;
  logic [AW:0]   rd_n = '0;                  // samples sent so far

  assign arm   = (cs == C_ACK) && (cmd == "A") && tx_ready && !tx_valid;
  assign rd_en = (cs == C_RD);

  always_ff @(posedge clk) begin
    if (tx_valid && tx_ready) tx_valid <= 1'b0;
    if (rst) begin
      cs       <= C_CMD;
      tx_valid <= 1'b0;
      div      <= '0;
      mask     <= '0;
      value    <= '0;
    end else begin
      case (cs)
        C_CMD: if (rx_valid) begin
          cmd <= rx_data;
          case (rx_data)
            "M", "V", "D": cs <= C_ARG0;
            "A":           cs <= C_ACK;
            "S":           cs <= C_SEND;
            "R":           begin
                             cs      <= C_RD;
                             rd_n    <= '0;
                             rd_addr <= trig_addr - AW'(PRE);
                           end
            default:       cs <= C_CMD;      // ignore anything else
          endcase
        end
        C_ARG0: if (rx_valid) begin arg_lo <= rx_data; cs <= C_ARG1; end
        C_ARG1: if (rx_valid) begin
          case (cmd)
            "M": mask  <= {rx_data, arg_lo};
            "V": value <= {rx_data, arg_lo};
            default: div <= {rx_data, arg_lo};
          endcase
          cs <= C_ACK;
        end
        C_ACK: if (tx_ready && !tx_valid) begin
          tx_data  <= "K";
          tx_valid <= 1'b1;
          cs       <= C_CMD;
        end
        C_SEND: if (tx_ready && !tx_valid) begin
          tx_data  <= 8'("0") + 8'(cap);
          tx_valid <= 1'b1;
          cs       <= C_CMD;
        end
        C_RD: cs <= C_RD_LO;                 // RAM read takes one clock
        C_RD_LO: if (tx_ready && !tx_valid) begin
          tx_data  <= 8'(16'(rd_data));
          tx_valid <= 1'b1;
          cs       <= C_RD_HI;
        end
        C_RD_HI: if (tx_ready && !tx_valid) begin
          tx_data  <= 8'(16'(rd_data) >> 8);
          tx_valid <= 1'b1;
          rd_addr  <= rd_addr + 1'b1;
          rd_n     <= rd_n + 1'b1;
          cs <= (rd_n == (AW+1)'(DEPTH - 1)) ? C_CMD : C_RD;
        end
        default: cs <= C_CMD;
      endcase
    end
  end
endmodule
