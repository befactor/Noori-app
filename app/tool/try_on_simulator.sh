#!/bin/bash
# Opens the app and its tour on iPhone and iPad simulators (GitHub's Mac) and keeps the pictures.
# Use: bash app/tool/try_on_simulator.sh <folder of the app> <folder of the tour> <folder for pictures>
set -u
app=$1; tour=$2; out=$3; id=com.rabeeapp.rabee
say() { echo "::notice title=$1::$(echo "$2" | tr '\n' '|' | cut -c1-3500)"; }
xcrun simctl list devicetypes | grep -E "iPhone|iPad" | tail -30
pick() { xcrun simctl list devicetypes -j | python3 -c "import json,sys,re; l=[d for d in json.load(sys.stdin)['devicetypes'] if re.search(sys.argv[1], d['name'])]; print(max(l, key=lambda d: [int(x) for x in re.findall(r'\d+', d['name'])])['identifier'])" "$1"; }
runtime=$(xcrun simctl list runtimes -j | python3 -c "import json,sys; print([r['identifier'] for r in json.load(sys.stdin)['runtimes'] if r['platform']=='iOS' and r['isAvailable']][-1])")
for kind in iphone:'iPhone .*Pro Max' ipad:'iPad Pro 13'; do
  name=${kind%%:*}; type=$(pick "${kind#*:}")
  dev=$(xcrun simctl create "$name" "$type" "$runtime") || { say "$name" "no such simulator"; continue; }
  xcrun simctl boot "$dev"; xcrun simctl bootstatus "$dev" -b > /dev/null
  xcrun simctl status_bar "$dev" override --time 9:41 --batteryState charged --batteryLevel 100 --wifiBars 3 --cellularBars 4
  say "$name" "$type on $runtime"
  if [ $name = iphone ]; then
    xcrun simctl install "$dev" "$app"; xcrun simctl launch "$dev" $id; sleep 25
    mkdir -p "$out/$name"; xcrun simctl io "$dev" screenshot "$out/$name/real-start.png"
    xcrun simctl spawn "$dev" launchctl list | grep -q $id && say start "the app is running after 25 seconds" || say start "the app closed by itself"
    xcrun simctl terminate "$dev" $id; xcrun simctl uninstall "$dev" $id
  fi
  # the camera first: the tour does not wait for it
  python3 "$(dirname "$0")/tour/camera.py" ios "$dev" "$out/$name" & cam=$!
  sleep 3; xcrun simctl install "$dev" "$tour"; xcrun simctl launch "$dev" $id
  for i in $(seq 120); do kill -0 $cam 2> /dev/null || break; sleep 10; done
  kill $cam 2> /dev/null && say "tour $name" "did not reach its end"
  say "tour $name" "$(grep -v ^shot "$out/$name/log.txt")"
  xcrun simctl shutdown "$dev"
done
ls ~/Library/Logs/DiagnosticReports | grep -i runner && say crash "$(ls ~/Library/Logs/DiagnosticReports | grep -i runner)"
true
