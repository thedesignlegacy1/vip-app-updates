#!/usr/bin/env bash
# The image has only a stub of the Play Store. With it the app closes itself (its update check fails and calls exit(0)),
# so the stub is removed here: the app then skips the check and the rest can be tested.
cd tool; O=results/$PERSONA; mkdir -p $O
adb wait-for-device; adb shell pm uninstall --user 0 com.android.vending; adb shell pm disable-user --user 0 com.android.vending
( for i in $(seq 1 60); do timeout 60 adb logcat -v time flutter:V AndroidRuntime:E ActivityManager:I libc:F DEBUG:F AppLovinSdk:W '*:S' >> $O/logcat.txt 2>/dev/null; sleep 1; done ) & L=$!
timeout 2700 bash scripts/android/run_agent.sh
for s in meminfo gfxinfo; do timeout 30 adb shell dumpsys $s com.vipraputra.path.test > $O/$s.txt 2>&1; done
echo "ALIVE emulator: $(timeout 10 adb get-state 2>&1), screenshots: $(find $O -name '*.png' | wc -l)"
kill $L; pkill -f 'logcat -v time'; exit 0
