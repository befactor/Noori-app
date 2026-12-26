#!/bin/sh
# Builds a browser copy of the app, only for looking at the screens on a phone without installing.
# It is made outside the project: the app itself is for iPhone and Android.
# Use: sh app/tool/browser_copy/build.sh <empty work folder>     -> <work folder>/build/web
set -e
app=$(cd "$(dirname "$0")/../.." && pwd); work=$1
python3 "$app/tool/sync_assets.py"
mkdir -p "$work" && cp -r "$app/lib" "$app/assets" "$app/pubspec.yaml" "$work/"
cd "$work" && [ -d web ] || flutter create --platforms web --project-name rabee . > /dev/null
rm -rf test && cp "$app/tool/browser_copy/index.html" web/index.html
cp "$app"/ios/Runner/Assets.xcassets/AppIcon.appiconset/*1024x1024*.png web/icons/Icon-512.png
flutter build web --release --no-web-resources-cdn
cd build/web && rm -rf canvaskit/skwasm* canvaskit/wimp* canvaskit/webparagraph canvaskit/*.symbols canvaskit/*/*.symbols flutter.js.map
