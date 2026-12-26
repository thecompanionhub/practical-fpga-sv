// uart_driver.svh - turns items into a waveform on the design's rx line.
// UART timing is in real time, not clocks, so the driver uses delays.
// After each frame it publishes the item it drove, for coverage.
class uart_driver;
  virtual uart_if      vif;
  mailbox #(uart_item) in;
  uart_port            driven = new();
  realtime             bit_t;            // nominal bit time
  int unsigned         n_driven = 0;

  function new(virtual uart_if vif, realtime bit_t);
    this.vif = vif; this.bit_t = bit_t;
  endfunction

  task run();
    uart_item it;
    vif.rx = 1'b1;                       // the line idles high
    forever begin
      in.get(it);
      drive(it);
      driven.write(it);
      n_driven++;
    end
  endtask

  task drive(uart_item it);
    realtime t = bit_t * (1.0 + it.skew_ppt / 1000.0);
    #(bit_t * it.gap_bits);
    vif.rx = 1'b0;                       #(t);    // start bit
    for (int i = 0; i < 8; i++) begin
      vif.rx = it.data[i];               #(t);    // LSB first
    end
    vif.rx = !it.bad_stop;               #(t);    // stop bit
    vif.rx = 1'b1;
    if (it.bad_stop) #(bit_t);           // let the receiver recover
  endtask
endclass
