// tb_hex7seg.sv - step through all 16 values and dump a waveform.
`timescale 1ns/1ps
module tb_hex7seg;
  import display_pkg::*;
  logic [3:0] hex;
  seg_t       seg;

  hex7seg dut (.hex(hex), .seg(seg));

  initial begin
    $dumpfile("tb_hex7seg.vcd");
    $dumpvars(0, tb_hex7seg);
    for (int i = 0; i < 16; i++) begin
      hex = 4'(i);
      #10;
      $display("hex=%h seg(gfedcba)=%b", hex, seg);
    end
    $finish;
  end
endmodule
