# My room: how the pictures stack
All pictures are 800x1200, same canvas. Order from back to front: shoes (`gr-s*`), the girl (`gr-girl`, `gr-girl-joy`), trousers `gr-k0`, hair `gr-r0`, then k, b, d, u, w, p, a, n, c, r, h, e, g.
- `gr-girl` is only head, neck and hands. What she wears when nothing is chosen: `gr-b0` pyjama top, `gr-k0` trousers, `gr-s0` slippers, `gr-r0` her own short hair.
- Hide `k0` with k, d, u, p, w. Hide `b0` with b, d, u, p, w. Hide `s0` with s. Hide `r0` with h, p, w.
- Each garment was drawn on the girl herself on a green background, inside a mask, then cut out (`tools/room`).
- Raise `GV` in `room.js` when a picture is redrawn.

## Second set and her day (27 December 2026)

New kinds: `o` coats, `f` scarf, `t` hats, `l` glasses, `y` pyjamas. The order, back to front:
shoes `s`, the girl, `k b d u y w p a n o c r h f t e l g`.

- Boots `s5`, `s6`: under skirts like other shoes, but over trousers (`k0`, `u2`, `y1`, `y2`, `y4`), whose lower 15.4% is cut off then.
- Umbrella `g3` holds its own hand, so the girl's own hand on that side is cut (`.nohand`).
- Faces: `gr-girl`, `-joy`, `-open` (waiting for a bite), `-chew`, `-sleep`, `-teeth`. Only the face differs.
- `dy-*.webp`: small things of the daily activities, 320x320, transparent. `dy-bed` is a scene.
- Scripts: `tools/room/build2.py` (clothes and faces), `items.py` (small things), `hair.py` (hair behind the cheeks).

`public/day.js` holds the activities: meals, prayer (wudu, prayer dress, the prayer), teeth, sleep, the seven daily
activities, the album and the daily new piece. Saved in `S.room`: `did` (today only), `gf` (new pieces opened),
`gd` (day of the last one), `dec` (decorations), `alb` (last 12 photos). Nothing is taken away for a missed day.
