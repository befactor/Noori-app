# The phone app beside the web app

Rule: the phone app matches the web. Only the look changes; no feature is dropped, no words of the Quran, hadiths, adhkar or stories are touched, and saved progress keeps its keys.

Web files are in `public/`, phone files in `app/lib/screens/`. **Same** = same layout as the web. **Skin** = new background, cards and buttons, but still the older layout.

| Screen | Web | Phone | State |
|---|---|---|---|
| Home, today and explore | rabee.js | home.dart | Same |
| My day | rabee2.js | day.dart | Same (one act, large; the others small) |
| My day, building it | rabee2.js | day.dart `_build` | Skin |
| My week | rabee2.js | day.dart `_week` | Skin (two tabs; the web has four) |
| Goals, own things, rewards | rabee2.js | own.dart | Skin |
| Lesson | quran.js | lesson.dart | Same |
| Surah map | quran.js | map.dart | Same |
| Recite with the microphone | quran.js | recite.dart | Same |
| Check yourself | quran.js | self_check.dart | Same |
| Meanings | rabee.js | meanings.dart | Same |
| About a surah, whole surah | quran.js | surah.dart | Skin |
| Certificate | quran.js | certificate.dart | Skin |
| Hadith | rabee.js | hadith.dart | Same |
| All hadiths, question | rabee.js | hadith.dart | Skin |
| Adhkar | rabee.js | adhkar.dart | Same |
| After the prayer | rabee.js | after.dart | Skin |
| Friday, names of Allah | rabee.js | after.dart, ramadan.dart | Skin (names: the web shows the name of the day above all names) |
| Ramadan and Eid | rabee.js | ramadan.dart | Skin |
| Stories, companions | stories, companions.js | stories.dart | Same |
| A book | companions.js | stories.dart | Same (the phrase being read is lit) |
| Games | rabee.js | games.dart | Same (topics on the screen, opens at the level reached) |
| Level map | rabee.js | levels.dart | Same |
| Inside the small games | games2.js | sports.dart, shops.dart, play.dart | Same style: each game in its own painted place, gold edges, solid cards; ChatGPT may still make the ball games and the run richer |
| Funk and Funk's river | their own | web_game.dart | Not touched, on purpose |
| My room | play.js | room_boy.dart | Same |
| Wardrobe, room activities | play.js | room*.dart | Skin |
| Wudu and prayer | rabee.js | salah.dart | Skin |
| Drawing | rabee.js | draw.dart | Different on purpose: opens on all pictures, because the child's own coloured pictures show there |
| Printables | rabee.js | printables.dart, write.dart | Skin (the web opens on the sheet) |
| Stickers and places | rabee.js | stickers.dart, scenes.dart | Skin |
| Parents | rabee2.js | parents.dart | Skin (the web edits inside the tabs, the phone opens a page) |
| Start, setup, time is up | rabee.js | start.dart, setup.dart | Skin |

## Building blocks

`lib/core/theme.dart` (colours, `disp`, `txt`, `white` for words on a painted place), `lib/widgets/kid.dart` (`BigButton`, `RoundPic`, `Panel`, `Sky(place:)`), `lib/widgets/fit.dart` (`TopBar`, `FitText`, `Dots`, `Framed`, `Arrow`), `lib/widgets/court.dart` (`Dock`, `Picks`, `MoreBulb` = the light bulb that holds everything beside the one main button).

## Rules of the look

One large gold button on a screen; everything else is in the light bulb or small. No scrolling. Words on a painted place are white, words on a card are ink. Quran text is always fully visible. The smallest phone is 320 x 568.

## Checking

In `app/`: `python3 tool/sync_assets.py`, `dart format --page-width 160 lib test`, `flutter analyze`, `flutter test`. Pictures of the screens: `flutter test test/screens_test.dart --dart-define=SHOTS=/some/folder`.
