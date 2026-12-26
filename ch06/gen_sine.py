#!/usr/bin/env python3
"""gen_sine.py - one cycle of a sine wave, 256 unsigned 8-bit samples."""
import math
with open('sine256.hex', 'w') as f:
    for i in range(256):
        v = round(127.5 + 127.5 * math.sin(2 * math.pi * i / 256))
        f.write(f'{v:02x}\n')
