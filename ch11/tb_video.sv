// tb_video.sv - Project 11: check the 640 x 480 timing on the outputs and
// save one frame as an image. -P tb_video.MODE=1 shows the frame buffer;
// -P tb_video.PAINT=1 also holds "right" and "paint" and checks the trail.
`timescale 1ns/1ps
module tb_video #(parameter bit MODE = 1'b0, parameter bit PAINT = 1'b0);
  logic clk = 1'b0, rst = 1'b1;
  always #20 clk = ~clk;                         // 25 MHz pixel clock

  logic [7:0] r, g, b;
  logic       de, hs, vs;
  video_core dut (.clk(clk), .rst(rst), .mode(MODE), .paint(PAINT),
    .up(1'b0), .down(1'b0), .left(1'b0), .right(PAINT),
    .r(r), .g(g), .b(b), .de(de), .hs(hs), .vs(vs));

  int unsigned errors = 0;
  task automatic check(input string what, input int got, want);
    if (got != want) begin
      errors++;
      if (errors < 10)
        $display("ERROR: %s is %0d, expected %0d", what, got, want);
    end
  endtask

  // ---- measure everything in pixel clocks, as a monitor would ----
  int unsigned n = 0;                 // clocks since the start
  int unsigned hs_fall = 0, vs_fall = 0, de_run = 0, de_lines = 0;
  int unsigned n_lines = 0, n_frames = 0;
  logic hs_d = 1'b1, vs_d = 1'b1, de_d = 1'b0;
  always @(posedge clk) if (!rst) begin
    n++;
    if (hs_d && !hs) begin                       // hsync falls
      if (hs_fall != 0) check("line length", n - hs_fall, 800);
      hs_fall = n;
      n_lines++;
    end
    if (!hs_d && hs) check("hsync width", n - hs_fall, 96);
    if (vs_d && !vs) begin                       // vsync falls
      if (vs_fall != 0) begin
        check("frame length", n - vs_fall, 800 * 525);
        check("lines with picture", de_lines, 480);
      end
      vs_fall = n;
      de_lines = 0;
      n_frames++;
    end
    if (!vs_d && vs) check("vsync width", n - vs_fall, 2 * 800);
    if (de) de_run++;
    if (de_d && !de) begin                       // end of a picture line
      check("pixels per line", de_run, 640);
      de_run = 0;
      de_lines++;
    end
    hs_d = hs; vs_d = vs; de_d = de;
  end

  // ---- save the second frame as a PPM image (plain text format) ----
  int fd = 0;
  always @(posedge clk) begin
    if (n_frames == 1 && fd == 0 && de) begin
      if (MODE) fd = $fopen("frame_fb.ppm", "w");
      else      fd = $fopen("frame_bars.ppm", "w");
      $fwrite(fd, "P3\n640 480\n255\n");
    end
    if (fd != 0 && n_frames == 1 && de)
      $fwrite(fd, "%0d %0d %0d\n", r, g, b);
  end

  initial begin
    repeat (4) @(posedge clk);
    rst = 1'b0;
    wait (n_frames == 3);
    $fclose(fd);
    check("frames seen", n_frames, 3);
    if (PAINT) begin       // the sprite started at (312, 232) and moved
      check("painted pixel 1", dut.u_fb.mem[60 * 160 + 80], 4'hE);
      check("painted pixel 2", dut.u_fb.mem[60 * 160 + 81], 4'hE);
      check("sprite x", dut.sx, 312 + 2 * 3);
    end
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED: %0d errors", errors);
    $finish;
  end
endmodule
