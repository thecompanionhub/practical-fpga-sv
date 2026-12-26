"""run_tests.py - Project 14: build and run the cocotb tests for every
SPI mode and two clock speeds, on Verilator and Icarus Verilog.

  pytest -v run_tests.py                 # everything
  pytest -v run_tests.py -k verilator    # one simulator
  pytest -v run_tests.py -k "mode3"      # one mode
"""
import os
from pathlib import Path

import pytest
from cocotb_tools.runner import get_runner

HERE = Path(__file__).resolve().parent
SIMS = os.environ.get("SIMS", "verilator icarus").split()
MODES = [(0, 0), (0, 1), (1, 0), (1, 1)]


@pytest.mark.parametrize("sim", SIMS)
@pytest.mark.parametrize("half", [2, 5])
@pytest.mark.parametrize("cpol,cpha", MODES,
                         ids=[f"mode{2 * p + h}" for p, h in MODES])
def test_spi_master(sim, half, cpol, cpha):
    params = {"CPOL": cpol, "CPHA": cpha, "HALF": half}
    build_dir = HERE / "build" / f"{sim}_m{2 * cpol + cpha}_h{half}"
    runner = get_runner(sim)
    runner.build(
        sources=[HERE / "spi_master.sv"],
        hdl_toplevel="spi_master",
        parameters=params,
        build_dir=build_dir,
        build_args=["-Wno-fatal"] if sim == "verilator" else [],
        timescale=("1ns", "1ps"),
    )
    runner.test(
        hdl_toplevel="spi_master",
        test_module="test_spi_master",
        test_dir=HERE,
        build_dir=build_dir,
        extra_env={k: str(v) for k, v in params.items()},
        results_xml=str(build_dir / "results.xml"),
    )
