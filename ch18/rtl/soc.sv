// soc.sv - Project 18: the whole system. The core's bus goes to an
// address decoder, which picks one slave by the top four address bits:
//   0x0000_0000  RAM, 16 KB: program and data
//   0x1000_0000  UART          0x2000_0000  timer
//   0x3000_0000  GPIO          0x4000_0000  matrix-multiply accelerator
// Anything else answers at once with 0, so a stray access cannot hang
// the bus.
module soc #(
  parameter int unsigned CLK_HZ    = 100_000_000,
  parameter int unsigned BAUD      = 115_200,
  parameter int unsigned RAM_WORDS = 4096,
  parameter              FIRMWARE  = "firmware.hex"  // a file name
) (
  input  logic        clk,
  input  logic        rst,
  input  logic        rx,
  output logic        tx,
  input  logic [3:0]  btn,
  output logic [7:0]  led,
  output logic        trap,
  output logic        exit_valid,
  output logic [31:0] exit_code
);
  // ------------------------------------------------ the core
  logic        mem_valid, mem_ready;
  logic [31:0] mem_addr, mem_wdata, mem_rdata;
  logic [3:0]  mem_wstrb;

  rv32i_core u_cpu (.clk(clk), .rst(rst), .mem_valid(mem_valid),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_wstrb(mem_wstrb),
    .mem_ready(mem_ready), .mem_rdata(mem_rdata), .trap(trap));

  // ------------------------------------------------ the address decoder
  typedef enum logic [2:0] {S_RAM, S_UART, S_TIMER, S_GPIO, S_ACCEL,
                            S_NONE} slave_t;
  slave_t      sel;
  logic [5:0]  vld, rdy;                    // one bit per slave
  logic [31:0] rd [6];

  always_comb begin
    unique case (mem_addr[31:28])
      4'h0:    sel = S_RAM;
      4'h1:    sel = S_UART;
      4'h2:    sel = S_TIMER;
      4'h3:    sel = S_GPIO;
      4'h4:    sel = S_ACCEL;
      default: sel = S_NONE;
    endcase
    vld = '0;
    vld[sel] = mem_valid;
  end
  assign mem_ready = |rdy;                  // only the selected one answers
  assign mem_rdata = rd[sel];

  // ------------------------------------------------ the slaves
  soc_ram #(.WORDS(RAM_WORDS), .INIT(FIRMWARE)) u_ram (.clk(clk), .rst(rst),
    .valid(vld[S_RAM]), .addr(mem_addr), .wdata(mem_wdata),
    .wstrb(mem_wstrb), .ready(rdy[S_RAM]), .rdata(rd[S_RAM]));

  periph_uart #(.CLK_HZ(CLK_HZ), .BAUD(BAUD)) u_uart (.clk(clk),
    .rst(rst), .valid(vld[S_UART]), .addr(mem_addr), .wdata(mem_wdata),
    .wstrb(mem_wstrb), .ready(rdy[S_UART]), .rdata(rd[S_UART]),
    .rx(rx), .tx(tx));

  periph_timer u_timer (.clk(clk), .rst(rst), .valid(vld[S_TIMER]),
    .addr(mem_addr), .ready(rdy[S_TIMER]), .rdata(rd[S_TIMER]));

  periph_gpio u_gpio (.clk(clk), .rst(rst), .valid(vld[S_GPIO]),
    .addr(mem_addr), .wdata(mem_wdata), .wstrb(mem_wstrb),
    .ready(rdy[S_GPIO]), .rdata(rd[S_GPIO]), .btn(btn), .led(led),
    .exit_valid(exit_valid), .exit_code(exit_code));

  matmul_accel u_acc (.clk(clk), .rst(rst), .valid(vld[S_ACCEL]),
    .addr(mem_addr), .wdata(mem_wdata), .wstrb(mem_wstrb),
    .ready(rdy[S_ACCEL]), .rdata(rd[S_ACCEL]));

  // no slave here: answer once, with 0
  logic none_ready = 1'b0;
  always_ff @(posedge clk)
    none_ready <= !rst && vld[S_NONE] && !none_ready;
  assign rdy[S_NONE] = none_ready;
  assign rd[S_NONE]  = '0;
endmodule
