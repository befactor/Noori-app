#!/bin/bash
# Opens the app on an Android emulator (GitHub's machine) and says what the screen shows.
# Use: bash app/tool/try_on_emulator.sh <x86_64 apk>
set -u
apk=$1; id=com.rabeeapp.rabee; sdk=$ANDROID_HOME; image="system-images;android-34;google_apis;x86_64"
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
sleep 35; say "screen 2" "$(texts)"
errors=$(adb logcat -d | grep -E "FATAL EXCEPTION|E/flutter|E flutter|AndroidRuntime: |ANR in $id" | head -20)
say errors "${errors:-none}"
adb shell pidof $id > /dev/null || { say app "closed by itself"; exit 1; }
[ -z "$(echo "$errors" | grep -E 'FATAL|ANR')" ]
