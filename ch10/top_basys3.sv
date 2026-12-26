// top_basys3.sv - Project 10 on the Basys 3.
//   Pmod ACL2 (ADXL362, SPI) in JA, top row. Pmod TMP2 (ADT7420, I2C) in
//   JB, top row. sw[1:0] picks what the display shows:
//   0, 1, 2: X, Y or Z acceleration in milli-g, as signed hex
//   3:       temperature in degrees C, as 023.5
//   LD0 lights when the ADXL362 answers, LD1 when the ADT7420 answers.
module top_basys3
  import display_pkg::*;
(
  input  logic        clk,
  input  logic        btnC,
  input  logic [1:0]  sw,
  output logic [15:0] led,
  output logic [6:0]  seg,
  output logic        dp,
  output logic [3:0]  an,
  // Pmod ACL2 on JA1-JA4
  output logic        acl_cs_n,
  output logic        acl_mosi,
  input  logic        acl_miso,
  output logic        acl_sclk,
  // Pmod TMP2 on JB1-JB2: open drain
  inout  wire         tmp_scl,
  inout  wire         tmp_sda
);
  logic rst_n, rst;
  reset_sync u_rst (.clk(clk), .rst_n_in(!btnC), .rst_n_out(rst_n));
  assign rst = !rst_n;

  // ---- accelerometer ----
  logic [7:0]         acl_id;
  logic signed [15:0] ax, ay, az;
  adxl362_reader u_acl (.clk(clk), .rst(rst), .cs_n(acl_cs_n),
    .sclk(acl_sclk), .mosi(acl_mosi), .miso(acl_miso), .dev_id(acl_id),
    .x(ax), .y(ay), .z(az), .updated());

  // ---- temperature: the open-drain pins are made here, at the top ----
  logic scl_o, sda_o;
  assign tmp_scl = scl_o ? 1'bz : 1'b0;
  assign tmp_sda = sda_o ? 1'bz : 1'b0;

  logic [7:0]  tmp_id;
  logic [15:0] temp_raw, temp_bcd;
  logic        tmp_present;
  adt7420_reader u_tmp (.clk(clk), .rst(rst), .scl_o(scl_o),
    .scl_i(tmp_scl), .sda_o(sda_o), .sda_i(tmp_sda), .dev_id(tmp_id),
    .temp_raw(temp_raw), .present(tmp_present), .updated());
  temp_to_bcd u_bcd (.temp_raw(temp_raw), .bcd(temp_bcd));

  // ---- display ----
  logic [1:0]  sel;
  logic [15:0] value;
  logic [3:0]  dots;
  sync_2ff u_s0 (.clk(clk), .async_in(sw[0]), .sync_out(sel[0]));
  sync_2ff u_s1 (.clk(clk), .async_in(sw[1]), .sync_out(sel[1]));
  always_comb begin
    dots = 4'b0000;
    case (sel)
      2'd0: value = ax;
      2'd1: value = ay;
      2'd2: value = az;
      default: begin value = temp_bcd; dots = 4'b0010; end
    endcase
  end

  seg_t       seg_hi;
  logic       dp_hi;
  logic [3:0] en_hi;
  seg7_scan #(.CLK_HZ(100_000_000)) u_scan (.clk(clk), .value(value),
    .dp(dots), .seg(seg_hi), .seg_dp(dp_hi), .digit_en(en_hi));
  assign seg = ~seg_hi;
  assign dp  = ~dp_hi;
  assign an  = ~en_hi;

  assign led = {14'd0, tmp_present && (tmp_id == 8'hCB),
                acl_id == 8'hAD};
endmodule
