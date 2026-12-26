"""test_board.py - Project 16: hardware-in-the-loop tests. They talk to
the logic analyzer on a real board, so they are skipped unless LA_PORT
names its serial port:

  LA_PORT=/dev/ttyUSB1 pytest -v test_board.py
"""
import os

import pytest

from la_host import LogicAnalyzer, field

PORT = os.environ.get("LA_PORT")
pytestmark = pytest.mark.skipif(not PORT, reason="set LA_PORT to run")


@pytest.fixture(scope="module")
def la():
    return LogicAnalyzer(PORT)


def test_status_after_reset(la):
    assert la.status() in ("idle", "done")


def test_forced_capture(la):
    """A mask of 0 triggers at once: the capture must complete and the
    count must not change while nobody touches the button."""
    la.configure(mask=0, value=0, div=99)
    la.arm()
    la.wait_done(timeout_s=5)
    samples = la.read()
    assert len(samples) == 1024
    counts = {field(s, 8, 8) for s in samples}
    assert len(counts) == 1, f"count changed by itself: {sorted(counts)}"
