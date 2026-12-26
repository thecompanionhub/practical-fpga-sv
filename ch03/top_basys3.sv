// top_basys3.sv - Project 3 on the Basys 3.
//   sw[15:8] = a, sw[7:0] = b, buttons {btnL, btnC, btnR} = op code (binary)
//   display: op | flags (ZCNV) | y as two hex digits;  LEDs: y and flags
module top_basys3
  import alu_pkg::*;
  import display_pkg::*;
(
  input  logic        clk,
  input  logic [15:0] sw,
  input  logic        btnL, btnC, btnR,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an
);
  logic [7:0] y;
  flags_t     flags;
  op_e        op;

  // Holding buttons forms the op code; no buttons pressed means OP_ADD.
  assign op = op_e'({btnL, btnC, btnR});

  alu u_alu (.a(sw[15:8]), .b(sw[7:0]), .op(op), .y(y), .flags(flags));

  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (
    .clk(clk), .value({1'b0, op, flags, y}), .dp(4'b0000),
    .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi)
  );
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;
  assign led = {flags, 4'b0000, y};
endmodule
