# The phone app beside the web app

Rule: the phone app matches the web. Only the look changes; no feature is dropped, no words of the Quran, hadiths, adhkar or stories are touched, and saved progress keeps its keys.

Web files are in `public/`, phone files in `app/lib/screens/`. **Same** = same layout as the web. **ChatGPT's own layout** = redrawn for the phone by ChatGPT; the remark says where it still differs from the web.

| Screen | Web | Phone | State |
|---|---|---|---|
| Home, today and explore | rabee.js | home.dart | Same |
| My day | rabee2.js | day.dart | Same (one act, large; the others small) |
| My day, building it | rabee2.js | day.dart `_build` | ChatGPT's own layout, 31 Dec |
| My week | rabee2.js | day.dart `_week` | ChatGPT's own layout, 31 Dec (two tabs; the web has four) |
| Goals, own things, rewards | rabee2.js | own.dart | ChatGPT's own layout, 31 Dec |
| Lesson | quran.js | lesson.dart | Same |
| Surah map | quran.js | map.dart | Same |
| Recite with the microphone | quran.js | recite.dart | Same |
| Check yourself | quran.js | self_check.dart | Same |
| Meanings | rabee.js | meanings.dart | Same |
| About a surah, whole surah | quran.js | surah.dart | ChatGPT's own layout, 31 Dec |
| Certificate | quran.js | certificate.dart | ChatGPT's own layout, 31 Dec |
| Hadith | rabee.js | hadith.dart | Same |
| All hadiths, question | rabee.js | hadith.dart | ChatGPT's own layout, 31 Dec |
| Adhkar | rabee.js | adhkar.dart | Same |
| After the prayer | rabee.js | after.dart | ChatGPT's own layout, 31 Dec |
| Friday, names of Allah | rabee.js | after.dart, ramadan.dart | ChatGPT's own layout, 31 Dec (names: the web shows the name of the day above all names) |
| Ramadan and Eid | rabee.js | ramadan.dart | ChatGPT's own layout, 31 Dec |
| Stories, companions | stories, companions.js | stories.dart | Same |
| A book | companions.js | stories.dart | Same (the phrase being read is lit) |
| Games | rabee.js | games.dart | Same (topics on the screen, opens at the level reached) |
| Level map | rabee.js | levels.dart | Same |
| Inside the small games | games2.js | sports.dart, shops.dart, play.dart | Same style: each game in its own painted place, gold edges, solid cards; ChatGPT may still make the ball games and the run richer |
| Funk and Funk's river | their own | web_game.dart | Not touched, on purpose |
| My room | play.js | room_boy.dart | Same |
| Wardrobe, room activities | play.js | room*.dart | ChatGPT's own layout, 31 Dec |
| Wudu and prayer | rabee.js | salah.dart | ChatGPT's own layout, 31 Dec |
| Drawing | rabee.js | draw.dart | Different on purpose: opens on all pictures, because the child's own coloured pictures show there |
| Printables | rabee.js | printables.dart, write.dart | ChatGPT's own layout, 31 Dec (the web opens on the sheet) |
| Stickers and places | rabee.js | stickers.dart, scenes.dart | ChatGPT's own layout, 31 Dec |
| Parents | rabee2.js | parents.dart | ChatGPT's own layout, 31 Dec (the web edits inside the tabs, the phone opens a page) |
| Start, setup, time is up | rabee.js | start.dart, setup.dart | ChatGPT's own layout, 31 Dec |

## Building blocks

`lib/core/theme.dart` (colours, `disp`, `txt`, `white` for words on a painted place), `lib/widgets/kid.dart` (`BigButton`, `RoundPic`, `Panel`, `Sky(place:)`), `lib/widgets/fit.dart` (`TopBar`, `FitText`, `Dots`, `Framed`, `Arrow`), `lib/widgets/court.dart` (`Dock`, `Picks`, `MoreBulb` = the light bulb that holds everything beside the one main button).

## Rules of the look

One large gold button on a screen; everything else is in the light bulb or small. No scrolling. Words on a painted place are white, words on a card are ink. Quran text is always fully visible. The smallest phone is 320 x 568.

## Checking

In `app/`: `python3 tool/sync_assets.py`, `dart format --page-width 160 lib test`, `flutter analyze`, `flutter test`. Pictures of the screens: `flutter test test/screens_test.dart --dart-define=SHOTS=/some/folder`.
