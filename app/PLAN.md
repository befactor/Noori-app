# Screen plan

Test for every screen (owner's request, 27 Dec 2026): very attractive to children and very easy for them.
One main action, large and at the same place; a picture for every word; the teacher's recording where one exists;
an answer (sound, motion) to every touch; no more than two touches from opening the app to memorizing.

## Rules that hold everywhere
- One voice only: the recorded teacher. No device speech. The opening dua keeps its recorded child's voice. No music.
- Leaving a lesson, a game or the settings asks for the parents' code. A parent who forgot it answers a multiplication and sets a new one.
- Today's steps open the games: memorize, one hadith, five adhkar.
- No ads, no tracking, no links out, purchases only behind the parents' code (Apple 1.3, Google Families).

## Native screens
| Screen | State | Taken as it is from the web app |
|---|---|---|
| Opening dua (once a day) | done | text, recording |
| Set-up: name, age (3 to 10, or typed 2 to 18: `widgets/age.dart`), code or none (`pin` = `off`), character, world | done | characters, five worlds |
| Home: character, next step, picture doors | done | background, icons |
| Children (up to three) | done | |
| Surah map: go on from the last ayah, review the last surah, reciter; the memorizing step of the home page opens it | done | garden picture, quran.js |
| Lesson: listen, repeat five times, link, words hide step by step; ayah numbers, next ayah, hide or show, whole surah, reciter (`widgets/quran.dart`) | done | surahs, meanings, reciters, quran.js |
| About a surah (`core/facts.dart`, `screens/surah.dart`): facts, what it is about, why it was revealed; read aloud: the 38 lines "سورة X. ..." are recorded (342-379) | done | NZ, MAD in quran.js |
| Self check with buttons (`self_check.dart`), without microphone or internet; the whole of a memorized surah with at most two repeats gives the third star (`sst.r`) | done | selfHtml, `QRN.test` |
| "I finished today's portion": asks once when it is not reached, no code, then the hadith | done | wardOk |
| Settings behind a gear (`parents.dart`): portion, reciter, lock, world, language, voice, age, going without a code | done | |
| Hadith (42) with sound and one question; in English its simple words under the Arabic text | done | texts, 40 recordings, pictures, en.js |
| Adhkar one at a time, five a day | next | texts, recordings |
| Stories (20) and the Companions (8), Arabic and English; an English page without a recording is silent | done | texts, pictures, narration, en.js |
| My day: picture routine, weekly chart, goal | next | pictures |
| Prayer and wudu steps, Ramadan, surah meanings | next | pictures, texts |
| Drawing and colouring, tracing letters | after | colouring pages |
| Simple games (pairs, odd one, count, sequence, pattern, balloons, ice cream, juice); a finished order is given with one big button; asked for a colour, the balloon itself has it | done | pictures |
| Letter games (runner, football, basketball) | after | pictures |
| My room, hers (`RoomScreen`, `girlDay`): her day in the same steps as his; her wardrobe is a page of its own (`WardrobeScreen`, mark `gwear0`..`gwear4`); a new activity every day, one gift a week | done | clothes, rooms, recordings 155-201 |
| My room, his (`RoomScreen`, `boyDay`): his day step by step, kept apart from hers (`broom` in the saved record) | done | clothes, rooms, recordings |
| Topic and level map before a game (`levels.dart`): ten levels, stars per child (`glv`), what to learn (`topic`) | done | glevels.js, numbers of each level |
| Surah meanings (`meanings.dart`, `tf`), from the lesson and the surah map | done | tafsir.js |
| Own things in the day (`custom`), goal with the parents' prize (`fg`, prize in `prize`), weekly reward (`rewards`, `rewW`, `rewP`, `pending`): `own.dart` | done | rabee2.js, index.html |
| Decoration sets of the room (`widgets/decor.dart`): fixed places, one touch (`dec`, `ds`) | done | day.js |
| Pages to print, eleven kinds, and three tables (`printables.dart`), behind the parents' code; beside each letter to trace its picture and word (`letters`). Pictures: `tool/make_sheets.mjs`, then `tool/pack_sheets.py`, again when sheets.js lists new pages | done | sheets.js, `LPIC` |
| Adhkar after the prayer (`log.ap`), Friday (`log.fr`, its door is there on Fridays only), names of Allah (`nms`): `after.dart` | done | additions.js, more.js |
| Parents' profile (`rabee.app` `parent`); the river game has only the water (`rv` keeps the review days): parents.dart | done | more.js |
| Recitation check (`core/recite.dart`, `screens/recite.dart`): the phone's own speech recognition, on the phone itself first, and by its normal service as soon as that hears nothing; a parent agrees first (`rabee.app` `mic`) | done | norm, lev, compare in index.html |
| Certificate (`certificate.dart`) after a memorized surah and its self check, printed behind the parents' code | done | certSvg |
| Weekly chart: goal (`wg`), won weeks (`wd`), hidden habits (`hh`), fasting, twelve weeks back | done | rabee.js |
| Sticker album (`stickers.dart`): four on a page with the names of the achievements, `stk` and `bkc` in the saved record; the first book (`stBook`) moves into it by itself. Ten scenes to stick on (`scenes.dart`, `scn`). A scene or a drawing goes to the photos of the phone (`core/photos.dart`, add only) | done | stickers.js |
| Weekly report, times (`us`, `ms`), screen time with its sections (`sc`), reminders | done | |
| Subscriptions: one free week, 5 JD monthly, 25 JD yearly, 50 JD once | after | |

## Embedded at first
Funk and the river (3D, Three.js): opened inside the app from files on the device by a small local server. Rebuilt later only if they feel slow.

## Saved progress
Each child is one record on the device with the same field names as the web app's `noori.v1`, so a parent can carry progress over
from the web with a code (to build). The phone's own backup covers a new phone. Nothing is sent anywhere.

## Offline
Everything is inside the app except the reciter: each surah is downloaded the first time it is opened and kept. With no internet
the lesson still works by reading and tapping.

## Size
Only pictures and sounds that a screen uses are copied (`tool/sync_assets.py` fails if one is missing). On 27 Dec 2026: 78 MB
of pictures and sounds, 28 MB of them the stories (`st/`), 7 stories and the Companions also in English.

## Only the owner can settle
1. Written permission of the reciters (or their publishers) before the app is sold.
2. The app's permanent id. `com.rabeeapp.rabee` is provisional and can't be changed after the first upload.
3. A yes for each Codemagic build (about 2 USD), the store records, the subscriptions and each upload.
4. A privacy policy page and the age group (Apple Kids Category, Google "children only").
