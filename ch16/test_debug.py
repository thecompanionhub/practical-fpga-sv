"""test_debug.py - Project 16: the logic analyzer, and the planted bug,
in simulation. A Python UART talks to the analyzer with the same protocol
functions that la_host.LogicAnalyzer uses on the board, and a model of a
bouncing button presses the button once.
"""
import os

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, Timer

import la_host

CLK_HZ = 100_000_000
BIT_NS = 1000                          # the simulation runs at 1 Mbaud
DIV = 2999                             # one sample every 30 us
FIXED = os.environ.get("FIXED", "0") == "1"

# A model of a contact that bounces for about 1.5 ms on press and 1 ms on
# release: (time in us after the press starts, level). Not measured data.
PRESS = [(0, 1), (120, 0), (250, 1), (400, 0), (520, 1), (800, 0),
         (900, 1), (1500, 1)]
RELEASE = [(0, 0), (90, 1), (200, 0), (330, 1), (450, 0), (1000, 0)]


class SimUart:
    """A UART at the other end of the design's rx and tx pins."""

    def __init__(self, dut):
        self.dut = dut
        dut.rx.value = 1

    async def send(self, data: bytes):
        for b in data:
            bits = [0] + [(b >> i) & 1 for i in range(8)] + [1]
            for bit in bits:
                self.dut.rx.value = bit
                await Timer(BIT_NS, unit="ns")

    async def recv(self, n: int) -> bytes:
        out = bytearray()
        for _ in range(n):
            await FallingEdge(self.dut.tx)        # start bit
            await Timer(BIT_NS * 3 // 2, unit="ns")
            b = 0
            for i in range(8):
                b |= int(self.dut.tx.value) << i
                await Timer(BIT_NS, unit="ns")
            out.append(b)
        return bytes(out)

    async def xfer(self, data: bytes, n_reply: int) -> bytes:
        rx = cocotb.start_soon(self.recv(n_reply))
        await self.send(data)
        return await rx


async def bounce(dut, edges):
    t0 = 0
    for t, level in edges:
        await Timer(max(t - t0, 1), unit="us")
        dut.btn.value = level
        t0 = t


@cocotb.test()
async def test_one_press(dut):
    """Press once; capture with the analyzer; count the presses."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    uart = SimUart(dut)
    dut.btn.value = 0
    dut.rst.value = 1
    await ClockCycles(dut.clk, 5)
    dut.rst.value = 0
    await ClockCycles(dut.clk, 5)

    reply = await uart.xfer(la_host.cmd_config(0x0001, 0x0001, DIV), 3)
    assert reply == la_host.CONFIG_REPLY, f"config reply {reply!r}"
    assert await uart.xfer(la_host.CMD_ARM, 1) == la_host.ARM_REPLY
    await Timer(8, unit="ms")          # fill the pre-trigger samples

    await bounce(dut, PRESS)           # one press, held for 15 ms
    await Timer(15, unit="ms")
    await bounce(dut, RELEASE)
    await Timer(8, unit="ms")          # past the end of the capture

    status = la_host.parse_status(await uart.xfer(la_host.CMD_STATUS, 1))
    assert status == "done", f"analyzer status is {status}"
    raw = await uart.xfer(la_host.CMD_READ, 2 * 1024)
    samples = la_host.parse_samples(raw)

    name = "capture_fixed.vcd" if FIXED else "capture_bug.vcd"
    la_host.write_vcd(os.path.join(os.environ.get("OUT_DIR", "."), name),
                      samples, [("btn_raw", 0, 1), ("btn_s", 1, 1),
                                ("press", 2, 1), ("count", 8, 8)],
                      period_ns=(DIV + 1) * 10, trigger_index=256)
    counts = [la_host.field(s, 8, 8) for s in samples]
    rises = sum(1 for a, b in zip(samples, samples[1:])
                if not a & 1 and b & 1)
    dut._log.info("button rose %d times; count went from %d to %d",
                  rises, counts[0], counts[-1])
    assert la_host.field(samples[256], 0) == 1, "trigger sample not high"
    assert counts[-1] - counts[0] == 1, \
        f"one press counted {counts[-1] - counts[0]} times"


@cocotb.test()
async def test_forced_capture(dut):
    """A mask of 0 triggers as soon as the pre-trigger samples are in."""
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    uart = SimUart(dut)
    dut.btn.value = 0
    dut.rst.value = 1
    await ClockCycles(dut.clk, 5)
    dut.rst.value = 0
    await uart.xfer(la_host.cmd_config(0, 0, 99), 3)
    await uart.xfer(la_host.CMD_ARM, 1)
    await ClockCycles(dut.clk, 1024 * 100 + 100)
    status = la_host.parse_status(await uart.xfer(la_host.CMD_STATUS, 1))
    assert status == "done", f"analyzer status is {status}"
    samples = la_host.parse_samples(
        await uart.xfer(la_host.CMD_READ, 2 * 1024))
    assert len(samples) == 1024
    assert all(s == 0 for s in samples), "probes changed with no input"
