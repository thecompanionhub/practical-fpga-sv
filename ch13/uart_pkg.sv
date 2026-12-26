// uart_pkg.sv - Project 13: the class-based UART test environment.
// Each class is in its own file; the package collects them, in the order
// they depend on each other.
package uart_pkg;
  `include "uart_item.svh"
  `include "uart_port.svh"
  `include "uart_generator.svh"
  `include "uart_driver.svh"
  `include "uart_monitor.svh"
  `include "uart_scoreboard.svh"
  `include "uart_coverage.svh"
  `include "uart_env.svh"
  `include "uart_tests.svh"
endpackage
