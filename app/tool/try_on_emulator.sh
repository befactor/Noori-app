#!/bin/bash
# Opens the app on an Android emulator (GitHub's machine) and says what the screen shows.
# Use: bash app/tool/try_on_emulator.sh <x86_64 apk> <x86_64 apk of the tour> <folder for pictures>
set -u
apk=$1; tour=$2; out=$3; id=com.rabeeapp.rabee; sdk=$ANDROID_HOME; image="system-images;android-34;google_apis;x86_64"
say() { echo "::notice title=$1::$(echo "$2" | tr '\n' '|' | cut -c1-3500)"; }
export PATH="$sdk/cmdline-tools/latest/bin:$sdk/platform-tools:$sdk/emulator:$PATH"
echo 'KERNEL=="kvm", GROUP="kvm", MODE="0666", OPTIONS+="static_node=kvm"' | sudo tee /etc/udev/rules.d/99-kvm4all.rules > /dev/null
sudo udevadm control --reload-rules && sudo udevadm trigger --name-match=kvm
yes | sdkmanager --install emulator platform-tools "$image" > /dev/null
export ANDROID_AVD_HOME="$HOME/.android/avd" ANDROID_USER_HOME="$HOME/.android"; mkdir -p "$ANDROID_AVD_HOME"
echo no | avdmanager create avd -n phone -k "$image" -d pixel_6 --force
emulator -avd phone -no-window -no-audio -no-boot-anim -no-snapshot -gpu swiftshader_indirect > /tmp/emulator.log 2>&1 &
timeout 120 adb wait-for-device || { say emulator "did not start: $(tail -5 /tmp/emulator.log)"; exit 1; }
timeout 300 bash -c 'until [ "$(adb shell getprop sys.boot_completed | tr -d "\r")" = 1 ]; do sleep 3; done' || { say emulator "did not finish starting"; exit 1; }
sleep 15
adb install -r "$apk" || { say install failed; exit 1; }
adb logcat -c
adb shell am start -W -n $id/.MainActivity | tee /tmp/start.txt
say start "$(grep -E 'Status|TotalTime' /tmp/start.txt)"
texts() { adb shell uiautomator dump /sdcard/u.xml > /dev/null 2>&1; adb shell cat /sdcard/u.xml | grep -oE '(text|content-desc)="[^"]+"' | cut -d'"' -f2 | sort -u; }
sleep 8; say "screen 1" "$(texts)"
adb exec-out screencap -p > /tmp/start.png
sleep 35; say "screen 2" "$(texts)"
errors=$(adb logcat -d | grep -E "FATAL EXCEPTION|E/flutter|E flutter|AndroidRuntime: |ANR in $id" | head -20)
say errors "${errors:-none}"
adb shell pidof $id > /dev/null || { say app "closed by itself"; exit 1; }
[ -z "$(echo "$errors" | grep -E 'FATAL|ANR')" ] || exit 1
# the tour: a picture of every screen, and every kind of recording played once
mkdir -p "$out"; cp /tmp/start.png "$out/real-start.png"
adb uninstall $id > /dev/null; adb install "$tour" || { say install "the tour failed"; exit 1; }
adb shell pm grant $id android.permission.RECORD_AUDIO; adb logcat -c
say speech "$(adb shell cmd package query-services -a android.speech.RecognitionService 2>/dev/null | grep -E 'packageName|name=' | sort -u | head -6)"
timeout 1200 python3 "$(dirname "$0")/tour/camera.py" android emulator-5554 "$out" & cam=$!
sleep 3; adb shell am start -W -n $id/.MainActivity > /dev/null
wait $cam || say tour "did not reach its end"
say tour "$(grep -v ^shot "$out/log.txt")"
say "tour errors" "$(adb logcat -d | grep -E 'FATAL EXCEPTION|E flutter|AndroidRuntime: ' | head -20)"
adb shell pidof $id > /dev/null || { say tour "closed by itself"; exit 1; }
