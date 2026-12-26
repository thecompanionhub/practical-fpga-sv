"""test_spi_master.py - Project 14: cocotb tests for spi_master.

The mode and speed come from the environment (CPOL, CPHA, HALF), so the
same tests run for every configuration. run_tests.py builds and runs
them; each async function marked @cocotb.test() is one test.
"""
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge

from spi_model import SpiMode, SpiMonitor, SpiPeripheral

CLK_NS = 10                                  # a 100 MHz clock
MODE = SpiMode(int(os.environ.get("CPOL", 0)),
               int(os.environ.get("CPHA", 0)))
HALF = int(os.environ.get("HALF", 4))


async def setup(dut):
    """Start the clock, reset the design, return the models."""
    cocotb.start_soon(Clock(dut.clk, CLK_NS, unit="ns").start())
    dut.start.value = 0
    dut.tx_byte.value = 0
    dut.rst.value = 1
    await ClockCycles(dut.clk, 3)
    dut.rst.value = 0
    await ClockCycles(dut.clk, 2)
    mon = SpiMonitor(dut, MODE, HALF, CLK_NS)
    mon.start()
    return SpiPeripheral(dut, MODE), mon


async def exchange(dut, peri, tx: int, rx: int):
    """One transfer: the controller sends tx, the peripheral sends rx.
    Returns (byte the design received, byte the peripheral received)."""
    task = cocotb.start_soon(peri.transfer(rx))
    await FallingEdge(dut.clk)               # change inputs between edges
    dut.tx_byte.value = tx
    dut.start.value = 1
    await FallingEdge(dut.clk)
    dut.start.value = 0
    while not int(dut.done.value):
        await RisingEdge(dut.clk)
    got_by_design = int(dut.rx_byte.value)
    got_by_peri = await task
    return got_by_design, got_by_peri


@cocotb.test()
async def test_one_byte(dut):
    """A single transfer each way, with patterns that show bit order."""
    peri, mon = await setup(dut)
    d, p = await exchange(dut, peri, 0xA5, 0x3C)
    assert d == 0x3C, f"design received {d:#04x}, expected 0x3c"
    assert p == 0xA5, f"peripheral received {p:#04x}, expected 0xa5"
    assert mon.edges_seen == 16, f"{mon.edges_seen} SCLK edges, not 16"
    assert not mon.errors, mon.errors[0]
    assert not peri.errors, peri.errors[0]


@cocotb.test()
async def test_random_bytes(dut):
    """Many random transfers with random pauses between them."""
    peri, mon = await setup(dut)
    cocotb.start_soon(mon.check_idle(1_000_000))
    for n in range(200):
        tx, rx = random.randrange(256), random.randrange(256)
        d, p = await exchange(dut, peri, tx, rx)
        assert (d, p) == (rx, tx), \
            f"transfer {n}: sent {tx:#04x}/{rx:#04x}, got {p:#04x}/{d:#04x}"
        await ClockCycles(dut.clk, random.randint(0, 5))
    assert not mon.errors, mon.errors[0]
    assert not peri.errors, peri.errors[0]
    dut._log.info("200 random transfers in mode %d",
                  2 * MODE.cpol + MODE.cpha)


@cocotb.test()
async def test_done_pulse(dut):
    """done is high for exactly one clock, and busy falls with it."""
    peri, _ = await setup(dut)
    task = cocotb.start_soon(exchange(dut, peri, 0x0F, 0xF0))
    high = 0
    while not task.done():
        await RisingEdge(dut.clk)
        if int(dut.done.value):
            high += 1
            assert not int(dut.busy.value), "busy is still high with done"
    assert high == 1, f"done was high for {high} clocks"


@cocotb.test()
async def test_reset_mid_transfer(dut):
    """A reset in the middle of a byte leaves the bus idle and ready."""
    peri, mon = await setup(dut)
    cocotb.start_soon(peri.transfer(0xFF))   # never finishes: abandoned
    await FallingEdge(dut.clk)
    dut.tx_byte.value = 0x81
    dut.start.value = 1
    await FallingEdge(dut.clk)
    dut.start.value = 0
    await ClockCycles(dut.clk, 5 * HALF)     # part of the way through
    dut.rst.value = 1
    await ClockCycles(dut.clk, 2)
    dut.rst.value = 0
    await ClockCycles(dut.clk, 2)
    assert not int(dut.busy.value), "busy after reset"
    assert int(dut.sclk.value) == MODE.cpol, "SCLK not idle after reset"
    peri = SpiPeripheral(dut, MODE)          # a fresh peripheral
    d, p = await exchange(dut, peri, 0x5A, 0xC3)
    assert (d, p) == (0xC3, 0x5A), f"after reset: got {p:#04x}/{d:#04x}"
