"""test_fir.py - Project 17: the FIR filter against the Python model.
Every output sample must match fir_model.fir_fixed() exactly.
"""
import os
import random

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge

import fir_model as fm

H = fm.load_coeffs(os.path.join(os.path.dirname(__file__), "coeffs.txt"))
LATENCY = int(os.environ.get("LATENCY", "2"))


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.in_valid.value = 0
    dut.x.value = 0
    dut.rst.value = 1
    await ClockCycles(dut.clk, 3)
    dut.rst.value = 0


async def run(dut, samples, gaps=False):
    """Feed the samples, one per clock or with random gaps, and collect
    every output, with the number of clocks it took to appear."""
    out, delays = [], []
    sent_at = []
    done = False

    async def collect():
        clock = 0
        while not done or len(out) < len(samples):
            await RisingEdge(dut.clk)
            clock += 1
            if int(dut.out_valid.value):
                out.append(dut.y.value.to_signed())
                delays.append(clock - sent_at[len(out) - 1])

    task = cocotb.start_soon(collect())
    clock = 0
    for s in samples:
        while gaps and random.random() < 0.4:
            await FallingEdge(dut.clk)
            dut.in_valid.value = 0
            clock += 1
        await FallingEdge(dut.clk)
        dut.x.value = s
        dut.in_valid.value = 1
        sent_at.append(clock + 1)
        clock += 1
    await FallingEdge(dut.clk)
    dut.in_valid.value = 0
    done = True
    await task
    return out, delays


def check(name, got, x):
    want = fm.fir_fixed(x, H)
    bad = [i for i, (g, w) in enumerate(zip(got, want)) if g != w]
    assert len(got) == len(want), f"{name}: {len(got)} outputs"
    assert not bad, (f"{name}: {len(bad)} wrong, first at {bad[0]}: "
                     f"{got[bad[0]]} instead of {want[bad[0]]}")


@cocotb.test()
async def test_impulse(dut):
    """An impulse gives back the coefficients: the impulse response."""
    await start(dut)
    x = [fm.QMAX] + [0] * 31
    got, delays = await run(dut, x)
    check("impulse", got, x)
    assert set(delays) == {LATENCY}, f"latency {set(delays)}"


@cocotb.test()
async def test_random_full_scale(dut):
    """Random samples over the whole range, with gaps in in_valid."""
    await start(dut)
    x = [random.randint(fm.QMIN, fm.QMAX) for _ in range(2000)]
    got, _ = await run(dut, x, gaps=True)
    check("random", got, x)


@cocotb.test()
async def test_saturation(dut):
    """The worst-case input: each sample has the sign of the coefficient
    it will meet, so the sum exceeds full scale and must be clamped."""
    await start(dut)
    worst = [fm.QMAX if h >= 0 else fm.QMIN for h in reversed(H)]
    # -(-32768) does not fit in 16 bits, so negate with a clamp
    x = worst + [min(-v, fm.QMAX) for v in worst] + worst
    got, _ = await run(dut, x)
    check("saturation", got, x)
    assert fm.QMAX in got and fm.QMIN in got, "nothing was clamped"


@cocotb.test()
async def test_two_tones(dut):
    """A low tone passes, a high tone is removed."""
    await start(dut)
    n = 512
    lo, hi = fm.tone(n, 0.02, 0.45), fm.tone(n, 0.3, 0.45)
    x = [a + b for a, b in zip(lo, hi)]
    got, _ = await run(dut, x)
    check("two tones", got, x)
    out = os.environ.get("OUT_FILE")
    if out:                                  # for the figure in 17.6
        with open(out, "w") as f:
            f.writelines(f"{a} {b}\n" for a, b in zip(x, got))
