#!/usr/bin/env python3
"""Draws ui-mic.webp in the look of the other rounded buttons' pictures (only the phone app has it)."""
import pathlib
import numpy as np
from PIL import Image, ImageFilter

S = 1024
y, x = np.mgrid[0:S, 0:S].astype(float)
rgb, a = np.zeros((S, S, 3)), np.zeros((S, S))
light = np.array([-.45, -.62, .65]); light /= np.linalg.norm(light)


def put(mask, nx, ny, color, dark):
    global rgb, a
    nz = np.sqrt(np.clip(1 - nx**2 - ny**2, 0, 1))
    d = np.clip(nx * light[0] + ny * light[1] + nz * light[2], 0, 1)
    spec = np.clip(d, 0, 1) ** 26
    c = np.array(dark) + (np.array(color) - np.array(dark)) * (d[..., None] ** .8)
    c = c + (255 - c) * (spec[..., None] * .75)
    m = mask[..., None]
    rgb = rgb * (1 - m) + c * m
    a = np.maximum(a, mask)


soft = lambda d: np.clip(.5 - d, 0, 1)  # signed distance to an edge of one pixel


def capsule(cx, y0, y1, r, color, dark):
    yy = np.clip(y, y0, y1)
    dx, dy = (x - cx) / r, (y - yy) / r
    put(soft(np.hypot(x - cx, y - yy) - r), np.clip(dx, -1, 1), np.clip(dy, -1, 1), color, dark)


def tube(points, r, color, dark):
    best, bx, by = np.full((S, S), 1e9), np.zeros((S, S)), np.zeros((S, S))
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        vx, vy = x1 - x0, y1 - y0
        t = np.clip(((x - x0) * vx + (y - y0) * vy) / (vx * vx + vy * vy + 1e-9), 0, 1)
        px, py = x - (x0 + t * vx), y - (y0 + t * vy)
        d = np.hypot(px, py)
        k = d < best
        best, bx, by = np.where(k, d, best), np.where(k, px, bx), np.where(k, py, by)
    put(soft(best - r), np.clip(bx / r, -1, 1), np.clip(by / r, -1, 1), color, dark)


purple, deep = (178, 84, 235), (92, 24, 150)
teal, sea = (70, 226, 205), (10, 118, 112)
arc = [(512 + 262 * np.cos(t), 470 + 262 * np.sin(t)) for t in np.linspace(0, np.pi, 40)]
tube([(774, 400)] + arc + [(250, 400)], 34, teal, sea)
tube([(512, 740), (512, 880)], 36, teal, sea)
tube([(380, 900), (644, 900)], 44, teal, sea)
capsule(512, 268, 500, 176, purple, deep)
for yy in (330, 412, 494):  # the slots of the head
    for side in (-1, 1):
        tube([(512 + side * 62, yy), (512 + side * 128, yy)], 15, (120, 42, 180), (70, 14, 120))
im = np.dstack([np.clip(rgb, 0, 255), a * 255]).astype('uint8')
out = Image.fromarray(im, 'RGBA').resize((256, 256), Image.LANCZOS)
out.save(pathlib.Path(__file__).with_name('ui-mic.webp'), quality=92, method=6)
