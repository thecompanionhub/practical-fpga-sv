"""run_tests.py - Project 17: both FIR versions on both simulators.

  pytest -v run_tests.py
"""
import os
from pathlib import Path

import pytest
from cocotb_tools.runner import get_runner

HERE = Path(__file__).resolve().parent
SIMS = os.environ.get("SIMS", "verilator icarus").split()
LATENCY = {"fir_direct": 2, "fir_pipe": 4}


@pytest.mark.parametrize("sim", SIMS)
@pytest.mark.parametrize("top", ["fir_direct", "fir_pipe"])
def test_fir(sim, top):
    build_dir = HERE / "build" / f"{sim}_{top}"
    runner = get_runner(sim)
    runner.build(sources=[HERE / "fir_coeffs_pkg.sv",
                          HERE / "fir_round_sat.sv", HERE / f"{top}.sv"],
                 hdl_toplevel=top, build_dir=build_dir,
                 build_args=["-Wno-fatal"] if sim == "verilator" else [],
                 timescale=("1ns", "1ps"))
    runner.test(hdl_toplevel=top, test_module="test_fir", test_dir=HERE,
                build_dir=build_dir,
                extra_env={"LATENCY": str(LATENCY[top]),
                           "OUT_FILE": str(build_dir / "two_tones.txt")},
                results_xml=str(build_dir / "results.xml"))
