#!/usr/bin/env python3
"""Makes the pages of make_sheets.mjs small: few greys, lossless webp. python3 tool/pack_sheets.py <folder of the png files>"""
import json, pathlib, shutil, sys
from PIL import Image

src, out = pathlib.Path(sys.argv[1]), pathlib.Path(__file__).resolve().parent.parent / 'assets' / 'sheets'
shutil.rmtree(out, ignore_errors=True)
out.mkdir(parents=True)
total = 0
for f in sorted(src.glob('*.png')):
    im = Image.open(f).convert('L')
    n = 5 if f.stem[:2] in ('pc', 'pf', 'pg') else 6
    im = im.point(lambda v: round(v / 255 * n) * 255 // n)
    to = out / (f.stem + '.webp')
    im.convert('RGB').save(to, lossless=True, quality=100, method=6)
    total += to.stat().st_size
js = json.loads((src / 'sheets.json').read_text())
q = lambda x: "'" + x.replace("'", "\\'") + "'"
rows = ''.join(f"  '{k}': [\n" + ''.join('    (' + ', '.join(map(q, x)) + '),\n' for x in v) + '  ],\n' for k, v in js.items() if isinstance(v[0], list))
letters = ''.join(f"  '{k}': {q(''.join(v))},\n" for k, v in js.items() if isinstance(v[0], str))
(out.parent.parent / 'lib/core/sheets.dart').write_text(
    '// Written by tool/pack_sheets.py from the web app: do not edit.\n\n/// Pages to print: Arabic, English, what to do in both.\n'
    f'const sheetPages = <String, List<(String, String, String, String)>>{{\n{rows}}};\n\n/// Letters and numbers to trace.\nconst sheetLetters = <String, String>{{\n{letters}}};\n')
print(f'{total / 1e6:.2f} MB')
