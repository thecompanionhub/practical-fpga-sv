// uart_monitor.svh - decodes frames on one line of the interface and
// publishes each as an item. One class serves both lines: watch_tx picks
// the design's output; otherwise it watches the input. The monitor knows
// nothing about the driver, so it checks the driver as well.
class uart_monitor;
  virtual uart_if vif;
  bit             watch_tx;
  uart_port       seen = new();
  realtime        bit_t;
  int unsigned    n_seen = 0;

  function new(virtual uart_if vif, realtime bit_t, bit watch_tx);
    this.vif = vif; this.bit_t = bit_t; this.watch_tx = watch_tx;
  endfunction

  function logic line();
    return watch_tx ? vif.tx : vif.rx;
  endfunction

  task run();
    forever begin
      uart_item it = new();
      if (watch_tx) @(negedge vif.tx);
      else          @(negedge vif.rx);
      #(bit_t / 2);                      // middle of the start bit
      if (line() !== 1'b0) continue;     // only a glitch
      for (int i = 0; i < 8; i++) begin
        #(bit_t);
        it.data[i] = line();
      end
      #(bit_t);
      it.bad_stop = (line() !== 1'b1);
      seen.write(it);
      n_seen++;
      wait (line() === 1'b1);            // after a bad stop bit
    end
  endtask
endclass
