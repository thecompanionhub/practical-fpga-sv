// spi_xfer.sv - one SPI transaction: chip select low, up to 8 bytes, high.
// tx[0] goes first. rx[i] is the byte received while tx[i] went out.
// The byte arrays are packed, which every tool in this book accepts.
module spi_xfer #(
  parameter int unsigned HALF = 50,
  parameter bit          CPOL = 1'b0,
  parameter bit          CPHA = 1'b0
) (
  input  logic       clk,
  input  logic       rst,
  input  logic       start,
  input  logic [3:0] n,                 // number of bytes, 1..8
  input  logic [7:0][7:0] tx,         // eight bytes, tx[0] first
  output logic [7:0][7:0] rx,
  output logic       done,
  output logic       busy,
  output logic       cs_n,
  output logic       sclk,
  output logic       mosi,
  input  logic       miso
);
  logic       b_start = 1'b0, b_done;
  logic [7:0] b_rx;
  logic [2:0] i = '0;
  logic [3:0] left = '0;
  logic [7:0] gap = '0;               // CS set-up and hold, in clocks
  initial if (HALF > 255) $error("spi_xfer: HALF must be below 256");

  spi_master #(.HALF(HALF), .CPOL(CPOL), .CPHA(CPHA)) u_spi (
    .clk(clk), .rst(rst), .start(b_start), .tx_byte(tx[i]),
    .rx_byte(b_rx), .done(b_done), .busy(),
    .sclk(sclk), .mosi(mosi), .miso(miso));

  typedef enum logic [2:0] {IDLE, SETUP, BYTE, WAIT, HOLD} state_e;
  state_e state = IDLE;
  assign busy = (state != IDLE);

  always_ff @(posedge clk) begin
    b_start <= 1'b0;
    done    <= 1'b0;
    if (rst) begin
      state <= IDLE;
      cs_n  <= 1'b1;
    end else case (state)
      IDLE: if (start) begin
        cs_n  <= 1'b0;
        i     <= '0;
        left  <= n;
        gap   <= '0;
        state <= SETUP;
      end
      SETUP:                            // half an SCLK period after CS
        if (gap == 8'(HALF)) state <= BYTE;
        else gap <= gap + 1'b1;
      BYTE: begin
        b_start <= 1'b1;
        state   <= WAIT;
      end
      WAIT: if (b_done) begin
        rx[i] <= b_rx;
        if (left == 4'd1) begin
          gap   <= '0;
          state <= HOLD;
        end else begin
          i     <= i + 1'b1;
          left  <= left - 1'b1;
          state <= BYTE;
        end
      end
      HOLD:                             // and half a period before CS ends
        if (gap == 8'(HALF)) begin
          cs_n  <= 1'b1;
          done  <= 1'b1;
          state <= IDLE;
        end else gap <= gap + 1'b1;
      default: state <= IDLE;
    endcase
  end
endmodule
