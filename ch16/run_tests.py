"""run_tests.py - Project 16: run test_debug.py on the design as shipped
(expected to fail: that is the planted bug) and on the fixed design.

  pytest -v run_tests.py
"""
import os
from pathlib import Path

import pytest
from cocotb_tools.runner import get_runner

HERE = Path(__file__).resolve().parent
COMMON = ["sync_2ff.sv", "baud_gen.sv", "uart_rx.sv", "uart_tx.sv",
          "ram_sdp.sv", "uart_la.sv", "debug_top.sv"]


def run(fixed: bool):
    counter = ["press_counter_fixed.sv", "debounce.sv"] if fixed \
        else ["press_counter.sv"]
    build_dir = HERE / "build" / ("fixed" if fixed else "bug")
    runner = get_runner(os.environ.get("SIM", "verilator"))
    runner.build(sources=[HERE / f for f in COMMON + counter],
                 hdl_toplevel="debug_top",
                 parameters={"CLK_HZ": 100_000_000, "BAUD": 1_000_000},
                 build_args=["-Wno-fatal"], build_dir=build_dir,
                 timescale=("1ns", "1ps"))
    runner.test(hdl_toplevel="debug_top", test_module="test_debug",
                test_dir=HERE, build_dir=build_dir,
                extra_env={"FIXED": "1" if fixed else "0",
                           "OUT_DIR": str(HERE / "build")},
                results_xml=str(build_dir / "results.xml"))


def test_planted_bug_is_seen():
    """The shipped design counts one press several times."""
    with pytest.raises(SystemExit):
        run(fixed=False)


def test_fixed_design():
    run(fixed=True)
