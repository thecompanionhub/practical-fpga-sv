# Makefile - Project 11 tests: the TMDS encoder, and the video core in
# both modes, which also saves frame_bars.ppm and frame_fb.ppm.
CORE = video_timing.sv sprite_ctrl.sv frame_buffer.sv renderer.sv \
       video_core.sv tb_video.sv
LOGS = build/tmds.log build/bars.log build/fb.log build/paint.log

all: $(LOGS)
	@echo "ALL CHAPTER 11 TESTS PASSED"

picture.hex: gen_picture.py
	python3 gen_picture.py

build/tmds.log: tmds_encoder.sv tb_tmds.sv
	@mkdir -p build
	iverilog -g2012 -o build/tmds.vvp $^
	vvp -n build/tmds.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/bars.log: $(CORE) picture.hex
	@mkdir -p build
	iverilog -g2012 -o build/bars.vvp $(CORE)
	vvp -n build/bars.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/fb.log: $(CORE) picture.hex
	@mkdir -p build
	iverilog -g2012 -P tb_video.MODE=1 -o build/fb.vvp $(CORE)
	vvp -n build/fb.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/paint.log: $(CORE) picture.hex build/fb.log
	@mkdir -p build
	cp frame_fb.ppm build/frame_fb_clean.ppm
	iverilog -g2012 -P tb_video.MODE=1 -P tb_video.PAINT=1 \
	  -o build/paint.vvp $(CORE)
	vvp -n build/paint.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }
	mv build/frame_fb_clean.ppm frame_fb.ppm

clean:
	rm -rf build *.ppm
.PHONY: all clean
