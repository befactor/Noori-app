#!/usr/bin/env python3
"""Makes the short touch sounds (no music): assets/fx/*.wav. Free, made here from noise and simple tones."""
import math, pathlib, random, struct, wave

out = pathlib.Path(__file__).resolve().parent.parent / 'assets' / 'fx'
out.mkdir(parents=True, exist_ok=True)
R = 32000
random.seed(4)


def save(name, sec, f):
    n = int(R * sec)
    x = [f(i / R) for i in range(n)]
    m = max(abs(v) for v in x) or 1
    fade = int(R * .01)
    with wave.open(str(out / f'{name}.wav'), 'wb') as w:
        w.setnchannels(1), w.setsampwidth(2), w.setframerate(R)
        w.writeframes(b''.join(struct.pack('<h', int(v / m * GAIN[name] * 32767 * min(1, (n - i) / fade))) for i, v in enumerate(x)))


GAIN = dict(tap=.35, pop=.55, ok=.5, no=.4, clap=.6, drop=.55, knock=.6, chirp=.4, splash=.45)


def bubble(t, f0, f1, d):  # a water-drop: a tone that slides quickly and dies out
    if t < 0 or t > d * 3:
        return 0
    f = f0 + (f1 - f0) * (1 - math.exp(-t / (d * .4)))
    return math.sin(2 * math.pi * f * t) * math.exp(-t / d) * min(1, t / .004)


save('tap', .09, lambda t: bubble(t, 700, 950, .022))
save('pop', .16, lambda t: bubble(t, 380, 900, .04))
save('ok', .34, lambda t: bubble(t, 520, 1040, .06) + .9 * bubble(t - .11, 700, 1400, .07))
save('no', .26, lambda t: bubble(t, 330, 210, .08))
claps = sorted(random.uniform(0, 1.35) for _ in range(46))
low = [0.0]


def clap(t):
    a = sum(math.exp(-(t - c) / .012) for c in claps if 0 <= t - c < .09)
    low[0] += .45 * (random.uniform(-1, 1) - low[0])
    return a * low[0] * min(1, t / .1 + .3) * max(0, 1 - t / 1.7)


save('clap', 1.7, clap)
# four touches that sound clearly different, for remembering their order
save('drop', .3, lambda t: bubble(t, 300, 1150, .09))
save('knock', .2, lambda t: (math.sin(2 * math.pi * 210 * t) + .5 * random.uniform(-1, 1) * math.exp(-t / .006)) * math.exp(-t / .035) * min(1, t / .002))
save('chirp', .3, lambda t: bubble(t, 2300, 3300, .035) + bubble(t - .13, 2500, 3500, .04))
wet = [0.0]


def splash(t):
    wet[0] += (.6 - .5 * min(1, t / .4)) * (random.uniform(-1, 1) - wet[0])
    return wet[0] * min(1, t / .02) * math.exp(-t / .16) + .3 * bubble(t - .1, 340, 850, .08)


save('splash', .6, splash)
print(sorted(p.name for p in out.iterdir()))
