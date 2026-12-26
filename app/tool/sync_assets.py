#!/usr/bin/env python3
"""Copies the pictures and sounds the app uses from ../public (one source for the web app and this app)
into assets/web, which git ignores. Run it before every build: python3 tool/sync_assets.py"""
import pathlib, re, shutil, sys

app = pathlib.Path(__file__).resolve().parent.parent
src, out = app.parent / 'public', app / 'assets' / 'web'
pics = """mascot n/bg-home n/map-tile n/ic-quran n/ic-hadith n/ic-adhkar n/ic-games n/ic-stories n/ic-draw n/ic-habits n/ic-parents
 n/badge-star n/badge-trophy r/ic-ramadan r/lr-car r/lr-road r/lr-gate r/sk-butterfly r/sk-heart
 r/bg-noor r/bg-space r/bg-football r/bg-garden r/bg-beads r/tch-wave r/tch-listen r/tch-point r/tch-cheer
 r/ui-back r/ui-bulb r/ui-check r/ui-ear r/ui-flag r/ui-flame r/ui-headphones r/ui-lock r/ui-unlock r/ui-pause r/ui-play r/ui-plus
 r/ui-repeat r/ui-spark r/ui-star""".split()
pics += [f'r/ch-{g}{i}{h}' for g in 'bg' for i in range(1, 5) for h in ('', '-h')]
files = [f'img/{p}.webp' for p in pics]
files += [str(p.relative_to(src)) for p in sorted((src / 'img/r').glob('tf-[0-9]*.webp'))]
files += ['dua.mp3', 'teacher.mp3'] + [f'sara/{i}.mp3' for i in range(133, 155)]

# every picture named in the code must be in the list above
used = set()
for d in (app / 'lib').rglob('*.dart'):
    used |= {m for m in re.findall(r"'((?:n|r)/[a-z][\w-]*)'", d.read_text())}
missing = sorted(u for u in used if u not in pics and not u.endswith('-'))
if missing:
    sys.exit('add to sync_assets.py: ' + ' '.join(missing))

if out.exists():
    shutil.rmtree(out)
total = 0
for f in files:
    (out / f).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src / f, out / f)
    total += (src / f).stat().st_size
print(f'{len(files)} files, {total / 1e6:.1f} MB')
