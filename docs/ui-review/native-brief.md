# Brief for ChatGPT: the phone app

Branch `native-look`. The phone app (Flutter, in `app/`) now follows the look of the web app. Read `docs/ui-review/native.md` first: it lists every screen, its web file, its phone file and its state, and the rules of the look. `docs/ui-review/KEEP.md` lists what must not be lost.

1. Say first whether you can install Flutter 3.50.4 and run `flutter analyze` and `flutter test` here. If you can't, change only what you can reason about safely and say so: Claude checks everything.
2. Screens marked **Skin**: give each the layout of its web screen: one large gold button, the rest small or in the light bulb. Order: own.dart (goals), day.dart `_week`, after.dart, ramadan.dart, salah.dart, draw.dart, printables.dart, parents.dart, stickers.dart.
3. Inside the small games (sports.dart, shops.dart, play.dart): they already have painted places and gold-edged cards. Make football, basketball, the run and the balloons richer (depth, light, better ground and sky), with clear targets for small fingers. They stay 2D. Funk and Funk's river are not touched.
4. Only the look changes. No text of the Quran, hadiths, adhkar, stories or meanings is changed, no saved key, no feature removed, no music, no device speech, no new packages. Women in full hijab, boys and girls apart.
5. Format with `dart format --page-width 160 lib test`. Commit to a new branch, not to main, native or live.
