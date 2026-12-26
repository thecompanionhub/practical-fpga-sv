// uart_tx.sv - UART transmitter, 8 data bits, no parity, 1 stop bit (8N1).
// tick16 is the 16x oversampling tick from baud_gen; one bit lasts 16.
// Handshake: the byte is taken on a clock where valid && ready.
module uart_tx (
  input  logic       clk,
  input  logic       rst,
  input  logic       tick16,
  input  logic [7:0] data,
  input  logic       valid,
  output logic       ready,
  output logic       tx          // idles high
);
  typedef enum logic [1:0] {IDLE, START, DATA, STOP} state_e;
  state_e     state = IDLE;
  logic [3:0] ticks = '0;        // 16 ticks per bit
  logic [2:0] bitn  = '0;        // which data bit, LSB first
  logic [7:0] shreg = '0;

  assign ready = (state == IDLE);

  always_ff @(posedge clk) begin
    if (rst) begin
      state <= IDLE;
      tx    <= 1'b1;
    end else begin
      case (state)
        IDLE: begin
          tx <= 1'b1;
          if (valid) begin
            shreg <= data;
            ticks <= '0;
            state <= START;
          end
        end
        START: begin
          tx <= 1'b0;                        // start bit
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd15) begin
              bitn  <= '0;
              state <= DATA;
            end
          end
        end
        DATA: begin
          tx <= shreg[0];
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd15) begin
              shreg <= shreg >> 1;
              bitn  <= bitn + 1'b1;
              if (bitn == 3'd7) state <= STOP;
            end
          end
        end
        STOP: begin
          tx <= 1'b1;                        // stop bit
          if (tick16) begin
            ticks <= ticks + 1'b1;
            if (ticks == 4'd15) state <= IDLE;
          end
        end
      endcase
    end
  end
endmodule
