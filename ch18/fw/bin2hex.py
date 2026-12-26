#!/usr/bin/env python3
"""bin2hex.py - turn a raw binary into the $readmemh format of soc_ram:
one 32-bit little-endian word per line, padded to the RAM size."""
import sys

def main(src, dst, words=4096):
    data = open(src, "rb").read()
    if len(data) > 4 * words:
        sys.exit(f"{src}: {len(data)} bytes do not fit in {4 * words}")
    data += bytes(-len(data) % 4)
    with open(dst, "w") as f:
        for i in range(0, len(data), 4):
            f.write(f"{int.from_bytes(data[i:i + 4], 'little'):08x}\n")
        f.write("00000000\n" * (words - len(data) // 4))
    print(f"{dst}: {len(data)} bytes of {4 * words}")

if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], *map(int, sys.argv[3:]))
