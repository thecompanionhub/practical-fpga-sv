"""la_host.py - Project 16: the computer's side of the UART logic analyzer.

The protocol (what to send, how many bytes come back, what they mean) is
written once, as plain functions. LogicAnalyzer runs it over a serial
port for the board; test_debug.py runs the same functions in simulation.
"""
import struct
import time

STATES = {0: "idle", 1: "armed", 2: "triggered", 3: "done"}


def cmd_config(mask: int, value: int, div: int) -> bytes:
    """Trigger mask and value, and the sample divider: three commands."""
    return (b"M" + struct.pack("<H", mask) + b"V" + struct.pack("<H", value)
            + b"D" + struct.pack("<H", div))


CONFIG_REPLY = b"KKK"
CMD_ARM, ARM_REPLY = b"A", b"K"
CMD_STATUS = b"S"
CMD_READ = b"R"


def parse_status(reply: bytes) -> str:
    return STATES[reply[0] - ord("0")]


def parse_samples(raw: bytes) -> list:
    """Two bytes per sample, little-endian, oldest first."""
    return list(struct.unpack(f"<{len(raw) // 2}H", raw))


def field(sample: int, lsb: int, width: int = 1) -> int:
    return (sample >> lsb) & ((1 << width) - 1)


def write_vcd(path, samples, fields, period_ns, trigger_index):
    """fields: list of (name, lsb, width). Writes a VCD file that GTKWave
    or Surfer can open; sample number trigger_index is at time 0."""
    ids = [chr(33 + i) for i in range(len(fields))]
    with open(path, "w") as f:
        f.write("$timescale 1ns $end\n$scope module la $end\n")
        for (name, _, width), i in zip(fields, ids):
            f.write(f"$var wire {width} {i} {name} $end\n")
        f.write("$upscope $end\n$enddefinitions $end\n")
        last = [None] * len(fields)
        for n, s in enumerate(samples):
            changes = []
            for k, ((_, lsb, width), i) in enumerate(zip(fields, ids)):
                v = field(s, lsb, width)
                if v != last[k]:
                    last[k] = v
                    changes.append(f"{v}{i}" if width == 1
                                   else f"b{v:b} {i}")
            if changes:
                t = (n - trigger_index) * period_ns
                f.write(f"#{t}\n" + "\n".join(changes) + "\n")


class LogicAnalyzer:
    """The analyzer on a board, through a serial port (needs pyserial)."""

    def __init__(self, port: str, baud: int = 115200, aw: int = 10):
        import serial                     # only needed on real hardware
        self.ser = serial.Serial(port, baud, timeout=2)
        self.depth = 2 ** aw

    def _xfer(self, data: bytes, n_reply: int) -> bytes:
        self.ser.write(data)
        reply = self.ser.read(n_reply)
        if len(reply) != n_reply:
            raise IOError(f"expected {n_reply} bytes, got {len(reply)}")
        return reply

    def configure(self, mask: int, value: int, div: int):
        if self._xfer(cmd_config(mask, value, div), 3) != CONFIG_REPLY:
            raise IOError("analyzer did not acknowledge the settings")

    def arm(self):
        if self._xfer(CMD_ARM, 1) != ARM_REPLY:
            raise IOError("analyzer did not acknowledge arm")

    def status(self) -> str:
        return parse_status(self._xfer(CMD_STATUS, 1))

    def wait_done(self, timeout_s: float = 30.0):
        end = time.monotonic() + timeout_s
        while self.status() != "done":
            if time.monotonic() > end:
                raise TimeoutError("the trigger never fired")
            time.sleep(0.05)

    def read(self) -> list:
        return parse_samples(self._xfer(CMD_READ, 2 * self.depth))
