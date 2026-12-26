// display_pkg.sv - shared types and helpers for the display chapters.
package display_pkg;
  // Segment bit order used everywhere in this book: {g,f,e,d,c,b,a}
  typedef logic [6:0] seg_t;

  typedef enum logic [1:0] {
    DIGIT0 = 2'd0, DIGIT1 = 2'd1, DIGIT2 = 2'd2, DIGIT3 = 2'd3
  } digit_e;

  typedef struct packed {
    logic       dp;    // decimal point
    logic [3:0] value; // hex value 0..F
  } digit_t;            // 5 bits wide, packed MSB-first

  // Hex digit -> segment pattern, active high (1 = segment lit).
  function automatic seg_t hex_to_seg(input logic [3:0] h);
    case (h)            //   gfedcba
      4'h0: return 7'b0111111;
      4'h1: return 7'b0000110;
      4'h2: return 7'b1011011;
      4'h3: return 7'b1001111;
      4'h4: return 7'b1100110;
      4'h5: return 7'b1101101;
      4'h6: return 7'b1111101;
      4'h7: return 7'b0000111;
      4'h8: return 7'b1111111;
      4'h9: return 7'b1101111;
      4'hA: return 7'b1110111;
      4'hB: return 7'b1111100;
      4'hC: return 7'b0111001;
      4'hD: return 7'b1011110;
      4'hE: return 7'b1111001;
      default: return 7'b1110001;  // F
    endcase
  endfunction
endpackage
