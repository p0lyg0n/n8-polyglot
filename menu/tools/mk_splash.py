#!/usr/bin/env python3
"""Add the boot splash title (16x16 kanji) to font.chr.

The menu font (mk_font.py) draws ASCII $20-$7E into tiles $20-$7E; tiles
$01-$1F are empty. This script renders TITLE with a macOS system font at
16x16 dots and stores each character as 4 tiles from tile $01 on:
character n -> tiles 1+4n (top left), 2+4n (top right), 3+4n (bottom
left), 4+4n (bottom right). Plane 0 only (palette colour 1, like the font).
Usage: mk_splash.py font.chr
"""
import os
import sys
from PIL import Image

TITLE = os.environ.get("SPLASH_TITLE", "")  # personal builds only
# Misaki gothic 8x8 (https://littlelimit.net/misaki.htm)
MISAKI = os.path.join(os.path.dirname(os.path.abspath(__file__)),
                      "../../../fonts/misaki/misaki_gothic.png")


def glyph(ch, img):
    b = ch.encode("euc_jp")
    ku, ten = b[0] - 0xA1, b[1] - 0xA1
    return [[1 if img.getpixel((ten * 8 + x, ku * 8 + y)) == 0 else 0
             for x in range(8)] for y in range(8)]


def tile(bits, ox, oy):
    t = bytearray(16)
    for y in range(8):
        v = 0
        for x in range(8):
            v = (v << 1) | bits[oy + y][ox + x]
        t[y] = v
    return t


def main():
    if not TITLE:              # public build: no splash title
        return
    path = sys.argv[1]
    chr_ = bytearray(open(path, "rb").read())
    font = Image.open(MISAKI).convert("1")
    for n, ch in enumerate(TITLE):
        g = glyph(ch, font)
        no = 1 + n
        chr_[no * 16:no * 16 + 16] = tile(g, 0, 0)
        if "-v" in sys.argv:
            print(ch)
            for row in g:
                print("".join("#" if b else "." for b in row))
    open(path, "wb").write(chr_)


if __name__ == "__main__":
    main()
