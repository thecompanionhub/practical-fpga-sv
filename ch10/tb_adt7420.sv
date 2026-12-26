// tb_adt7420.sv - the temperature reader against the ADT7420 model, on an
// open-drain bus: each line is low if anyone pulls it low.
`timescale 1ns/1ps
// -P tb_adt7420.ABSENT=1 runs the reader at the wrong address instead.
module tb_adt7420 #(parameter bit ABSENT = 1'b0);
  logic clk = 1'b0, rst = 1'b1;
  always #5 clk = ~clk;                       // 100 MHz

  logic m_scl, m_sda, s_scl, s_sda, scl, sda;
  assign scl = m_scl & s_scl;                 // wired AND, with pull-ups
  assign sda = m_sda & s_sda;

  logic [7:0]  dev_id;
  logic [15:0] temp_raw;
  logic        present, updated;
  adt7420_reader #(.PERIOD_HZ(2_000),
                   .ADDR(ABSENT ? 7'h48 : 7'h4B)) dut (
    .clk(clk), .rst(rst), .scl_o(m_scl), .scl_i(scl), .sda_o(m_sda),
    .sda_i(sda), .dev_id(dev_id), .temp_raw(temp_raw),
    .present(present), .updated(updated));
  adt7420_model chip (.scl(scl), .sda(sda), .scl_o(s_scl), .sda_o(s_sda));

  int unsigned errors = 0;
  task automatic expect_temp(input real c);
    real got;
    @(posedge updated);
    @(posedge updated);                       // a whole fresh reading
    got = real'($signed(temp_raw[15:3])) / 16.0;
    if (dev_id !== 8'hCB || got != c) begin
      errors++;
      $display("ERROR: id %h, %.4f C, expected %.4f C", dev_id, got, c);
    end else $display("read %.4f C", got);
  endtask

  int unsigned n_updates = 0;
  always @(posedge updated) n_updates++;

  initial begin
    chip.set_temp(23.5);
    repeat (5) @(posedge clk);
    rst = 1'b0;
    if (ABSENT) begin                         // nobody at that address
      #3ms;
      if (present !== 1'b0 || n_updates != 0) begin
        errors++; $display("ERROR: a missing sensor looked present");
      end else $display("no sensor at 0x48: reported as absent");
    end else begin
      expect_temp(23.5);
      chip.set_temp(-10.25);
      expect_temp(-10.25);
      chip.stretch_ns = 20_000;                 // target holds SCL 20 us
      chip.set_temp(85.0625);
      expect_temp(85.0625);
    end
    errors += chip.errors;
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
