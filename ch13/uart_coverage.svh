// uart_coverage.svh - stimulus coverage: what the driver actually sent.
// The covergroup lives in the class and is sampled from code.
class uart_coverage;
  mailbox #(uart_item) in = new();
  uart_item            it;

  covergroup cg;
    cp_data: coverpoint it.data {
      bins zero    = {8'h00};
      bins ones    = {8'hFF};
      bins alt[]   = {8'h55, 8'hAA};
      bins other   = default;
    }
    cp_gap: coverpoint it.gap_bits {
      bins back_to_back = {0};
      bins short_gap    = {[1:3]};
      bins long_gap     = {[4:$]};
    }
    cp_skew: coverpoint it.skew_ppt {
      bins fast_edge = {[-45:-31]};
      bins fast      = {[-30:-11]};
      bins nominal   = {[-10:10]};
      bins slow      = {[11:30]};
      bins slow_edge = {[31:45]};
    }
    cp_err: coverpoint it.bad_stop;
    x_data_gap:  cross cp_data, cp_gap;
    x_skew_err:  cross cp_skew, cp_err;
  endgroup

  function new();
    cg = new();
  endfunction

  task run();
    forever begin
      in.get(it);
      cg.sample();
    end
  endtask
endclass
