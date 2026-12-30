# Rabee: full interface review and redesign

You are the lead product designer and the engineer. You judge the interface harshly, you design the new one, and you build it. Claude reviews and tests what you push.

**Who uses it:** children aged 3 to 10, most of whom cannot read yet, on a phone held in portrait, and a busy parent who sets it up once. Arabic (RTL) first, English second.

**Owner's aim, in one line:** a much better experience, new screens, far fewer presses, everything obvious.

## Where things are
- The app is static: `public/index.html` plus the scripts and styles it loads, in that order. Later files wrap earlier functions (`render`, `go`, `vHome`...). `V.v` is the view, `V.sub` the inner screen, `S` the saved state.
- Pictures of today's screens (390 x 844): `docs/ui-review/before/`. Run them again: serve `public/` on port 8099, then `node crawl.mjs <outdir> first|m1|m2|m3|m4` in `tools/shots` (needs `playwright` and `@sparticuz/chromium`).
- An older, lighter review of yours: `docs/screens/review.md`.

## Presses today (counted)
| Job | Today |
|---|---|
| Open the app, reach home | about 19 seconds of opening dua, no way to go on |
| First run | dua, then 3 dialogs one after another (PIN 8 digits or skip, name + sex + age, world) |
| Home to today's memorization | 1 press when a surah is started, 2 when none is |
| Home to a story being read | scroll, then 3 presses (Stories, a story, Tell me the story) |
| Home to a game being played | 3 presses (Games, the game, a level) and 1 to 3 scrolls; locked until the day's steps are done |
| Leave a game or a lesson | 6 (Back, 4 digits, Enter) |
| Switch child | 7 (Other child, 4 digits, Enter, the child) |
| Open the parents' area | 6 |

Page heights at 844 px of screen: home 1995, games 2828, Quran map 5137, hadith map 5324, stories 2365, my day 1893, printables 1572, parents' settings 3701. Home shows 29 buttons, parents' settings 47.

## Fixed decisions (the owner's; keep them)
If you think one is wrong, say so in the critique under "Suggestions for the owner" and leave the app as it is.
1. Memorization, then one hadith, then the adhkar come before games and printables open.
2. The parents' PIN guards leaving a lesson and switching child.
3. One voice only: the existing recordings. No device speech, no new recordings, no music in games. Reciters stay.
4. Cartoon pictures in the present style. Women in full hijab and modest dress; boys and girls are not mixed in one picture; nothing that resembles a known character, logo or app. Prefer the art already in `public/img`.
5. The plans / subscription page stays hidden. Nothing that costs money to run.
6. Games stay 2D for now. Funk and the river game are not part of this job.
7. As far as possible each screen fits a phone without scrolling. Big targets, few words, the next step always the most visible thing.
8. No Quran text, hadith, adhkar, story or meaning is reworded, cut or reordered.
9. Saved progress survives: keep `localStorage` keys (`noori.v1`, `noori.pm`, `noori.p*`, `funk-save:*`) and the shape of `S`. New fields are optional with defaults.
10. The repository is public: no names of real people, no addresses, no secrets.

## Step 1, now: the critique
Write `docs/ui-review/critique.md`. Be blunt; no praise section. Look at the real screens in a browser as well as the pictures.
- Rank the problems by how much each hurts (a) a small child who cannot read, (b) a busy parent. For each: the screen, what goes wrong, the fix, presses before and after.
- Cover every screen: opening, first run, home, Quran map, lesson, hadith, adhkar and my day, stories and reader, games list, level map, game frame, drawing, printables, stickers, room, Ramadan, parents, dialogs and locks.
- Give the new structure (what home holds, what the bottom bar holds, what is gone), the design system (type sizes, colours, spacing, one button family, one header, one card) and the build order, screen by screen.
- End with "Suggestions for the owner".

Commit to branch `ui-redesign`, push, and stop there. Claude answers with what to build, then you implement.

## Step 2, after the answer: build it
One commit and push per screen on `ui-redesign`. Never touch `main`, `live` or `native`. Prefer replacing old code to stacking another override file. Test Arabic and English at 320, 390 and 430 px, touch only, the five worlds, a new child and a child with progress, games locked and open.
