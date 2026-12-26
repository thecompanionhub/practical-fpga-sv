# Practical FPGA Design with SystemVerilog: companion code

This repository holds all the code for the book *Practical FPGA Design with
SystemVerilog: Design, Simulate, Verify, and Deploy Digital Hardware Through
Working Projects* by Riley Corey. Every listing in the book is a file here,
together with the testbenches, constraints, scripts and data the projects
need.

## Quick start

```
git clone https://github.com/thecompanionhub/practical-fpga-sv.git
cd practical-fpga-sv
bash scripts/check_versions.sh     # compare your tools with versions.txt
make -C ch01                    # run one chapter's tests
make                            # run every chapter's tests
```

Every chapter folder is self-contained: modules that several chapters use,
such as `sync_2ff.sv` or `display_pkg.sv`, are copied into each chapter that
needs them, so you can work in one folder without the others. Running `make`
in a chapter folder runs that chapter's tests; the comment at the top of each
`Makefile` lists its other targets.

## The projects

| Folder | Chapter | Project |
|---|---|---|
| ch01 | From HDL to Bitstream | Blinky built three ways |
| ch02 | SystemVerilog for Synthesis | Hex-to-seven-segment display driver |
| ch03 | Testbenches That Check Themselves | 8-bit ALU with a self-checking testbench |
| ch04 | Sequential Logic, Resets and State Machines | Reaction-timer game |
| ch05 | Counters, Timers and PWM | LED dimmer and servo controller |
| ch06 | Memories and FIFOs | Block-RAM FIFO with a test harness |
| ch07 | Clocks, Constraints and Timing Closure | Break a timing path, then fix it |
| ch08 | Crossing Clock Domains Safely | Asynchronous FIFO between two clocks |
| ch09 | UART | Echo and command console |
| ch10 | SPI and I2C | Read a sensor over Pmod |
| ch11 | Video Output: VGA and HDMI | Pattern generator and moving sprite |
| ch12 | Assertions and Functional Coverage | Assertion and coverage suite |
| ch13 | Constrained Random and a UVM-Style Testbench | Constrained-random UART verification |
| ch14 | cocotb and Continuous Integration | cocotb regression for the SPI controller |
| ch15 | Formal Verification | Prove the FIFO never overflows |
| ch16 | Debugging on Real Hardware | A UART logic analyzer finds a planted bug |
| ch17 | Pipelined Arithmetic and Fixed Point | Pipelined FIR filter |
| ch18 | Capstone | RISC-V system with a matrix-multiply accelerator |

## Boards

Every project builds for two boards:

- **Digilent Basys 3** (AMD Artix-7 XC7A35T) with AMD Vivado. Chapters 1 to 7
  have `make bit BOARD=basys3`. For the later chapters, run
  `scripts/vivado_build.tcl` with the chapter's top level, `basys3.xdc` and
  sources, as the comment at the top of the script shows.
- **Sipeed Tang Nano 20K** (Gowin GW2AR-18) with the open-source flow: Yosys
  with the slang front end, nextpnr-himbaechel and gowin_pack. Use
  `make bit BOARD=tangnano20k` where a Makefile has it, or the chapter's
  `build_open.sh`. With the YoWASP builds of Yosys, set
  `SLANG_OPTS="--threads 1"`.
- Chapters 2, 5 and 10 use external parts on Tang Nano 20K header pins, so
  their `tangnano20k.cst` has `<pin>` marks. Fill them in on a copy and build
  with `make bit BOARD=tangnano20k CST=my_pins.cst` (Chapter 10:
  `CST=my_pins.cst bash build_open.sh`).

Appendix B of the book explains how to port the projects to the Arty A7,
Nexys A7, DE10-Lite, iCEBreaker and Spartan UltraScale+ SCU35 boards.

## Tools

`versions.txt` lists the versions the code was last tested with. In short:
Verilator 5.054 (Parts I and II also with 5.020), Icarus Verilog 12,
Yosys 0.72 with slang, nextpnr 0.11.1, apycula 0.32, cocotb 2.1, Python 3
with NumPy and SciPy, SymbiYosys with z3 (Chapter 15), and
`riscv64-unknown-elf-gcc` 13.2 (Chapter 18). Chapter 18's instruction tests
fetch [riscv-tests](https://github.com/riscv-software-src/riscv-tests) on
first use.

Chapters 12, 13, 16, 17 and 18 need a Verilator recent enough for their
SystemVerilog features (5.054 was used). Point the Makefiles at a particular
build with `make VERILATOR=/path/to/verilator`.

## What was and was not tested

All simulations, lint checks, formal proofs and Tang Nano 20K bitstream builds
in this repository were run before publication (the header-pin builds with
test pin numbers). The following were **not**:

- Vivado builds, the Vivado simulator (XSIM) and the Basys 3 bitstreams.
- Loading any bitstream onto a board, so pin assignments and button polarity
  should be checked against your board's documentation (Chapter 4 shows how).
- The GitHub Actions workflow in `.github/workflows/ci.yml`.

If something does not work, please open an issue with the chapter, your tool
versions and the full error message.

## Errata

When the book and this repository disagree, trust the repository. Corrections
are listed in the issues marked `errata`.

## License

The code is released under the MIT License; see `LICENSE`. The book's text
and figures are not covered by this license.
