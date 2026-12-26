// top_tangnano20k.sv - Project 10 on the Tang Nano 20K: the Pmod ACL2,
// wired to header pins with jumper wires (see tangnano20k.cst).
// LED0 lights when the ADXL362 answers. LEDs 1-5 show the X tilt as one
// lit LED that moves from one end (-1 g) to the other (+1 g).
module top_tangnano20k #(
  parameter bit BTN_ACTIVE_LOW = 1'b0  // check your board (Chapter 4)
) (
  input  logic       clk,      // 27 MHz
  input  logic       btn_s1,
  output logic       acl_cs_n,
  output logic       acl_mosi,
  input  logic       acl_miso,
  output logic       acl_sclk,
  output logic [5:0] led_n
);
  logic rst_n;
  reset_sync u_rst (.clk(clk),
    .rst_n_in(BTN_ACTIVE_LOW ? btn_s1 : !btn_s1), .rst_n_out(rst_n));

  logic [7:0]         id;
  /* verilator lint_off UNUSEDSIGNAL */
  logic signed [15:0] ax, ay, az;          // only X is shown
  /* verilator lint_on UNUSEDSIGNAL */
  adxl362_reader #(.CLK_HZ(27_000_000)) u_acl (.clk(clk), .rst(!rst_n),
    .cs_n(acl_cs_n), .sclk(acl_sclk), .mosi(acl_mosi), .miso(acl_miso),
    .dev_id(id), .x(ax), .y(ay), .z(az), .updated());

  // -1000 mg .. +1000 mg -> position 0..4
  logic [4:0] bar;
  always_comb begin
    if      (ax < -16'sd600) bar = 5'b00001;
    else if (ax < -16'sd200) bar = 5'b00010;
    else if (ax <  16'sd200) bar = 5'b00100;
    else if (ax <  16'sd600) bar = 5'b01000;
    else                     bar = 5'b10000;
  end
  assign led_n = ~{bar, id == 8'hAD};
endmodule
