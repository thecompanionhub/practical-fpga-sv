// uart_rx.sv - UART receiver, 8N1, 16x oversampling, mid-bit sampling.
// rx may come straight from a pin: it is synchronized here.
// valid pulses for one clock with each byte; frame_err pulses instead
// when the stop bit is not high.
module uart_rx (
  input  logic       clk,
  input  logic       rst,
  input  logic       tick16,
  input  logic       rx,
  output logic [7:0] data,
  output logic       valid,
  output logic       frame_err
);
  logic rx_s;
  sync_2ff #(.INIT(1'b1)) u_sync (.clk(clk), .async_in(rx),
                                  .sync_out(rx_s));

  typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_e;
  state_e     state = IDLE;
  logic [3:0] ticks = '0;
  logic [2:0] bitn  = '0;
  logic [7:0] shreg = '0;
  logic       rx_prev = 1'b1;     // to see a falling edge, not just a low

  always_ff @(posedge clk) begin
    rx_prev   <= rx_s;
    valid     <= 1'b0;
    frame_err <= 1'b0;
    if (rst) begin
      state <= IDLE;
    end else begin
      case (state)
        IDLE:                           // wait for a falling edge
          if (rx_prev && !rx_s) begin
            ticks <= '0;
            state <= START;
          end
        START:                          // check the middle of the start bit
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd7) begin
              if (rx_s) state <= IDLE;  // only a glitch: back to idle
              else begin
                ticks <= '0;
                bitn  <= '0;
                state <= DATA;
              end
            end
          end
        DATA:                           // sample each bit 16 ticks later
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd15) begin
              shreg <= {rx_s, shreg[7:1]};  // LSB arrives first
              bitn  <= bitn + 1'b1;
              if (bitn == 3'd7) state <= STOP;
            end
          end
        STOP:
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd15) begin
              if (rx_s) begin
                data  <= shreg;
                valid <= 1'b1;
              end else begin
                frame_err <= 1'b1;
              end
              state <= IDLE;
            end
          end
      endcase
    end
  end
endmodule
