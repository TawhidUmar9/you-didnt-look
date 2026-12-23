#!/usr/bin/env python3
"""Write fonts/Arrows.ttf: four pencil arrows for the prompts.

Neither Caveat nor Courier Prime has arrows. A desktop lends its own, but a
browser has none to lend. Needs fonttools:  python3 tools/make_arrows.py
"""
import math
from pathlib import Path

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen

WIDTH, MIDDLE, PEN = 560, 215, 27      # advance, height of the shaft, half the line's width
STROKES = [                            # an arrow to the right, around (0, 0)
    [(-215, -8), (-70, 9), (80, 4), (212, 0)],
    [(92, 118), (150, 62), (214, 0)],
    [(214, 0), (146, -52), (84, -112)],
]


def outline(points):
    """The stroke as a closed shape, with round ends."""
    left, right = [], []
    for i, (x, y) in enumerate(points):
        ax, ay = points[max(i - 1, 0)]
        bx, by = points[min(i + 1, len(points) - 1)]
        n = math.hypot(bx - ax, by - ay)
        ox, oy = -(by - ay) / n * PEN, (bx - ax) / n * PEN
        left.append((x + ox, y + oy))
        right.append((x - ox, y - oy))

    def cap(centre, start):
        a = math.atan2(start[1] - centre[1], start[0] - centre[0])
        return [(centre[0] + PEN * math.cos(a - math.pi * k / 6),
                 centre[1] + PEN * math.sin(a - math.pi * k / 6)) for k in range(1, 6)]

    return left + cap(points[-1], left[-1]) + right[::-1] + cap(points[0], right[0])


def arrow(turn):
    pen = TTGlyphPen(None)
    c, s = round(math.cos(turn)), round(math.sin(turn))
    for stroke in STROKES:
        shape = [(round(x * c - y * s + WIDTH / 2), round(x * s + y * c + MIDDLE)) for x, y in outline(stroke)]
        pen.moveTo(shape[0])
        for p in shape[1:]:
            pen.lineTo(p)
        pen.closePath()
    return pen.glyph()


names = {0x2192: ("right", 0), 0x2191: ("up", math.pi / 2), 0x2190: ("left", math.pi), 0x2193: ("down", -math.pi / 2)}
glyphs = {".notdef": TTGlyphPen(None).glyph()}
glyphs.update({name: arrow(turn) for name, turn in names.values()})
font = FontBuilder(1000, isTTF=True)
font.setupGlyphOrder(list(glyphs))
font.setupCharacterMap({code: name for code, (name, _) in names.items()})
font.setupGlyf(glyphs)
font.setupHorizontalMetrics({name: (WIDTH, getattr(g, "xMin", 0)) for name, g in glyphs.items()})
font.setupHorizontalHeader(ascent=960, descent=-300)
font.setupNameTable({"familyName": "You Didn't Look Arrows", "styleName": "Regular"})
font.setupOS2(sTypoAscender=960, sTypoDescender=-300, usWinAscent=960, usWinDescent=300)
font.setupPost()
font.save(Path(__file__).parent.parent / "fonts" / "Arrows.ttf")
