// i2c_master.sv - I2C bit and byte engine with clock stretching.
// One command at a time: START (or repeated start), STOP, WRITE a byte
// and read the acknowledge, or READ a byte and send ACK or NACK.
// The pins are open drain: *_o = 0 pulls the line low, 1 releases it.
module i2c_master #(
  parameter int unsigned QUARTER = 250   // clocks per quarter SCL period
) (
  input  logic       clk,
  input  logic       rst,
  // command interface
  input  logic       cmd_valid,
  input  logic [1:0] cmd,               // see cmd_e below
  input  logic [7:0] wdata,             // byte to write
  input  logic       send_ack,          // READ: 1 = ACK, 0 = NACK (last)
  output logic       ready,             // can take a command
  output logic [7:0] rdata,             // byte read
  output logic       got_ack,           // WRITE: the target acknowledged
  output logic       done,              // one clock, command finished
  // the bus
  output logic       scl_o,
  input  logic       scl_i,
  output logic       sda_o,
  input  logic       sda_i
);
  typedef enum logic [1:0] {START, STOP, WRITE, READ} cmd_e;

  logic [$clog2(QUARTER)-1:0] cnt = '0;
  logic [1:0] phase = '0;               // four quarters per bit
  logic [3:0] bitn  = '0;               // 9 bits per byte: 8 + ack
  logic [7:0] sh    = '0;
  cmd_e       cur   = START;
  logic       busy  = 1'b0, ack_sel = 1'b0;

  // SCL and SDA are only sampled at known moments, so a two-flop
  // synchronizer on each input is all the clock domain care they need.
  logic scl_s, sda_s;
  sync_2ff #(.INIT(1'b1)) u_scl (.clk(clk), .async_in(scl_i),
                                 .sync_out(scl_s));
  sync_2ff #(.INIT(1'b1)) u_sda (.clk(clk), .async_in(sda_i),
                                 .sync_out(sda_s));

  assign ready = !busy;

  // Each tick ends one quarter; the case below says what starts next.
  // In the quarter after SCL is released (phase 2), the count waits at 0
  // until SCL really is high: a target may hold it low (clock
  // stretching), and the high time must be counted from when it rises.
  logic tick, stretched;
  assign stretched = (phase == 2'd2) && !scl_s;
  assign tick      = (cnt == $bits(cnt)'(QUARTER - 1));

  always_ff @(posedge clk) begin
    done <= 1'b0;
    if (rst) begin
      busy  <= 1'b0;
      scl_o <= 1'b1;
      sda_o <= 1'b1;
    end else if (!busy) begin
      if (cmd_valid) begin
        busy    <= 1'b1;
        cur     <= cmd_e'(cmd);
        sh      <= wdata;
        ack_sel <= send_ack;
        phase   <= '0;
        bitn    <= '0;
        cnt     <= '0;
      end
    end else begin
      cnt <= (tick || stretched) ? '0 : cnt + 1'b1;
      if (tick) begin
        phase <= phase + 1'b1;
        case (cur)
          START: case (phase)          // SDA falls while SCL is high
            2'd0: sda_o <= 1'b1;
            2'd1: scl_o <= 1'b1;
            2'd2: sda_o <= 1'b0;
            2'd3: begin scl_o <= 1'b0; busy <= 1'b0; done <= 1'b1; end
          endcase
          STOP: case (phase)           // SDA rises while SCL is high
            2'd0: sda_o <= 1'b0;
            2'd1: scl_o <= 1'b1;
            2'd2: sda_o <= 1'b1;
            2'd3: begin busy <= 1'b0; done <= 1'b1; end
          endcase
          default: case (phase)        // WRITE or READ: one bit
            2'd0: begin                // SCL is low: set SDA
              if (bitn == 4'd8)        // the acknowledge bit
                sda_o <= (cur == READ) ? !ack_sel : 1'b1;
              else
                sda_o <= (cur == WRITE) ? sh[7] : 1'b1;
            end
            2'd1: scl_o <= 1'b1;       // release SCL
            2'd2: begin                // SCL is surely high: sample SDA
              if (bitn == 4'd8) got_ack <= !sda_s;
              else              sh <= {sh[6:0], sda_s};
            end
            2'd3: begin
              scl_o <= 1'b0;
              if (bitn == 4'd8) begin
                rdata <= sh;
                busy  <= 1'b0;
                done  <= 1'b1;
              end
              bitn <= bitn + 1'b1;
            end
          endcase
        endcase
      end
    end
  end
endmodule
