#!/usr/bin/env python3
"""gen_coeffs.py - Project 17: design the FIR filter and write its
coefficients in Q1.15 as a SystemVerilog package and a text file.

  python3 gen_coeffs.py            16-tap low-pass, cut-off 0.1 x fs
"""
import numpy as np
from scipy.signal import firwin

NTAPS, CUTOFF = 16, 0.2           # cut-off relative to Nyquist (fs / 2)
FRAC = 15                         # Q1.15: 15 fraction bits


def quantize(h):
    """Round to Q1.15 and keep the values in range."""
    q = np.round(np.asarray(h) * 2**FRAC).astype(int)
    return np.clip(q, -2**15, 2**15 - 1)


def main():
    h = firwin(NTAPS, CUTOFF)                 # Hamming window by default
    q = quantize(h)
    with open("coeffs.txt", "w") as f:
        f.write("\n".join(str(v) for v in q) + "\n")
    # a concatenation lists the highest bits first, so tap 15 comes first
    # and tap 0 ends up in bits [15:0], where fir_*.sv look for it
    words = [f"16'h{v & 0xFFFF:04X}" for v in reversed(q)]
    with open("fir_coeffs_pkg.sv", "w") as f:
        f.write("// fir_coeffs_pkg.sv - from gen_coeffs.py; do not edit.\n")
        f.write(f"// {NTAPS}-tap low-pass, cut-off {CUTOFF / 2} x fs, "
                "Q1.15, tap 0 in bits [15:0]\n")
        f.write("package fir_coeffs_pkg;\n")
        f.write(f"  localparam int unsigned NTAPS = {NTAPS};\n")
        f.write(f"  localparam logic [{16 * NTAPS - 1}:0] H = {{\n")
        for i in range(0, len(words), 6):
            end = "};" if i + 6 >= len(words) else ","
            f.write("    " + ", ".join(words[i:i + 6]) + end + "\n")
        f.write("endpackage\n")
    print("coefficients:", [int(v) for v in q], "sum", int(q.sum()))


if __name__ == "__main__":
    main()
