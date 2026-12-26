// tb_alu.sv - Project 3: self-checking testbench for the 8-bit ALU.
// Runs unchanged in Verilator 5 (--timing), Icarus Verilog and Vivado XSIM.
`timescale 1ns/1ps
module tb_alu;
  import alu_pkg::*;

  logic [7:0] a, b, y;
  op_e        op;
  flags_t     flags;

  alu dut (.a(a), .b(b), .op(op), .y(y), .flags(flags));

  int unsigned n_checks = 0;
  int unsigned n_errors = 0;
  localparam int unsigned MAX_REPORTS = 10;  // stop printing after this many

  // ---- reference model: written differently from the RTL on purpose ----
  task automatic model(input op_e o, input logic [7:0] x, z,
                       output logic [7:0] ry, output flags_t rf);
    int ux = int'(x);              // 0..255
    int uz = int'(z);
    int sx = int'($signed(x));     // -128..127
    int sz = int'($signed(z));
    int r  = 0;
    rf = '0;
    case (o)
      OP_ADD: begin r = ux + uz; rf.carry = (r > 255);
                    rf.ovf = (sx + sz > 127) || (sx + sz < -128); end
      OP_SUB: begin r = ux - uz; rf.carry = (r < 0);
                    rf.ovf = (sx - sz > 127) || (sx - sz < -128); end
      OP_AND: r = ux & uz;
      OP_OR:  r = ux | uz;
      OP_XOR: r = ux ^ uz;
      OP_SHL: r = ux << (uz % 8);
      OP_SHR: r = ux >> (uz % 8);
      OP_SLT: r = (sx < sz) ? 1 : 0;
      default: r = 0;
    endcase
    ry      = r[7:0];
    rf.zero = (ry == 8'h00);
    rf.neg  = ry[7];
  endtask

  // ---- compare one result against expected values ----
  task automatic check(input logic [7:0] exp_y, input flags_t exp_f,
                       input string where);
    n_checks++;
    if (y !== exp_y || flags !== exp_f) begin
      n_errors++;
      if (n_errors <= MAX_REPORTS)
        $display("ERROR %s: %s a=%h b=%h  got y=%h f=%b  expected y=%h f=%b",
                 where, op.name(), a, b, y, flags, exp_y, exp_f);
    end
  endtask

  // ---- drive inputs, wait for the logic to settle, check ----
  task automatic apply(input op_e o, input logic [7:0] x, z,
                       input string where);
    logic [7:0] ey;
    flags_t     ef;
    op = o; a = x; b = z;
    #1;
    model(o, x, z, ey, ef);
    check(ey, ef, where);
  endtask

  // ---- golden vectors produced by gen_vectors.py ----
  task automatic run_vector_file(input string path);
    int fd;
    logic [2:0] f_op;
    logic [3:0] f_fl;
    logic [7:0] f_a, f_b, f_y;
    fd = $fopen(path, "r");
    if (fd == 0) $fatal(1, "cannot open %s", path);
    // one vector per line: op a b y flags, all in hex
    while ($fscanf(fd, "%h %h %h %h %h\n",
                   f_op, f_a, f_b, f_y, f_fl) == 5) begin
      op = op_e'(f_op); a = f_a; b = f_b;
      #1;
      check(f_y, flags_t'(f_fl), "vector");
    end
    $fclose(fd);
  endtask

  int seed;

  initial begin
    // 1. Directed corner cases
    apply(OP_ADD, 8'h7F, 8'h01, "directed");   // signed overflow
    apply(OP_ADD, 8'hFF, 8'h01, "directed");   // carry out, result zero
    apply(OP_SUB, 8'h00, 8'h01, "directed");   // borrow
    apply(OP_SUB, 8'h80, 8'h01, "directed");   // signed overflow
    apply(OP_SLT, 8'h80, 8'h7F, "directed");   // -128 < 127
    apply(OP_SHL, 8'h81, 8'h01, "directed");

    // 2. Golden vectors from a file
    run_vector_file("vectors.txt");

    // 3. Random vectors (seeded, so a failure can be repeated)
    seed = 12345;
    void'($urandom(seed));
    repeat (2000)
      apply(op_e'($urandom_range(7)), 8'($urandom), 8'($urandom), "random");

    // 4. Exhaustive: every op, every a, every b
    for (int o = 0; o < 8; o++)
      for (int i = 0; i < 256; i++)
        for (int j = 0; j < 256; j++)
          apply(op_e'(o), 8'(i), 8'(j), "exhaustive");

    // ---- report ----
    if (n_errors == 0)
      $display("TEST PASSED: %0d checks", n_checks);
    else
      $display("TEST FAILED: %0d errors in %0d checks", n_errors, n_checks);
    $finish;
  end
endmodule
