# ربيع: تعلم والعب (iPhone and Android)

Flutter app. Pictures, sounds and texts come from the web app in `../public`.

```
python3 tool/sync_assets.py     # copies pictures and sounds into assets/web (not in git)
flutter pub get
flutter analyze && flutter test
flutter test test/screens_test.dart --dart-define=SHOTS=/tmp/shots   # a picture of every screen
```

- `tool/export_content.mjs` writes the texts to `assets/data/content.json`. Run it again when the texts in `../public` change.
- `tool/make_icons.py` makes the app icons, `tool/make_fx.py` the touch sounds.
- Flutter 3.50 or newer: Material comes from `package:material_ui`.
- See `PLAN.md` for the screens and what is left.
