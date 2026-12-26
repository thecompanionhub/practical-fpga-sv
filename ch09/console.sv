// console.sv - Project 9: a line-based command console over the UART.
// Echoes what you type. On Enter it runs the line:
//   L hhhh   set the 16 LEDs to hex hhhh (1 to 4 digits)  -> "OK"
//   S        read the 16 switches                          -> "SW=hhhh"
//   ?        list the commands
// Anything else gets "?". Lines longer than 15 characters are cut.
module console (
  input  logic        clk,
  input  logic        rst,
  // received bytes
  input  logic [7:0]  rx_data,
  input  logic        rx_valid,
  // bytes to send (into a FIFO in front of the transmitter)
  output logic [7:0]  tx_data,
  output logic        tx_write,
  input  logic        tx_full,
  // the board
  input  logic [15:0] sw,
  output logic [15:0] led
);
  localparam byte CR = 8'h0D, LF = 8'h0A, BS = 8'h08, DEL = 8'h7F;

  // ------------------------------------------------------- the line
  logic [7:0] line [16];
  logic [3:0] len = '0;

  // ------------------------------------------------- parser state
  typedef enum logic [1:0] {R_OK, R_SW, R_HELP, R_ERR} reply_e;
  logic [7:0]  cmd   = '0;        // first character, in lower case
  logic [15:0] value = '0;        // hex digits seen so far
  logic [2:0]  digits = '0;       // how many (stops counting at 7)
  logic        bad   = 1'b0;      // a character that is not hex or space
  logic [3:0]  pidx  = '0;        // which character is being parsed

  function automatic logic is_hex(input logic [7:0] c);
    return (c >= "0" && c <= "9") || (c >= "A" && c <= "F")
        || (c >= "a" && c <= "f");
  endfunction
  function automatic logic [3:0] hex_val(input logic [7:0] c);
    if (c <= "9")      return 4'(c - 8'h30);           // '0'
    else if (c <= "F") return 4'(c - 8'h41 + 8'd10);   // 'A'
    else               return 4'(c - 8'h61 + 8'd10);   // 'a'
  endfunction

  // the reply, once the whole line has been looked at
  reply_e decided;
  always_comb begin
    if      (cmd == "l" && !bad && digits >= 1 && digits <= 4)
      decided = R_OK;
    else if (cmd == "s" && len == 1) decided = R_SW;
    else if (cmd == "?" && len == 1) decided = R_HELP;
    else                             decided = R_ERR;
  end

  // ----------------------------------------------------- reply text
  localparam int unsigned HELP_N = 27;
  localparam logic [8*HELP_N-1:0] HELP = "L hhhh = LEDs, S = switches";
  reply_e      reply = R_OK;
  logic [15:0] sw_snap = '0;
  logic [5:0]  idx = '0;

  function automatic logic [7:0] hex_char(input logic [3:0] n);
    return (n < 10) ? 8'h30 + 8'(n) : 8'h41 + 8'(n) - 8'd10;
  endfunction

  // Character idx of the reply, then CR LF, then 0 for "finished".
  function automatic logic [7:0] reply_char(input reply_e r,
                                            input logic [5:0] i,
                                            input logic [15:0] s);
    int unsigned n;
    case (r)
      R_OK:    n = 2;
      R_SW:    n = 7;
      R_HELP:  n = HELP_N;
      default: n = 1;
    endcase
    if (i == 6'(n))     return CR;
    if (i == 6'(n + 1)) return LF;
    if (i >  6'(n + 1)) return 8'd0;
    case (r)
      R_OK:    return (i == 0) ? "O" : "K";
      R_SW:    case (i)
                 0: return "S";  1: return "W";  2: return "=";
                 3: return hex_char(s[15:12]);
                 4: return hex_char(s[11:8]);
                 5: return hex_char(s[7:4]);
                 default: return hex_char(s[3:0]);
               endcase
      R_HELP:  return HELP[8*(HELP_N - 1 - int'(i)) +: 8];  // first on top
      default: return "?";
    endcase
  endfunction

  // ------------------------------------------------------ control
  typedef enum logic [1:0] {TYPING, ECHO_LF, PARSE, REPLY} state_e;
  state_e state = TYPING;
  logic [7:0] next_char;
  assign next_char = reply_char(reply, idx, sw_snap);

  always_ff @(posedge clk) begin
    tx_write <= 1'b0;
    if (rst) begin
      state <= TYPING;
      len   <= '0;
      led   <= '0;
    end else case (state)
      TYPING:
        if (rx_valid && !tx_full) begin
          if (rx_data == CR) begin
            tx_data  <= CR;               // echo Enter as CR LF
            tx_write <= 1'b1;
            state    <= ECHO_LF;
          end else if (rx_data == BS || rx_data == DEL) begin
            if (len != 0) begin
              len      <= len - 1'b1;
              tx_data  <= BS;             // the terminal moves back
              tx_write <= 1'b1;
            end
          end else if (len != 4'd15) begin
            line[len] <= rx_data;
            len       <= len + 1'b1;
            tx_data   <= rx_data;         // echo
            tx_write  <= 1'b1;
          end
        end
      ECHO_LF:
        if (!tx_full) begin
          tx_data  <= LF;
          tx_write <= 1'b1;
          cmd      <= line[0] | 8'h20;    // 'L' -> 'l'; '?' stays '?'
          value    <= '0;
          digits   <= '0;
          bad      <= 1'b0;
          pidx     <= 4'd1;
          state    <= (len == 0) ? TYPING : PARSE;
        end
      PARSE:                              // one character per clock
        if (pidx < len) begin
          if (is_hex(line[pidx])) begin
            value <= {value[11:0], hex_val(line[pidx])};
            if (digits != 3'd7) digits <= digits + 1'b1;
          end else if (line[pidx] != " ") begin
            bad <= 1'b1;
          end
          pidx <= pidx + 1'b1;
        end else begin                    // done: run the command
          reply   <= decided;
          sw_snap <= sw;
          if (decided == R_OK) led <= value;
          idx     <= '0;
          len     <= '0;
          state   <= REPLY;
        end
      REPLY:
        if (!tx_full && !tx_write) begin  // one byte per two clocks
          if (next_char == 8'd0) state <= TYPING;
          else begin
            tx_data  <= next_char;
            tx_write <= 1'b1;
            idx      <= idx + 1'b1;
          end
        end
      default: state <= TYPING;
    endcase
  end
endmodule
