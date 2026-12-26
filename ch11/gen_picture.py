#!/usr/bin/env python3
"""gen_picture.py - make the start-up picture for the frame buffer.

Writes picture.hex: 160 x 120 pixels, one hex digit (a palette index)
per line, row by row from the top left. Also writes picture.png so you
can see it. Needs Pillow:  pip install pillow
"""
from PIL import Image, ImageDraw, ImageFont

W, H = 160, 120
# The same 16 colors as palette() in renderer.sv, as (R, G, B).
PALETTE = [
    (0, 0, 0), (255, 255, 255), (255, 0, 0), (0, 255, 0),
    (0, 0, 255), (255, 255, 0), (0, 255, 255), (255, 0, 255),
    (128, 128, 128), (27, 79, 114), (17, 122, 101), (185, 119, 14),
    (40, 40, 40), (212, 230, 241), (255, 128, 0), (96, 0, 128),
]

img = Image.new("P", (W, H), 12)                  # dark grey background
img.putpalette([c for rgb in PALETTE for c in rgb])
d = ImageDraw.Draw(img)
for i in range(8):                                # a band of colors
    d.rectangle([i * 20, 0, i * 20 + 19, 11], fill=i)
d.rectangle([0, 100, W - 1, H - 1], fill=9)       # a blue strip
font = ImageFont.load_default()
d.text((48, 40), "HELLO FPGA", fill=1, font=font)
d.text((40, 60), "frame buffer", fill=13, font=font)
d.ellipse([10, 30, 34, 54], outline=5)
d.rectangle([126, 30, 150, 54], outline=6)
d.text((6, 104), "160 x 120, 16 colours", fill=1, font=font)

with open("picture.hex", "w") as f:
    for p in img.tobytes():         # one byte per pixel in mode "P"
        f.write(f"{p:x}\n")
img.convert("RGB").resize((W * 4, H * 4), Image.NEAREST).save("picture.png")
print(f"wrote picture.hex ({W * H} pixels) and picture.png")
