#!/usr/bin/env python3
"""gen_sine.py - Project 17: a 256-entry sine table in Q1.15 for the tone
generator, as a hex file for $readmemh."""
import math

with open("sine256.hex", "w") as f:
    for i in range(256):
        v = round(32767 * math.sin(2 * math.pi * i / 256))
        f.write(f"{v & 0xFFFF:04X}\n")
