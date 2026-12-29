#!/usr/bin/env python3
"""Makes the pages of make_sheets.mjs small, and writes lib/core/sheets.dart. Line drawings: few greys, lossless webp.
Pages with coloured pictures: webp with a sharp black. python3 tool/pack_sheets.py <folder of the png files>"""
import json, pathlib, re, shutil, sys
from PIL import Image

src, app = pathlib.Path(sys.argv[1]), pathlib.Path(__file__).resolve().parent.parent
out = app / 'assets' / 'sheets'
colour = ('mt', 'tl', 'ar', 'en', 'num')
js = json.loads((src / 'sheets.json').read_text())
shutil.rmtree(out, ignore_errors=True)
out.mkdir(parents=True)
total = 0
for k, v in js.items():
    for i in range(len(v)):
        im, to = Image.open(src / f'{k}{i}.png').convert('RGB'), out / f'{k}{i}.webp'
        if k in colour:
            im.save(to, quality=82, method=6)
        else:
            n = 6 if k == 'pl' else 5
            im = im.convert('L').point(lambda x: round(x / 255 * n) * 255 // n)
            im.convert('RGB').save(to, lossless=True, quality=100, method=6)
        total += to.stat().st_size
q = lambda x: "'" + x.replace("'", "\\'") + "'"
rows = ''.join(f"  '{k}': [\n" + ''.join('    (' + ', '.join(map(q, x)) + '),\n' for x in v) + '  ],\n' for k, v in js.items() if isinstance(v[0], list))
letters = ', '.join(f"'{k}': {q(''.join(v))}" for k, v in js.items() if isinstance(v[0], str))
dart = app / 'lib/core/sheets.dart'
# the names that Sara says are written by hand below the lists
names = re.search(r'\n/// How Sara says.*', dart.read_text(), re.S)
dart.write_text(
    '// The lists are written by tool/pack_sheets.py from the web app: do not edit them.\n\n/// Pages to print: Arabic, English, what to do in both.\n'
    f'const sheetPages = <String, List<(String, String, String, String)>>{{\n{rows}}};\n\n/// Letters and numbers to trace.\n'
    f'const sheetLetters = <String, String>{{{letters}}};\n' + names[0])
print({k: len(v) for k, v in js.items()}, f'{total / 1e6:.2f} MB')
