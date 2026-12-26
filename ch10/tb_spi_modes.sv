// tb_spi_modes.sv - spi_master in one SPI mode against a simple device
// model of the same mode. Run once per mode: -P tb_spi_modes.MODE=0..3
`timescale 1ns/1ps
module tb_spi_modes #(parameter int MODE = 0);
  localparam bit CPOL = MODE[1], CPHA = MODE[0];
  logic clk = 1'b0, rst = 1'b1;
  always #5 clk = ~clk;

  logic       start = 1'b0, done, busy, sclk, mosi, miso;
  logic [7:0] tx_byte = '0, rx_byte;
  spi_master #(.HALF(4), .CPOL(CPOL), .CPHA(CPHA)) dut (.*);

  // ---- device model: samples and shifts on the edges the mode says ----
  logic [7:0] dev_in = '0, dev_out = '0, expect_rx = '0;
  logic       dev_miso = 1'b0;
  assign miso = dev_miso;
  // done is high on the clock of the last edge, while busy has gone low
  always @(sclk) if (busy || done) begin
    if ((sclk != CPOL) == !CPHA)        // the sampling edge
      dev_in = {dev_in[6:0], mosi};
    else begin                          // the shifting edge
      dev_miso = dev_out[7];
      dev_out  = dev_out << 1;
    end
  end

  int unsigned errors = 0;
  initial begin
    $display("SPI mode %0d (CPOL=%0d CPHA=%0d)", MODE, CPOL, CPHA);
    repeat (3) @(posedge clk);
    rst = 1'b0;
    repeat (200) begin
      @(negedge clk);                     // drive inputs away from the edge
      tx_byte = 8'($urandom);
      dev_out = 8'($urandom);
      expect_rx = dev_out;
      if (!CPHA) begin                    // first bit before the 1st edge
        dev_miso = dev_out[7];
        dev_out  = dev_out << 1;
      end
      start = 1'b1;
      @(negedge clk) start = 1'b0;
      @(posedge done);
      @(negedge clk);
      if (rx_byte !== expect_rx || dev_in !== tx_byte) begin
        errors++;
        if (errors < 5)
          $display("ERROR: sent %h/%h, received %h/%h", tx_byte,
                   expect_rx, dev_in, rx_byte);
      end
      if (sclk !== CPOL) begin
        errors++; $display("ERROR: SCLK not idle after the transfer");
      end
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
