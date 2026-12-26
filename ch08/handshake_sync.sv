// handshake_sync.sv - move a multi-bit value from clk_a to clk_b safely.
// A holds the data stable and raises req; B synchronizes req, captures the
// data (stable by then), and answers with ack; A waits for ack to return.
module handshake_sync #(parameter int unsigned W = 16) (
  input  logic         clk_a,
  input  logic         send_a,     // pulse: send data_a
  input  logic [W-1:0] data_a,
  output logic         busy_a,     // a transfer is in progress
  input  logic         clk_b,
  output logic         valid_b,    // pulse: data_b has a new value
  output logic [W-1:0] data_b
);
  logic ack_b = 1'b0;               // owned by clk_b, declared early

  // ---- domain A ----
  logic         req_a = 1'b0;
  logic [W-1:0] hold_a = '0;       // stays stable while req is up
  (* ASYNC_REG = "TRUE" *) logic [1:0] ack_sync_a = '0;

  always_ff @(posedge clk_a) begin
    ack_sync_a <= {ack_sync_a[0], ack_b};
    if (!req_a && !ack_sync_a[1] && send_a) begin
      hold_a <= data_a;
      req_a  <= 1'b1;
    end else if (req_a && ack_sync_a[1]) begin
      req_a  <= 1'b0;               // B has the data: drop the request
    end
  end
  assign busy_a = req_a || ack_sync_a[1];

  // ---- domain B ----
  (* ASYNC_REG = "TRUE" *) logic [1:0] req_sync_b = '0;

  always_ff @(posedge clk_b) begin
    req_sync_b <= {req_sync_b[0], req_a};
    valid_b    <= 1'b0;
    if (req_sync_b[1] && !ack_b) begin
      data_b  <= hold_a;            // safe: hold_a has been stable for ages
      valid_b <= 1'b1;
      ack_b   <= 1'b1;
    end else if (!req_sync_b[1]) begin
      ack_b   <= 1'b0;
    end
  end
endmodule
