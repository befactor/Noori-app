#!/usr/bin/env python3
"""Makes the app icons for iPhone and Android from the mascot picture. Needs Pillow."""
import json, pathlib
from PIL import Image, ImageDraw

app = pathlib.Path(__file__).resolve().parent.parent
m = Image.open(app.parent / 'public/img/mascot.webp').convert('RGBA')
m = m.crop(m.getbbox())
N = 1024


def sky():
    im = Image.new('RGB', (N, N))
    d = ImageDraw.Draw(im)
    top, end = (31, 160, 178), (190, 240, 238)
    for y in range(N):
        d.line([(0, y), (N, y)], fill=tuple(round(a + (b - a) * y / N) for a, b in zip(top, end)))
    return im


def mascot(im, part):
    k = N * part / max(m.size)
    p = m.resize((round(m.width * k), round(m.height * k)), Image.LANCZOS)
    im.paste(p, ((N - p.width) // 2, (N - p.height) // 2), p)
    return im


full = mascot(sky(), .84)
ios = app / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'
for i in json.loads((ios / 'Contents.json').read_text())['images']:
    s = round(float(i['size'].split('x')[0]) * int(i['scale'][0]))
    full.resize((s, s), Image.LANCZOS).save(ios / i['filename'])
res = app / 'android/app/src/main/res'
front = mascot(Image.new('RGBA', (N, N), (0, 0, 0, 0)), .58)
for d, s in dict(mdpi=48, hdpi=72, xhdpi=96, xxhdpi=144, xxxhdpi=192).items():
    f = res / f'mipmap-{d}'
    full.resize((s, s), Image.LANCZOS).save(f / 'ic_launcher.png')
    a = round(s * 108 / 48)
    front.resize((a, a), Image.LANCZOS).save(f / 'ic_launcher_front.png')
    sky().resize((a, a), Image.LANCZOS).save(f / 'ic_launcher_back.png')
x = res / 'mipmap-anydpi-v26'
x.mkdir(exist_ok=True)
(x / 'ic_launcher.xml').write_text('<?xml version="1.0" encoding="utf-8"?>\n<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
                                   '    <background android:drawable="@mipmap/ic_launcher_back"/>\n    <foreground android:drawable="@mipmap/ic_launcher_front"/>\n</adaptive-icon>\n')
full.resize((256, 256)).save('/tmp/icon.png')
