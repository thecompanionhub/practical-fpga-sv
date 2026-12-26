// fir_coeffs_pkg.sv - from gen_coeffs.py; do not edit.
// 16-tap low-pass, cut-off 0.1 x fs, Q1.15, tap 0 in bits [15:0]
package fir_coeffs_pkg;
  localparam int unsigned NTAPS = 16;
  localparam logic [255:0] H = {
    16'hFF8E, 16'hFF61, 16'hFF75, 16'h0123, 16'h05AA, 16'h0CD4,
    16'h147E, 16'h197C, 16'h197C, 16'h147E, 16'h0CD4, 16'h05AA,
    16'h0123, 16'hFF75, 16'hFF61, 16'hFF8E};
endpackage
