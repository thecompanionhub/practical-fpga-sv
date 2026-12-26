// adt7420_reader.sv - Project 10: read an ADT7420 temperature sensor over
// I2C (Digilent Pmod TMP2). Reads the ID register and the temperature,
// about PERIOD_HZ times a second, using a small table of I2C commands.
module adt7420_reader #(
  parameter int unsigned CLK_HZ    = 100_000_000,
  parameter int unsigned SCL_HZ    = 100_000,
  parameter int unsigned PERIOD_HZ = 4,
  parameter logic [6:0]  ADDR      = 7'h4B     // set by jumpers: check
) (
  input  logic        clk,
  input  logic        rst,
  output logic        scl_o,
  input  logic        scl_i,
  output logic        sda_o,
  input  logic        sda_i,
  output logic [7:0]  dev_id,     // 0xCB for an ADT7420
  output logic [15:0] temp_raw,   // 13-bit mode: degrees C x 16, << 3
  output logic        present,    // the sensor answered last time
  output logic        updated
);
  typedef enum logic [1:0] {START, STOP, WRITE, READ} cmd_e;
  logic       m_valid = 1'b0, m_ready, m_ack, m_done, m_send_ack;
  logic [1:0] m_cmd;
  logic [7:0] m_wdata, m_rdata;

  i2c_master #(.QUARTER(CLK_HZ / SCL_HZ / 4)) u_i2c (
    .clk(clk), .rst(rst), .cmd_valid(m_valid), .cmd(m_cmd),
    .wdata(m_wdata), .send_ack(m_send_ack), .ready(m_ready),
    .rdata(m_rdata), .got_ack(m_ack), .done(m_done),
    .scl_o(scl_o), .scl_i(scl_i), .sda_o(sda_o), .sda_i(sda_i));

  // ---- the command table: one pass reads the ID, then the temperature
  localparam int unsigned STEPS = 15;
  localparam logic [7:0]  AW = {ADDR, 1'b0}, AR = {ADDR, 1'b1};
  logic [3:0] step = '0;
  always_comb begin
    m_cmd = WRITE; m_wdata = 8'h00; m_send_ack = 1'b0;
    case (step)
      4'd0:  m_cmd = START;
      4'd1:  m_wdata = AW;                       // address, write
      4'd2:  m_wdata = 8'h0B;                    // pointer: ID register
      4'd3:  m_cmd = START;                      // repeated start
      4'd4:  m_wdata = AR;                       // address, read
      4'd5:  m_cmd = READ;                       // ID byte, then NACK
      4'd6:  m_cmd = STOP;
      4'd7:  m_cmd = START;
      4'd8:  m_wdata = AW;
      4'd9:  m_wdata = 8'h00;                    // pointer: temperature
      4'd10: m_cmd = START;
      4'd11: m_wdata = AR;
      4'd12: begin m_cmd = READ; m_send_ack = 1'b1; end   // MSB, ACK
      4'd13: m_cmd = READ;                                // LSB, NACK
      default: m_cmd = STOP;                     // step 14
    endcase
  end

  localparam int unsigned WAIT_CLKS = CLK_HZ / PERIOD_HZ;
  logic [$clog2(WAIT_CLKS)-1:0] timer = '0;
  logic waiting = 1'b1, issued = 1'b0, nack = 1'b0;

  always_ff @(posedge clk) begin
    m_valid <= 1'b0;
    updated <= 1'b0;
    if (rst) begin
      waiting <= 1'b1;
      issued  <= 1'b0;
      timer   <= '0;
      step    <= '0;
      present <= 1'b0;
    end else if (waiting) begin
      if (timer == $bits(timer)'(WAIT_CLKS - 1)) begin
        waiting <= 1'b0;
        step    <= '0;
        nack    <= 1'b0;
      end else timer <= timer + 1'b1;
    end else if (!issued) begin
      if (m_ready) begin
        m_valid <= 1'b1;
        issued  <= 1'b1;
      end
    end else if (m_done) begin
      issued <= 1'b0;
      if (m_cmd == WRITE && !m_ack) begin
        nack <= 1'b1;                     // nobody answered: finish now
        step <= 4'(STEPS - 1);
      end else if (step == 4'(STEPS - 1)) begin
        waiting <= 1'b1;
        timer   <= '0;
        present <= !nack;
        updated <= !nack;
      end else begin
        step <= step + 1'b1;
      end
      case (step)
        4'd5:  dev_id          <= m_rdata;
        4'd12: temp_raw[15:8]  <= m_rdata;
        4'd13: temp_raw[7:0]   <= m_rdata;
        default: ;
      endcase
    end
  end
endmodule
