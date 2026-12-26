// oneshot_timer.sv - start it with a delay in ticks; done pulses at the end.
module oneshot_timer #(
  parameter int unsigned W = 16
) (
  input  logic         clk,
  input  logic         rst,
  input  logic         tick,      // time base, e.g. 1 ms from tick_gen
  input  logic         start,     // load delay and begin
  input  logic [W-1:0] delay,     // in ticks; 0 finishes on the next tick
  output logic         busy,
  output logic         done       // one clock pulse when the delay expires
);
  logic [W-1:0] left = '0;

  always_ff @(posedge clk) begin
    done <= 1'b0;
    if (rst) begin
      busy <= 1'b0;
      left <= '0;
    end else if (start) begin
      busy <= 1'b1;
      left <= delay;
    end else if (busy && tick) begin
      if (left == '0) begin
        busy <= 1'b0;
        done <= 1'b1;
      end else begin
        left <= left - 1'b1;
      end
    end
  end
endmodule
