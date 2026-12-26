// adxl362_reader.sv - Project 10: read an ADXL362 accelerometer over SPI
// (Digilent Pmod ACL2). Puts the chip in measurement mode, then reads its
// ID and the three 12-bit axes, about PERIOD_HZ times a second.
module adxl362_reader #(
  parameter int unsigned CLK_HZ    = 100_000_000,
  parameter int unsigned SCLK_HZ   = 1_000_000,
  parameter int unsigned PERIOD_HZ = 100
) (
  input  logic               clk,
  input  logic               rst,
  output logic               cs_n,
  output logic               sclk,
  output logic               mosi,
  input  logic               miso,
  output logic [7:0]         dev_id,     // 0xAD for an ADXL362
  output logic signed [15:0] x, y, z,    // milli-g in the +/-2 g range
  output logic               updated     // one clock after each reading
);
  // ADXL362 commands and registers (from the data sheet)
  localparam logic [7:0] CMD_WRITE = 8'h0A, CMD_READ = 8'h0B;
  localparam logic [7:0] REG_DEVID = 8'h00, REG_XDATA_L = 8'h0E;
  localparam logic [7:0] REG_POWER_CTL = 8'h2D, MEASURE = 8'h02;

  logic       x_start = 1'b0, x_done;
  logic [3:0] x_n = '0;
  logic [7:0][7:0] tx;
  /* verilator lint_off UNUSEDSIGNAL */
  logic [7:0][7:0] rx;             // rx[0], rx[1]: nothing (cmd, address)
  /* verilator lint_on UNUSEDSIGNAL */

  spi_xfer #(.HALF(CLK_HZ / SCLK_HZ / 2)) u_xfer (
    .clk(clk), .rst(rst), .start(x_start), .n(x_n), .tx(tx), .rx(rx),
    .done(x_done), .busy(), .cs_n(cs_n), .sclk(sclk), .mosi(mosi),
    .miso(miso));

  localparam int unsigned WAIT_CLKS = CLK_HZ / PERIOD_HZ;
  logic [$clog2(WAIT_CLKS)-1:0] timer = '0;

  typedef enum logic [2:0] {
    POWER_UP, SET_MODE, READ_ID, READ_XYZ, BUSY, PAUSE
  } state_e;
  state_e state = POWER_UP, after = POWER_UP;

  // load a transaction and remember where to go when it is done
  task automatic run(input logic [3:0] n, input state_e next);
    x_n     <= n;
    x_start <= 1'b1;
    after   <= next;
    state   <= BUSY;
  endtask

  always_ff @(posedge clk) begin
    x_start <= 1'b0;
    updated <= 1'b0;
    if (rst) begin
      state <= POWER_UP;
      timer <= '0;
    end else case (state)
      POWER_UP:                    // the chip needs a moment after power-up
        if (timer == $bits(timer)'(WAIT_CLKS - 1)) state <= SET_MODE;
        else timer <= timer + 1'b1;
      SET_MODE: begin
        tx[0] <= CMD_WRITE; tx[1] <= REG_POWER_CTL; tx[2] <= MEASURE;
        run(4'd3, READ_ID);
      end
      READ_ID: begin
        tx[0] <= CMD_READ; tx[1] <= REG_DEVID; tx[2] <= 8'h00;
        run(4'd3, READ_XYZ);
      end
      READ_XYZ: begin
        dev_id <= rx[2];           // from the ID read
        tx[0] <= CMD_READ; tx[1] <= REG_XDATA_L;
        for (int k = 2; k < 8; k++) tx[k] <= 8'h00;
        run(4'd8, PAUSE);
      end
      BUSY: if (x_done) begin
        state <= after;
        timer <= '0;
        if (after == PAUSE) begin  // the axes have just arrived
          x <= signed'({rx[3], rx[2]});
          y <= signed'({rx[5], rx[4]});
          z <= signed'({rx[7], rx[6]});
          updated <= 1'b1;
        end
      end
      PAUSE:
        if (timer == $bits(timer)'(WAIT_CLKS - 1)) state <= READ_ID;
        else timer <= timer + 1'b1;
      default: state <= POWER_UP;
    endcase
  end
endmodule
