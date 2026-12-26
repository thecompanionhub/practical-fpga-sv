#!/usr/bin/env python3
"""console.py - talk to the Project 9 console from a script.

  python3 console.py --port /dev/ttyUSB1 leds 3F     set the LEDs
  python3 console.py --port COM5 switches            read the switches
  python3 console.py --port /dev/ttyUSB1 test        run a quick check
"""
import argparse
import sys

import serial  # pip install pyserial


def command(port, text):
    """Send one line and return the board's reply, without the echo."""
    port.reset_input_buffer()
    port.write(text.encode("ascii") + b"\r")
    echo = port.read_until(b"\r\n")          # the console echoes the line
    if echo != text.encode("ascii") + b"\r\n":
        raise IOError(f"bad echo: {echo!r}")
    reply = port.read_until(b"\r\n")
    if not reply.endswith(b"\r\n"):
        raise IOError(f"no reply to {text!r} (timeout)")
    return reply[:-2].decode("ascii")


def set_leds(port, value):
    reply = command(port, f"L {value:04X}")
    if reply != "OK":
        raise IOError(f"L command refused: {reply!r}")


def read_switches(port):
    reply = command(port, "S")
    if not reply.startswith("SW="):
        raise IOError(f"unexpected reply: {reply!r}")
    return int(reply[3:], 16)


def self_test(port):
    """Walk a 1 across the LEDs and read the switches back."""
    for bit in range(16):
        set_leds(port, 1 << bit)
    set_leds(port, 0)
    print(f"switches = {read_switches(port):016b}")
    print("TEST PASSED")


def main():
    ap = argparse.ArgumentParser(
        description=__doc__,
        formatter_class=argparse.RawTextHelpFormatter)
    ap.add_argument("--port", required=True,
                    help="serial port, e.g. /dev/ttyUSB1 or COM5")
    ap.add_argument("--baud", type=int, default=115200)
    ap.add_argument("action", choices=["leds", "switches", "test"])
    ap.add_argument("value", nargs="?", help="hex value for leds")
    args = ap.parse_args()

    with serial.serial_for_url(args.port, args.baud, timeout=1.0) as port:
        if args.action == "leds":
            set_leds(port, int(args.value, 16))
        elif args.action == "switches":
            print(f"{read_switches(port):04X}")
        else:
            self_test(port)


if __name__ == "__main__":
    try:
        main()
    except IOError as e:
        sys.exit(f"error: {e}")
