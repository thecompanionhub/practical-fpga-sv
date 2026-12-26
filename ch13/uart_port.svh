// uart_port.svh - a broadcast port: write() hands a copy of each item to
// every mailbox connected to it. One monitor can then feed both the
// scoreboard and the coverage collector. UVM calls this an analysis port.
class uart_port;
  mailbox #(uart_item) subscribers [$];

  function void connect(mailbox #(uart_item) mb);
    subscribers.push_back(mb);
  endfunction

  function void write(uart_item it);
    foreach (subscribers[i]) void'(subscribers[i].try_put(it.copy()));
  endfunction
endclass
