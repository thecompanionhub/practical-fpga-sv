`timescale 1ns/1ps
// adxl362_model.sv - a testbench model of the ADXL362's SPI interface.
// Mode 0: data in on the rising edge of SCLK, out on the falling edge.
// Commands 0x0A (write) and 0x0B (read) with an address byte, then data,
// with the address counting up. Checks the bus rules as it goes.
module adxl362_model #(
  parameter real MIN_SCLK_NS = 125.0    // 8 MHz
) (
  input  logic cs_n,
  input  logic sclk,
  input  logic mosi,
  output logic miso
);
  logic [7:0]  regs [64];
  int unsigned errors = 0;
  initial begin
    foreach (regs[i]) regs[i] = 8'h00;
    regs[8'h00] = 8'hAD;                // DEVID_AD
    regs[8'h01] = 8'h1D;                // DEVID_MST
    regs[8'h02] = 8'hF2;                // PARTID
    miso = 1'bz;
  end

  // the testbench sets the acceleration, in milli-g
  task automatic set_axes(input shortint ax, ay, az);
    {regs[8'h0F], regs[8'h0E]} = ax;
    {regs[8'h11], regs[8'h10]} = ay;
    {regs[8'h13], regs[8'h12]} = az;
  endtask

  // ---- bus rules ----
  always @(negedge cs_n)
    if (sclk !== 1'b0) begin
      errors++; $display("ERROR: SCLK not low when CS fell (mode 0)");
    end
  realtime last_rise = 0;
  always @(posedge sclk) begin
    if (cs_n) begin
      errors++; $display("ERROR: SCLK edge with CS high at %0t", $time);
    end
    if (last_rise > 0 && $realtime - last_rise < MIN_SCLK_NS) begin
      errors++; $display("ERROR: SCLK faster than the chip allows");
    end
    last_rise = $realtime;
  end

  // ---- the protocol ----
  logic [7:0] sh, cmd, addr, out;
  int         nbit, nbyte;
  always @(negedge cs_n) begin
    nbit = 0; nbyte = 0; last_rise = 0;
  end
  always @(posedge cs_n) begin
    miso = 1'bz;
    if (nbit != 0) begin
      errors++; $display("ERROR: CS rose in the middle of a byte");
    end
  end

  always @(posedge sclk) if (!cs_n) begin
    sh = {sh[6:0], mosi};
    nbit++;
    if (nbit == 8) begin
      nbit = 0;
      case (nbyte)
        0: cmd = sh;
        1: addr = sh;
        default: begin
          if (cmd == 8'h0A) regs[addr[5:0]] = sh;
          addr++;
        end
      endcase
      nbyte++;
    end
  end

  // read data goes out MSB first, changing on falling edges
  always @(negedge sclk) if (!cs_n) begin
    if (nbit == 0 && nbyte >= 2 && cmd == 8'h0B) out = regs[addr[5:0]];
    if (nbyte >= 2 && cmd == 8'h0B) begin
      miso = out[7];
      out  = out << 1;
    end else miso = 1'b0;
  end
endmodule
