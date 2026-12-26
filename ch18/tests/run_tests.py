"""run_tests.py - Project 18: the accelerator's unit tests on both
simulators.   pytest -v tests/run_tests.py
"""
import os
from pathlib import Path

import pytest
from cocotb_tools.runner import get_runner

HERE = Path(__file__).resolve().parent
SIMS = os.environ.get("SIMS", "verilator icarus").split()


@pytest.mark.parametrize("sim", SIMS)
def test_accel(sim):
    build_dir = HERE.parent / "build" / f"{sim}_accel"
    runner = get_runner(sim)
    runner.build(sources=[HERE.parent / "rtl" / "matmul_accel.sv"],
                 hdl_toplevel="matmul_accel", build_dir=build_dir,
                 build_args=["-Wno-fatal"] if sim == "verilator" else [],
                 timescale=("1ns", "1ps"))
    runner.test(hdl_toplevel="matmul_accel", test_module="test_accel",
                test_dir=HERE, build_dir=build_dir,
                results_xml=str(build_dir / "results.xml"))
