// breathe.sv - a triangle wave for a "breathing" LED: the duty value
// ramps 0 -> 255 -> 0. STEP_HZ sets how many steps happen per second.
module breathe #(
  parameter int unsigned CLK_HZ  = 100_000_000,
  parameter int unsigned STEP_HZ = 256           // full cycle = 2 s
) (
  input  logic       clk,
  input  logic       rst,
  output logic [7:0] level
);
  logic step;
  tick_gen #(.CLK_HZ(CLK_HZ), .TICK_HZ(STEP_HZ)) u_step (
    .clk(clk), .rst(rst), .tick(step));

  logic going_up = 1'b1;
  always_ff @(posedge clk) begin
    if (rst) begin
      level    <= '0;
      going_up <= 1'b1;
    end else if (step) begin
      if (going_up) begin
        if (level == 8'hFF) going_up <= 1'b0;
        else                level    <= level + 1'b1;
      end else begin
        if (level == 8'h00) going_up <= 1'b1;
        else                level    <= level - 1'b1;
      end
    end
  end
endmodule
