#!/usr/bin/env python3
"""Copies the pictures and sounds the app uses from ../public (one source for the web app and this app)
into assets/web, which git ignores. Run it before every build: python3 tool/sync_assets.py"""
import json, pathlib, re, shutil, sys

app = pathlib.Path(__file__).resolve().parent.parent
src, out = app.parent / 'public', app / 'assets' / 'web'
pics = """mascot n/ic-home n/ic-tafsir n/ic-game-funk n/ic-game-river n/bg-home n/map-tile n/ic-quran n/ic-hadith n/ic-adhkar n/ic-games n/ic-stories n/ic-draw n/ic-habits n/ic-parents n/ic-print n/ic-stickers r/cv-funk r/cv-river
 n/badge-star n/badge-trophy n/badge-medal r/pr-0 r/pr-1 r/pr-2 r/pr-3 r/pr-4 r/ic-ramadan r/lr-car r/lr-road r/lr-gate r/tf-goal r/rt-gym r/rt-garden r/lr-lamp-red r/lr-lamp-blue r/lr-lamp-green r/sk-butterfly r/sk-heart
 r/bg-noor r/bg-space r/bg-football r/bg-garden r/bg-beads r/tch-wave r/tch-listen r/tch-point r/tch-cheer
 r/ui-back r/ui-bulb r/ui-check r/ui-ear r/ui-flag r/ui-flame r/ui-headphones r/ui-lock r/ui-unlock r/ui-pause r/ui-play r/ui-plus
 r/ui-repeat r/ui-spark r/ui-star r/ui-gift r/ui-hand r/ui-funk r/ui-question r/ui-medal r/ui-hide r/ui-scroll r/tf-day r/tm-am r/hb-dua
 r/hb-quran r/hb-bed r/hb-teeth r/hb-bath r/hb-clothes r/hb-breakfast r/hb-water r/hb-toys r/hb-sleep r/hb-bag r/hb-homework r/hb-story
 r/hb-help r/hb-ball r/hb-plant r/rt-wake r/rt-wudu r/rt-pray r/rt-adhkar r/rt-mem r/rt-charity r/rt-lunch r/rt-snack r/rt-dinner r/rt-room
 r/rt-nap r/rt-school r/rt-draw r/rt-kind r/rt-family r/rt-play r/rt-walk r/rt-swim r/rt-cook r/rt-sew r/rt-screen""".split()
pics += [f'n/ic-game-{g}' for g in 'abask afoot arun balloons count ice juice next odd pairs seq wudu'.split()] + ['r/sk-star', 'r/sk-moon', 'r/sk-sun', 'r/sk-flower']
pics += [f'r/{p}' for p in '''rm-dates rm-dua rm-iftar rm-m0 rm-m1 rm-m2 rm-m3 rm-night rm-suhoor rm-taraweeh ed-clothes ed-gift ed-takbir ed-visit tm-night'''.split()]
pics += [f'r/{p.stem}' for k in ('gr', 'dy', 'ho', 'bo', 'br', 'ty', 'st', 'sc') for p in sorted((src / 'img/r').glob(k + '-*.webp'))] + ['r/gd-sun', 'r/gd-cloud', 'n/badge-crescent', 'r/rt-garden', 'mapbg'] + [f'r/hb-{x}-bg' for x in 'sew read cook garden pool'.split()]
pics += [f'r/ps-{i}-{g}' for i in range(1, 9) for g in 'bg']
pics += [f'g/{p.stem}' for p in sorted((src / 'img/g').glob('*.webp')) if p.stem not in ('lamp', 'night')]
pics += [f'r/ch-{g}{i}{h}' for g in 'bg' for i in range(1, 5) for h in ('', '-h')]
files = [f'img/{p}.webp' for p in pics]
files += [str(p.relative_to(src)) for p in sorted((src / 'img/r').glob('tf-[0-9]*.webp'))]
for g in ('img/h[0-9]*.webp', 'img/s[0-9]*_[0-9]*.webp', 'img/r/sh-*.webp', 'img/r/cs-*.webp', 'img/r/cp-*.webp', 'img/r/rd-*.webp', 'hs/*.mp3', 'nm/*.mp3', 'st/*.mp3', 'af_*.mp3'):
    files += [str(p.relative_to(src)) for p in sorted(src.glob(g))]
files += [str(p.relative_to(src)) for d in ('funk', 'river') for p in sorted((src / d).rglob('*')) if p.is_file() and p.suffix != '.txt']
lines = len(json.loads((app / 'assets/data/content.json').read_text())['sara'])  # the lines of sara.js, as exported
if lines != len(list((src / 'sara').glob('[0-9]*.mp3'))):
    sys.exit(f'sara.js has {lines} lines but there are other recordings: run tool/export_content.mjs again')
files += ['dua.mp3', 'teacher.mp3'] + [f'sara/{i}.mp3' for i in range(lines)]

# every picture named in the code must be in the list above
used = set()
for d in (app / 'lib').rglob('*.dart'):
    used |= {m for m in re.findall(r"'((?:n|r|g)/[a-z][\w-]*)'", d.read_text())}
own = {f'r/{p.stem}': p for p in (app / 'tool/pics').glob('*.webp')}  # pictures that only this app has
missing = sorted(u for u in used if u not in pics and u not in own and not u.endswith('-'))
if missing:
    sys.exit('add to sync_assets.py: ' + ' '.join(missing))

if out.exists():
    shutil.rmtree(out)
total = 0
for f in files:
    (out / f).parent.mkdir(parents=True, exist_ok=True)
    shutil.copy2(src / f, out / f)
    total += (src / f).stat().st_size
for name, p in own.items():
    shutil.copy2(p, out / 'img' / f'{name}.webp')
print(f'{len(files)} files, {total / 1e6:.1f} MB')
