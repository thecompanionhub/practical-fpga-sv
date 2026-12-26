"""fir_model.py - Project 17: the bit-exact reference model of the FIR
filter, in plain Python integers, and a floating-point version to show
how close the fixed-point filter comes to the ideal one.
"""
import numpy as np

FRAC = 15
QMIN, QMAX = -2**15, 2**15 - 1


def load_coeffs(path="coeffs.txt"):
    with open(path) as f:
        return [int(line) for line in f if line.strip()]


def fir_fixed(x, h):
    """Exactly what the hardware computes: a full-precision sum of
    products, rounded half up to Q1.15 and clamped to 16 bits."""
    d = [0] * len(h)
    out = []
    for s in x:
        d = [s] + d[:-1]
        acc = sum(hk * dk for hk, dk in zip(h, d))
        v = (acc + (1 << (FRAC - 1))) >> FRAC   # >> rounds toward -inf,
        out.append(max(QMIN, min(QMAX, v)))     # like the hardware's >>>
    return out


def fir_float(x, h):
    """The ideal filter, with no rounding at all, scaled the same way."""
    xf = np.asarray(x, dtype=float) / 2**FRAC
    hf = np.asarray(h, dtype=float) / 2**FRAC
    return np.convolve(xf, hf)[:len(x)] * 2**FRAC


def tone(n, freq, amp):
    """n samples of a sine at freq (cycles per sample), in Q1.15."""
    t = np.arange(n)
    return [int(round(amp * QMAX * np.sin(2 * np.pi * freq * t)))
            for t in t]
