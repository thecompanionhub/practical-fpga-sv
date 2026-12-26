// uart_generator.svh - makes n random items. It randomizes a blueprint
// object and sends a copy of it each time, so a test changes the kind of
// stimulus by replacing the blueprint with an object of a derived class.
class uart_generator;
  uart_item            blueprint = new();
  mailbox #(uart_item) out;
  int unsigned         n = 100;

  task run();
    repeat (n) begin
      if (blueprint.randomize() == 0)
        $fatal(1, "generator: randomize() failed");
      out.put(blueprint.copy());   // blocks until the driver takes it
    end
  endtask
endclass
