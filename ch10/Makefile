# Makefile - Project 10 tests: SPI in all four modes, the ADXL362
# reader, and the ADT7420 reader with and without a sensor present.
SPI = spi_master.sv
ACL = spi_master.sv spi_xfer.sv adxl362_reader.sv adxl362_model.sv \
      tb_adxl362.sv
I2C = sync_2ff.sv i2c_master.sv adt7420_reader.sv adt7420_model.sv \
      tb_adt7420.sv
LOGS = build/mode0.log build/mode1.log build/mode2.log build/mode3.log \
       build/adxl362.log build/adt7420.log build/absent.log

all: $(LOGS)
	@echo "ALL CHAPTER 10 TESTS PASSED"

build/mode%.log: $(SPI) tb_spi_modes.sv
	@mkdir -p build
	iverilog -g2012 -P tb_spi_modes.MODE=$* -o build/mode$*.vvp $^
	vvp -n build/mode$*.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/adxl362.log: $(ACL)
	@mkdir -p build
	iverilog -g2012 -o build/adxl362.vvp $^
	vvp -n build/adxl362.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/adt7420.log: $(I2C)
	@mkdir -p build
	iverilog -g2012 -o build/adt7420.vvp $^
	vvp -n build/adt7420.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

build/absent.log: $(I2C)
	@mkdir -p build
	iverilog -g2012 -P tb_adt7420.ABSENT=1 -o build/absent.vvp $^
	vvp -n build/absent.vvp > $@
	@grep -q "TEST PASSED" $@ || { cat $@; exit 1; }

clean:
	rm -rf build
.PHONY: all clean
