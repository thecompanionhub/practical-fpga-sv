// spi_master.sv - one SPI byte transfer, any of the four modes.
// SCLK runs at CLK_HZ / (2 * HALF). Chip select is handled outside, so a
// transaction can be several bytes long. MSB first, as most chips expect.
module spi_master #(
  parameter int unsigned HALF = 50,     // clocks per half SCLK period
  parameter bit          CPOL = 1'b0,   // SCLK level when idle
  parameter bit          CPHA = 1'b0    // 0: sample on the leading edge
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       start,             // begin a transfer of tx_byte
  input  logic [7:0] tx_byte,
  output logic [7:0] rx_byte,
  output logic       done,              // one clock, rx_byte is valid
  output logic       busy,
  output logic       sclk,
  output logic       mosi,
  input  logic       miso
);
  initial if (HALF < 2) $error("spi_master: HALF must be at least 2");

  localparam int unsigned CW = $clog2(HALF);
  logic [CW-1:0]           cnt = '0;
  logic [4:0]              edges = '0;  // SCLK edges still to come
  logic [7:0]              tx_sh = '0, rx_sh = '0;

  // Edge 16, 15, ... 1 counts down. Leading edges are the even counts.
  logic leading, sample_now, shift_now;
  assign leading    = !edges[0];
  assign sample_now = (leading == !CPHA);
  assign shift_now  = !sample_now;

  always_ff @(posedge clk) begin
    done <= 1'b0;
    if (rst) begin
      busy  <= 1'b0;
      sclk  <= CPOL;
      edges <= '0;
    end else if (!busy) begin
      sclk <= CPOL;
      if (start) begin
        busy  <= 1'b1;
        edges <= 5'd16;
        cnt   <= '0;
        tx_sh <= tx_byte;
        if (!CPHA) mosi <= tx_byte[7];   // first bit before the 1st edge
      end
    end else if (cnt != CW'(HALF - 1)) begin
      cnt <= cnt + 1'b1;
    end else begin                       // time for the next SCLK edge
      cnt   <= '0;
      sclk  <= !sclk;
      edges <= edges - 1'b1;
      if (sample_now) rx_sh <= {rx_sh[6:0], miso};
      if (shift_now) begin
        if (CPHA)               mosi  <= tx_sh[7];
        else if (edges != 5'd1) mosi  <= tx_sh[6];
        tx_sh <= tx_sh << 1;
      end
      if (edges == 5'd1) begin           // that was the last edge
        busy <= 1'b0;
        done <= 1'b1;
      end
    end
  end
  // rx_sh is complete on the clock where done is high
  assign rx_byte = rx_sh;
endmodule
