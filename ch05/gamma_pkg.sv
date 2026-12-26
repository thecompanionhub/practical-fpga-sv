// gamma_pkg.sv - perceived brightness is far from linear in duty cycle.
// Squaring the level is a cheap approximation of a gamma curve.
package gamma_pkg;
  function automatic logic [7:0] gamma2(input logic [7:0] x);
    return 8'((16'(x) * 16'(x)) >> 8);   // x*x is 0..65025; keep top byte
  endfunction
endpackage
