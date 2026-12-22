#!/usr/bin/env python3
"""Draws the app icon and splash into tool/native/. Needs cairocffi and
fontTools. Run only when the design changes; native_setup.py copies the files.

A rupee sign on banknote line-work, in the app's own blue."""
import math
from pathlib import Path

import cairocffi as cairo
from fontTools.pens.recordingPen import DecomposingRecordingPen
from fontTools.ttLib import TTFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "tool/native"
INK, PAPER, GOLD = (0x0B, 0x45, 0x60), (0xE9, 0xF5, 0xFA), (0xF5, 0xCD, 0x7E)

font = TTFont(ROOT / "assets/fonts/AnekLatin-Bold.ttf")
glyphs = font.getGlyphSet()


def color(ctx, rgb, alpha=1.0):
    ctx.set_source_rgba(*(c / 255 for c in rgb), alpha)


def rosette(ctx, size, scale, rgb, alpha):
    c, outer = size / 2, size * 0.42 * scale
    ctx.set_line_width(size * 0.0042)
    color(ctx, rgb, alpha)
    for ring in range(11):
        radius = outer * (0.62 + 0.38 * ring / 10)
        phase = ring * math.pi / 11
        for step in range(361):
            a = 2 * math.pi * step / 360
            r = radius * (1 + 0.075 * math.sin(12 * a + phase))
            (ctx.move_to if step == 0 else ctx.line_to)(c + r * math.cos(a), c + r * math.sin(a))
        ctx.close_path()
        ctx.stroke()


def rupee(ctx, size, height, rgb):
    name = font.getBestCmap()[0x20B9]
    pen = DecomposingRecordingPen(glyphs)
    glyphs[name].draw(pen)
    points = [p for _, args in pen.value for p in args if p]
    x0, x1 = min(p[0] for p in points), max(p[0] for p in points)
    y0, y1 = min(p[1] for p in points), max(p[1] for p in points)
    k = size * height / (y1 - y0)
    at = lambda p: (size / 2 + (p[0] - (x0 + x1) / 2) * k, size / 2 - (p[1] - (y0 + y1) / 2) * k)
    last = (0, 0)
    for op, args in pen.value:
        if op == "moveTo":
            ctx.move_to(*at(args[0])); last = args[0]
        elif op == "lineTo":
            ctx.line_to(*at(args[0])); last = args[0]
        elif op == "curveTo":
            ctx.curve_to(*at(args[0]), *at(args[1]), *at(args[2])); last = args[2]
        elif op == "qCurveTo":
            offs, end = list(args[:-1]), args[-1]
            for i, q in enumerate(offs):
                to = end if i == len(offs) - 1 else ((q[0] + offs[i + 1][0]) / 2, (q[1] + offs[i + 1][1]) / 2)
                c1 = (last[0] + 2 / 3 * (q[0] - last[0]), last[1] + 2 / 3 * (q[1] - last[1]))
                c2 = (to[0] + 2 / 3 * (q[0] - to[0]), to[1] + 2 / 3 * (q[1] - to[1]))
                ctx.curve_to(*at(c1), *at(c2), *at(to)); last = to
        else:
            ctx.close_path()
    color(ctx, rgb)
    ctx.fill()


def draw(path, size, *, background=True, scale=1.0, mono=False, opaque=False):
    surface = cairo.ImageSurface(cairo.FORMAT_RGB24 if opaque else cairo.FORMAT_ARGB32, size, size)
    ctx = cairo.Context(surface)
    if background:
        color(ctx, INK)
        ctx.paint()
    if not mono:
        rosette(ctx, size, scale, GOLD, 0.75)
    rupee(ctx, size, 0.44 * scale, (255, 255, 255) if mono else PAPER)
    path.parent.mkdir(parents=True, exist_ok=True)
    surface.write_to_png(str(path))


res = OUT / "android/res"
for name, dpi in {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}.items():
    draw(res / f"mipmap-{name}/ic_launcher.png", int(48 * dpi))
    # Adaptive icons are 108 wide and only the middle 66 is always visible.
    draw(res / f"mipmap-{name}/ic_launcher_foreground.png", int(108 * dpi), background=False, scale=0.66)
    draw(res / f"mipmap-{name}/ic_launcher_monochrome.png", int(108 * dpi), background=False, scale=0.8, mono=True)

ios = OUT / "ios/AppIcon.appiconset"
for points, scales in {20: (1, 2, 3), 29: (1, 2, 3), 40: (1, 2, 3), 60: (2, 3), 76: (1, 2), 83.5: (2,), 1024: (1,)}.items():
    for s in scales:
        draw(ios / f"Icon-App-{points}x{points}@{s}x.png", int(points * s), opaque=True)
for s, suffix in ((1, ""), (2, "@2x"), (3, "@3x")):
    draw(OUT / f"ios/LaunchImage.imageset/LaunchImage{suffix}.png", 168 * s, background=False)
draw(OUT / "store/icon-512.png", 512)
print("icons drawn")
