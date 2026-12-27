#!/usr/bin/env python3
"""Draws ui-eraser.webp and ui-sheet.webp for the drawing screen (only the phone app has them)."""
import pathlib
from PIL import Image, ImageDraw, ImageFilter

S = 1024
here = pathlib.Path(__file__).parent


def shade(mask, top, bottom, glow=True):
    """A rounded shape with light from above, a soft edge and a highlight."""
    g = Image.new('RGB', (1, S))
    for y in range(S):
        k = y / S
        g.putpixel((0, y), tuple(round(a + (b - a) * k) for a, b in zip(top, bottom)))
    out = g.resize((S, S)).convert('RGBA')
    inner = mask.filter(ImageFilter.GaussianBlur(26))
    dark = Image.new('RGBA', (S, S), tuple(round(c * .55) for c in bottom) + (255,))
    out = Image.composite(out, dark, inner.point(lambda v: min(255, max(0, int((v - 120) * 2.2)))))
    out.putalpha(mask)
    return out


def rounded(box, r):
    m = Image.new('L', (S, S), 0)
    ImageDraw.Draw(m).rounded_rectangle(box, r, fill=255)
    return m


def light(im, box, r, a=120):
    l = Image.new('RGBA', (S, S), (255, 255, 255, 0))
    ImageDraw.Draw(l).rounded_rectangle(box, r, fill=(255, 255, 255, a))
    im.alpha_composite(l.filter(ImageFilter.GaussianBlur(10)))


e = Image.new('RGBA', (S, S))
e.alpha_composite(shade(rounded((140, 330, 884, 694), 96), (255, 158, 196), (238, 92, 150)))
sleeve = rounded((410, 318, 890, 706), 70)
e.alpha_composite(shade(sleeve, (120, 226, 214), (18, 150, 140)))
light(e, (190, 372, 372, 408), 18)
light(e, (450, 366, 840, 404), 18)
e.rotate(38, Image.BICUBIC).resize((256, 256), Image.LANCZOS).save(here / 'ui-eraser.webp', quality=92, method=6)

p = Image.new('RGBA', (S, S))
p.alpha_composite(shade(rounded((300, 170, 860, 890), 70), (206, 226, 243), (160, 190, 220)))
p.alpha_composite(shade(rounded((190, 120, 750, 850), 70), (255, 255, 255), (232, 242, 250)))
d = ImageDraw.Draw(p)
d.polygon([(560, 120), (750, 310), (750, 190), (680, 120)], fill=(0, 0, 0, 0))
d.polygon([(560, 120), (560, 260), (610, 310), (750, 310)], fill=(178, 208, 232, 255))
p.alpha_composite(shade(Image.composite(Image.new('L', (S, S), 255), Image.new('L', (S, S), 0), rounded((540, 600, 900, 960), 180)), (96, 214, 120), (32, 150, 60)))
d = ImageDraw.Draw(p)
d.rounded_rectangle((640, 755, 800, 805), 25, fill='white')
d.rounded_rectangle((695, 700, 745, 860), 25, fill='white')
p.resize((256, 256), Image.LANCZOS).save(here / 'ui-sheet.webp', quality=92, method=6)
