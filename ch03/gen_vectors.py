#!/usr/bin/env python3
"""gen_vectors.py - golden vectors for the Project 3 ALU, from an
independent Python model. Writes vectors.txt (testbench) and
vectors_rom.hex (on-board self-test)."""
import random

OPS = ['ADD', 'SUB', 'AND', 'OR', 'XOR', 'SHL', 'SHR', 'SLT']

def s8(x):                      # unsigned byte -> signed int
    return x - 256 if x & 0x80 else x

def model(op, a, b):
    carry = ovf = 0
    if op == 'ADD':
        r = a + b
        carry = r >> 8
        ovf = not -128 <= s8(a) + s8(b) <= 127
    elif op == 'SUB':
        r = a - b
        carry = 1 if r < 0 else 0
        ovf = not -128 <= s8(a) - s8(b) <= 127
    elif op == 'AND': r = a & b
    elif op == 'OR':  r = a | b
    elif op == 'XOR': r = a ^ b
    elif op == 'SHL': r = a << (b & 7)
    elif op == 'SHR': r = a >> (b & 7)
    else:             r = 1 if s8(a) < s8(b) else 0
    y = r & 0xFF
    flags = (int(y == 0) << 3) | (carry << 2) | ((y >> 7) << 1) | int(ovf)
    return y, flags

random.seed(2026)
edges = [0x00, 0x01, 0x7F, 0x80, 0xFE, 0xFF]
cases = [(op, a, b) for op in range(8) for a in edges for b in edges]
cases += [(random.randrange(8), random.randrange(256), random.randrange(256))
          for _ in range(512 - len(cases))]

with open('vectors.txt', 'w') as txt, open('vectors_rom.hex', 'w') as rom:
    for op, a, b in cases:
        y, f = model(OPS[op], a, b)
        txt.write(f'{op:x} {a:02x} {b:02x} {y:02x} {f:x}\n')  # a b y ZCNV
        word = (op << 28) | (a << 20) | (b << 12) | (y << 4) | f
        rom.write(f'{word:08x}\n')
print(f'wrote {len(cases)} vectors')
