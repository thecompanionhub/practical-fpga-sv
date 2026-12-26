// uart_tests.svh - each test configures the same environment differently.
// The base test runs random traffic; the others swap the blueprint.
class uart_test;
  uart_env     env;
  string       name = "random";

  function new(virtual uart_if vif, realtime bit_t);
    env = new(vif, bit_t);
    env.gen.n = 300;
  endfunction

  virtual function void configure();
  endfunction

  task run_test(output int unsigned errors);
    configure();
    env.run();
    errors = env.report(name);
  endtask
endclass

class test_burst extends uart_test;
  function new(virtual uart_if vif, realtime bit_t);
    super.new(vif, bit_t);
    name = "burst";
  endfunction
  virtual function void configure();
    uart_item_burst b = new();
    env.gen.blueprint = b;               // a derived item, used as a base
    env.gen.n = 200;
  endfunction
endclass

class test_errors extends uart_test;
  function new(virtual uart_if vif, realtime bit_t);
    super.new(vif, bit_t);
    name = "errors";
  endfunction
  virtual function void configure();
    uart_item_errors e = new();
    env.gen.blueprint = e;
  endfunction
endclass

class test_skew extends uart_test;
  function new(virtual uart_if vif, realtime bit_t);
    super.new(vif, bit_t);
    name = "skew";
  endfunction
  virtual function void configure();
    uart_item_skew s = new();
    env.gen.blueprint = s;
  endfunction
endclass

// a long burst from a fast sender: finds the limit of the echo's FIFO
class test_fastburst extends uart_test;
  function new(virtual uart_if vif, realtime bit_t);
    super.new(vif, bit_t);
    name = "fastburst";
  endfunction
  virtual function void configure();
    uart_item_fastburst b = new();
    env.gen.blueprint = b;
    env.gen.n = 600;
  endfunction
endclass
