`timescale 1ns/1ps
// adt7420_model.sv - a testbench model of the ADT7420's I2C interface:
// a target at address ADDR with a register pointer, the temperature in
// registers 0 and 1 and the ID (0xCB) in register 0x0B. It can stretch
// the clock after its address, and it checks standard-mode timing.
module adt7420_model #(
  parameter logic [6:0] ADDR = 7'h4B
) (
  input  logic scl,          // the bus, after the pull-ups
  input  logic sda,
  output logic scl_o,        // open drain: 0 pulls low, 1 releases
  output logic sda_o
);
  logic [7:0]  regs [16];
  int unsigned errors = 0, stretch_ns = 0;
  initial begin
    foreach (regs[i]) regs[i] = 8'h00;
    regs[4'hB] = 8'hCB;
    scl_o = 1'b1;
    sda_o = 1'b1;
  end

  // degrees C, stored as the chip does in 13-bit mode
  task automatic set_temp(input real c);
    logic signed [12:0] t13 = 13'($rtoi(c * 16.0));
    {regs[0], regs[1]} = {t13, 3'b000};
  endtask

  // ---- standard-mode timing: SCL low >= 4.7 us, high >= 4.0 us ----
  realtime t_fall = 0, t_rise = 0;
  always @(negedge scl) begin
    if (t_rise > 0 && $realtime - t_rise < 4000.0) begin
      errors++; $display("ERROR: SCL high for only %0t", $realtime - t_rise);
    end
    t_fall = $realtime;
  end
  always @(posedge scl) begin
    if (t_fall > 0 && $realtime - t_fall < 4700.0) begin
      errors++; $display("ERROR: SCL low for only %0t", $realtime - t_fall);
    end
    t_rise = $realtime;
  end

  // ---- the protocol ----
  typedef enum {IDLE, ADDR_B, PTR_B, WDATA_B, RDATA_B} mode_e;
  mode_e      mode = IDLE;
  logic [7:0] sh, ptr = '0;
  int         bitn;
  logic       master_ack, just_addressed = 1'b0;

  // START. bitn starts at -1 because the master then pulls SCL low once
  // before the first bit, and every falling edge of SCL counts a bit.
  always @(negedge sda) if (scl === 1'b1) begin
    mode = ADDR_B; bitn = -1; sda_o = 1'b1;
  end
  always @(posedge sda) if (scl === 1'b1) begin       // STOP
    mode = IDLE; sda_o = 1'b1;
  end

  always @(posedge scl) if (mode != IDLE) begin
    if (bitn == 8 && mode == RDATA_B) master_ack = !sda;   // 0 = ACK
    else if (bitn < 8 && mode != RDATA_B) sh = {sh[6:0], sda};
  end

  always @(negedge scl) if (mode != IDLE) begin
    if (bitn < 7) begin
      bitn++;
      if (mode == RDATA_B) begin sda_o = sh[7]; sh = sh << 1; end
    end else if (bitn == 7) begin                    // a byte has ended
      bitn = 8;
      just_addressed = (mode == ADDR_B);
      case (mode)
        ADDR_B:  if (sh[7:1] == ADDR) sda_o = 1'b0;  // acknowledge
                 else mode = IDLE;                   // not for us
        PTR_B:   begin ptr = sh; sda_o = 1'b0; end
        WDATA_B: begin regs[ptr[3:0]] = sh; ptr++; sda_o = 1'b0; end
        default: sda_o = 1'b1;                       // let the master ACK
      endcase
    end else begin                                   // after the ACK bit
      bitn  = 0;
      sda_o = 1'b1;
      case (mode)
        ADDR_B: begin
          if (sh[0]) begin mode = RDATA_B; master_ack = 1'b1; end
          else mode = PTR_B;
        end
        PTR_B:   mode = WDATA_B;
        default: ;
      endcase
      if (mode == RDATA_B) begin
        if (master_ack) begin                        // send the next byte
          sh = regs[ptr[3:0]]; ptr++;
          sda_o = sh[7]; sh = sh << 1;
        end else mode = IDLE;                        // NACK: finished
      end
      if (stretch_ns > 0 && bitn == 0 && just_addressed) begin
        scl_o = 1'b0;                                // clock stretching
        #(stretch_ns);
        scl_o = 1'b1;
      end
    end
  end
endmodule
