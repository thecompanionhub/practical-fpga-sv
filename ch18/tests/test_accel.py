"""test_accel.py - Project 18: the matrix-multiply accelerator on its own,
driven through its bus port and checked against NumPy.
"""
import cocotb
import numpy as np
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge

N = 8


class Bus:
    """The core's side of the bus: one request at a time, held until
    ready, as rv32i_core does it."""

    def __init__(self, dut):
        self.dut = dut

    async def _access(self, addr, data=0, strb=0):
        d = self.dut
        await FallingEdge(d.clk)
        d.valid.value, d.addr.value = 1, addr
        d.wdata.value, d.wstrb.value = data, strb
        while True:
            await RisingEdge(d.clk)
            if d.ready.value:
                break
        rdata = d.rdata.value.to_signed()
        await FallingEdge(d.clk)
        d.valid.value = 0
        return rdata

    async def write(self, addr, data):
        await self._access(addr, data & 0xFFFFFFFF, 0xF)

    async def read(self, addr):
        return await self._access(addr)


def pack4(values):
    return sum((int(v) & 0xFF) << (8 * n) for n, v in enumerate(values))


async def start(dut):
    cocotb.start_soon(Clock(dut.clk, 10, unit="ns").start())
    dut.valid.value = 0
    dut.rst.value = 1
    await ClockCycles(dut.clk, 3)
    dut.rst.value = 0
    return Bus(dut)


async def multiply(bus, a, b):
    """Load A and B, start, wait, read C. Returns C and the number of
    clocks between start and the end of BUSY."""
    for r in range(N):
        for h in range(2):
            await bus.write(0x000 + 4 * (2 * r + h), pack4(a[r, 4*h:4*h+4]))
            await bus.write(0x040 + 4 * (2 * r + h), pack4(b[r, 4*h:4*h+4]))
    await bus.write(0x180, 1)
    clocks = 0
    while (await bus.read(0x180)) & 1:
        clocks += 1
    c = np.zeros((N, N), dtype=np.int64)
    for i in range(N):
        for j in range(N):
            c[i, j] = await bus.read(0x080 + 4 * (N * i + j))
    return c, clocks


def check(name, a, b, c):
    want = a.astype(np.int64) @ b.astype(np.int64)
    bad = [tuple(x) for x in np.argwhere(c != want)]
    assert not bad, (f"{name}: {len(bad)} wrong, first C{bad[0]} = "
                     f"{c[bad[0]]}, want {want[bad[0]]}")


@cocotb.test()
async def test_identity(dut):
    """A x I = A: the simplest check that rows and columns are right."""
    bus = await start(dut)
    a = np.arange(-32, 32, dtype=np.int8).reshape(N, N)
    c, _ = await multiply(bus, a, np.eye(N, dtype=np.int8))
    check("identity", a, np.eye(N, dtype=np.int8), c)


@cocotb.test()
async def test_random(dut):
    """Twenty random pairs, one after another, with no reset between."""
    bus = await start(dut)
    rng = np.random.default_rng(18)
    for n in range(20):
        a = rng.integers(-128, 128, (N, N), dtype=np.int8)
        b = rng.integers(-128, 128, (N, N), dtype=np.int8)
        c, clocks = await multiply(bus, a, b)
        check(f"random {n}", a, b, c)
    dut._log.info("BUSY lasted about %d bus reads", clocks)


@cocotb.test()
async def test_extremes(dut):
    """-128 x -128 everywhere: the largest sum, 8 x 16384 = 131072,
    and the mixed signs around it."""
    bus = await start(dut)
    for va, vb in ((-128, -128), (-128, 127), (127, 127)):
        a = np.full((N, N), va, dtype=np.int8)
        b = np.full((N, N), vb, dtype=np.int8)
        c, _ = await multiply(bus, a, b)
        check(f"{va} x {vb}", a, b, c)


@cocotb.test()
async def test_start_while_busy(dut):
    """A second start while BUSY must be ignored, and the multiply must
    take 64 clocks for the products plus 3 for the pipeline."""
    bus = await start(dut)
    rng = np.random.default_rng(1)
    a = rng.integers(-128, 128, (N, N), dtype=np.int8)
    b = rng.integers(-128, 128, (N, N), dtype=np.int8)
    await multiply(bus, a, b)                # loads A and B
    busy_clocks = 0

    async def count():
        nonlocal busy_clocks
        while True:
            await RisingEdge(dut.clk)
            busy_clocks += int(dut.busy.value)
    counter = cocotb.start_soon(count())
    await bus.write(0x180, 1)
    await bus.write(0x180, 1)                # ignored: still busy
    while (await bus.read(0x180)) & 1:
        pass
    counter.cancel()
    c = np.zeros((N, N), dtype=np.int64)
    for i in range(N):
        for j in range(N):
            c[i, j] = await bus.read(0x080 + 4 * (N * i + j))
    check("after a second start", a, b, c)
    assert busy_clocks == 67, f"BUSY for {busy_clocks} clocks, want 67"
