// uart_cov.sv - Project 12: functional coverage for the transmitter.
// Sampled once per byte, on the clock the byte is accepted.
module uart_cov (
  input logic       clk,
  input logic       rst,
  input logic [7:0] data,
  input logic       valid,
  input logic       ready
);
  // clocks the transmitter sat idle before this byte
  int unsigned idle = 0;
  always_ff @(posedge clk)
    if (rst || (valid && ready)) idle <= 0;
    else if (ready)              idle <= idle + 1;

  covergroup cg_byte @(posedge clk iff (!rst && valid && ready));
    cp_data: coverpoint data {
      bins zero     = {8'h00};
      bins ones     = {8'hFF};
      bins alt[]    = {8'h55, 8'hAA};          // 0101..., 1010...
      bins ascii    = {[8'h20 : 8'h7E]};       // printable text
      bins control  = {[8'h01 : 8'h1F]};
      bins high     = {[8'h80 : 8'hFE]} with (item != 8'hAA);
    }
    cp_gap: coverpoint idle {
      bins back_to_back = {0};                 // queued while busy
      bins short_gap    = {[1 : 100]};
      bins long_gap     = {[101 : $]};
    }
    x_data_gap: cross cp_data, cp_gap;
  endgroup

  cg_byte cg = new();
endmodule
