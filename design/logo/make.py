#!/usr/bin/env python3
"""Draws the bfazai mark: a drop of blood with the pointer cut out of it.

The numbers here are the source; `python3 design/logo/make.py` writes final/. Needs rsvg-convert and Pillow.
"""
import os, subprocess
from PIL import Image

RED = "#e5142b"
HERE = os.path.dirname(os.path.abspath(__file__))
# A circle of radius 39 around (50, 60), drawn up to a point.
DROP = "M50 1 C47 8 11 38 11 60 A39 39 0 0 0 89 60 C89 38 53 8 50 1 Z"
CURSOR = "M35 33 L35 80 L46.3 69.8 L54 86 L62.6 82 L55 66.2 L70 64.6 Z"


def mark(fill):
    return ('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">'
            '<mask id="m"><rect width="100" height="100" fill="#fff"/>'
            f'<path d="{CURSOR}" stroke="#000" stroke-width="4" stroke-linejoin="round"/></mask>'
            f'<path d="{DROP}" fill="{fill}" mask="url(#m)"/></svg>\n')


def png(svg, path, n):
    subprocess.run(["rsvg-convert", "-w", str(n), "-h", str(n), "-o", path], input=svg.encode(), check=True)


if __name__ == "__main__":
    out = HERE + "/final"
    open(out + "/bfazai.svg", "w").write(mark(RED))
    open(out + "/bfazai-symbolic.svg", "w").write(mark("currentColor"))
    sizes = (16, 22, 24, 32, 48, 64, 128, 256, 512)
    for n in sizes:
        png(mark(RED), f"{out}/{n}.png", n)
    board = Image.new("RGB", (900, 560), "#ffffff")
    board.paste(Image.new("RGB", (900, 280), "#0b0b0c"), (0, 280))
    for top in (0, 280):
        x = 20
        for n in reversed(sizes[:-1]):
            im = Image.open(f"{out}/{n}.png").convert("RGBA")
            board.paste(im, (x, top + 140 - n // 2), im)
            x += n + 24
    board.save(out + "/_board.png")
