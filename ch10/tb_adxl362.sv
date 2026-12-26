// tb_adxl362.sv - the accelerometer reader against the ADXL362 model.
`timescale 1ns/1ps
module tb_adxl362;
  logic clk = 1'b0, rst = 1'b1;
  always #5 clk = ~clk;                       // 100 MHz

  logic               cs_n, sclk, mosi, miso, updated;
  logic [7:0]         dev_id;
  logic signed [15:0] x, y, z;
  // PERIOD_HZ is raised so that the simulation does not take all day
  adxl362_reader #(.CLK_HZ(100_000_000), .SCLK_HZ(1_000_000),
                   .PERIOD_HZ(10_000)) dut (.*);
  adxl362_model chip (.cs_n(cs_n), .sclk(sclk), .mosi(mosi), .miso(miso));

  int unsigned errors = 0;
  task automatic expect_axes(input shortint ex, ey, ez);
    @(posedge updated);
    @(negedge clk);
    if (x !== ex || y !== ey || z !== ez) begin
      errors++;
      $display("ERROR: read %0d %0d %0d mg, expected %0d %0d %0d",
               x, y, z, ex, ey, ez);
    end else $display("read x=%0d y=%0d z=%0d mg", x, y, z);
  endtask

  initial begin
    chip.set_axes(16'sd12, -16'sd250, 16'sd1000);   // lying flat
    repeat (5) @(posedge clk);
    rst = 1'b0;
    expect_axes(12, -250, 1000);
    if (dev_id !== 8'hAD) begin
      errors++; $display("ERROR: device ID %h", dev_id);
    end
    if (chip.regs[8'h2D] !== 8'h02) begin
      errors++; $display("ERROR: POWER_CTL = %h", chip.regs[8'h2D]);
    end
    chip.set_axes(-16'sd2048, 16'sd2047, -16'sd1);   // the extremes
    @(posedge updated);                // this one may have started before
    expect_axes(-2048, 2047, -1);
    errors += chip.errors;
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
