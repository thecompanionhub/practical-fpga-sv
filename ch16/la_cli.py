#!/usr/bin/env python3
"""la_cli.py - Project 16: capture with the UART logic analyzer and save
a VCD file. Press the button on the board after "armed".

  python3 la_cli.py /dev/ttyUSB1 --clk 100e6 --div 2999 --out press.vcd
"""
import argparse

from la_host import LogicAnalyzer, field, write_vcd

FIELDS = [("btn_raw", 0, 1), ("btn_s", 1, 1), ("press", 2, 1),
          ("count", 8, 8)]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("port")
    ap.add_argument("--baud", type=int, default=115200)
    ap.add_argument("--clk", type=float, default=100e6, help="clock, Hz")
    ap.add_argument("--div", type=int, default=2999,
                    help="sample every DIV+1 clocks")
    ap.add_argument("--out", default="capture.vcd")
    a = ap.parse_args()

    la = LogicAnalyzer(a.port, a.baud)
    la.configure(mask=0x0001, value=0x0001, div=a.div)  # btn_raw rises
    la.arm()
    print("armed: press the button")
    la.wait_done()
    samples = la.read()
    period_ns = (a.div + 1) * 1e9 / a.clk
    write_vcd(a.out, samples, FIELDS, period_ns, len(samples) // 4)
    first, last = field(samples[0], 8, 8), field(samples[-1], 8, 8)
    print(f"saved {a.out}: count went from {first} to {last}")


if __name__ == "__main__":
    main()
