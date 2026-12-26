"""spi_model.py - Project 14: Python models for testing spi_master.

SpiPeripheral plays the chip on the other end of the bus: it shifts a
byte out on MISO and captures what arrives on MOSI, in any of the four
SPI modes. SpiMonitor watches the bus without driving it, decodes both
directions and checks the clock timing.
"""
from dataclasses import dataclass

import cocotb
from cocotb.triggers import FallingEdge, ReadOnly, RisingEdge


@dataclass
class SpiMode:
    cpol: int    # SCLK level when idle
    cpha: int    # 0: sample on the leading edge, 1: on the trailing edge

    def edges(self, sclk):
        """The leading and trailing edge triggers for this mode."""
        if self.cpol == 0:
            return RisingEdge(sclk), FallingEdge(sclk)
        return FallingEdge(sclk), RisingEdge(sclk)


class SpiPeripheral:
    """Answers one transfer at a time, like a chip whose select is low.
    Like a real chip, it needs MOSI to be stable when it samples: MOSI
    must not change at the same moment as the sampling edge."""

    def __init__(self, dut, mode: SpiMode):
        self.dut = dut
        self.mode = mode
        self.errors = []
        self.mosi_changed_at = -1.0
        dut.miso.value = 0
        cocotb.start_soon(self._watch_mosi())

    async def _watch_mosi(self):
        while True:
            await self.dut.mosi.value_change
            self.mosi_changed_at = cocotb.utils.get_sim_time("ns")

    async def _sample_mosi(self) -> int:
        """Read MOSI at a sampling edge, then wait until every update
        of this moment is done and check that MOSI did not move."""
        value = int(self.dut.mosi.value)
        await ReadOnly()
        now = cocotb.utils.get_sim_time("ns")
        if self.mosi_changed_at == now:
            self.errors.append(f"MOSI changed on the sampling edge "
                               f"at {now} ns")
        return value

    async def transfer(self, out_byte: int) -> int:
        """Send out_byte on MISO, MSB first; return the byte on MOSI."""
        dut, cpha = self.dut, self.mode.cpha
        bits_out = [(out_byte >> (7 - i)) & 1 for i in range(8)]
        received = 0
        if cpha == 0:                      # first bit before any edge
            dut.miso.value = bits_out[0]
        for i in range(8):
            leading, trailing = self.mode.edges(dut.sclk)
            await leading
            if cpha == 0:
                received = (received << 1) | await self._sample_mosi()
            else:
                dut.miso.value = bits_out[i]
            await trailing
            if cpha == 0:
                if i < 7:
                    dut.miso.value = bits_out[i + 1]
            else:
                received = (received << 1) | await self._sample_mosi()
        return received


class SpiMonitor:
    """Watches SCLK: checks the idle level and the half period."""

    def __init__(self, dut, mode: SpiMode, half: int, clk_ns: float):
        self.dut = dut
        self.mode = mode
        self.half_ns = half * clk_ns
        self.errors = []
        self.edges_seen = 0

    def start(self):
        cocotb.start_soon(self._timing())

    async def _timing(self):
        dut = self.dut
        last = None
        n = 0                              # edges so far in this byte
        while True:
            await dut.sclk.value_change
            now = cocotb.utils.get_sim_time("ns")
            self.edges_seen += 1
            # within a byte, edges are exactly HALF clocks apart
            if n > 0 and abs((now - last) - self.half_ns) > 0.01:
                self.errors.append(
                    f"SCLK edge after {now - last} ns, expected "
                    f"{self.half_ns} ns")
            n = (n + 1) % 16
            last = now

    async def check_idle(self, clocks: int):
        """While busy is low, SCLK must sit at its idle level."""
        dut = self.dut
        for _ in range(clocks):
            await RisingEdge(dut.clk)
            if not int(dut.busy.value) and \
                    int(dut.sclk.value) != self.mode.cpol:
                self.errors.append("SCLK is not at its idle level")

