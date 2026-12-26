// uart_item.svh - one UART frame, as a transaction. The rand fields are
// what the generator chooses; the constraints say what is legal and how
// often each kind of value should come up.
class uart_item;
  rand bit [7:0] data;
  rand int       gap_bits;    // idle line before the frame, in bit times
  rand int       skew_ppt;    // baud-rate error, parts per thousand;
                              // +20 means bits 2 % longer (slow sender)
  rand bit       bad_stop;    // send a stop bit of 0, a framing error

  constraint c_gap  { gap_bits dist { 0 := 40, [1:3] :/ 40, [4:40] :/ 20 }; }
  constraint c_skew { skew_ppt inside {[-30:30]}; }
  constraint c_err  { bad_stop dist { 0 := 97, 1 := 3 }; }
  // a little extra weight on the bytes that make bugs show
  constraint c_data { data dist { 8'h00 := 2, 8'hFF := 2, 8'h55 := 2,
                                  8'hAA := 2, [8'h01:8'hFE] :/ 92 }; }

  function string convert2string();
    return $sformatf("data=%02h gap=%0d skew=%0d%s", data, gap_bits,
                     skew_ppt, bad_stop ? " BAD-STOP" : "");
  endfunction

  // the copy that is handed on, so later changes to this one are safe
  function uart_item copy();
    uart_item c = new();
    c.data = data; c.gap_bits = gap_bits;
    c.skew_ppt = skew_ppt; c.bad_stop = bad_stop;
    return c;
  endfunction
endclass

// Variations for the tests. A constraint with the same name as one in
// the base class replaces it; a new name adds to the base constraints.
class uart_item_burst extends uart_item;     // frames back to back
  constraint c_gap { gap_bits == 0; }
endclass

class uart_item_errors extends uart_item;    // many framing errors
  constraint c_err { bad_stop dist { 0 := 70, 1 := 30 }; }
endclass

class uart_item_skew extends uart_item;      // close to the limits
  constraint c_skew { skew_ppt inside {[-45:-35], [35:45]}; }
endclass

class uart_item_fastburst extends uart_item_burst;  // both at once
  constraint c_skew { skew_ppt inside {[-45:-35]}; }  // sender 4 % fast
  constraint c_err  { bad_stop == 0; }
endclass
