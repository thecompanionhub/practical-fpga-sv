// tb_soc.sv - Project 18: run firmware on the whole system in simulation.
//   +hex=FILE      the program, in bin2hex format (default fw/firmware.hex)
//   +max_cycles=N  give up after N clocks (default 5,000,000)
// The UART is decoded from the tx pin, so the text printed is what a
// terminal would show. The run ends when the firmware writes GPIO EXIT;
// the testbench prints the value and the clock count.
`timescale 1ns/1ps
module tb_soc;
  localparam int unsigned CLK_HZ = 3_200_000;   // a slow clock and a fast
  localparam int unsigned BAUD   = 100_000;     // UART: 32 clocks a bit
  localparam int unsigned BIT    = CLK_HZ / BAUD;

  logic        clk = 1'b0, rst = 1'b1, tx, trap, exit_valid;
  logic [7:0]  led;
  logic [31:0] exit_code;
  string       hex;
  longint      cycle = 0, max_cycles = 5_000_000;

  soc #(.CLK_HZ(CLK_HZ), .BAUD(BAUD), .FIRMWARE("")) dut (
    .clk(clk), .rst(rst), .rx(1'b1), .tx(tx), .btn(4'b0000), .led(led),
    .trap(trap), .exit_valid(exit_valid), .exit_code(exit_code));

  always #5 clk = !clk;
  always @(posedge clk) cycle <= cycle + 1;

  initial begin
    if (!$value$plusargs("hex=%s", hex)) hex = "fw/firmware.hex";
    void'($value$plusargs("max_cycles=%d", max_cycles));
    $readmemh(hex, dut.u_ram.mem);
    repeat (4) @(posedge clk);
    rst <= 1'b0;
  end

  // a UART receiver: start bit, 8 data bits from the middle of each
  initial begin : uart_monitor
    logic [7:0] ch;
    forever begin
      @(negedge tx);
      repeat (BIT + BIT / 2) @(posedge clk);
      for (int i = 0; i < 8; i++) begin
        ch[i] = tx;
        if (i < 7) repeat (BIT) @(posedge clk);
      end
      if (ch != 8'h0D) $write("%c", ch);
      repeat (BIT) @(posedge clk);       // the stop bit
    end
  end

  always @(posedge clk) begin
    if (exit_valid) begin
      $display("EXIT %0d after %0d cycles", exit_code, cycle);
      $finish;
    end
    if (trap) begin
      $display("TRAP at pc %h, instruction %h after %0d cycles",
               dut.u_cpu.pc, dut.u_cpu.instr, cycle);
      $finish;
    end
    if (cycle == max_cycles) begin
      $display("TIMEOUT after %0d cycles", cycle);
      $finish;
    end
  end
endmodule
