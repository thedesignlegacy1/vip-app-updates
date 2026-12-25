#!/usr/bin/env bash
cd tool; O=results/$PERSONA; mkdir -p $O; adb wait-for-device
( for i in $(seq 1 60); do timeout 60 adb logcat -v time flutter:V AndroidRuntime:E ActivityManager:I libc:F DEBUG:F '*:S' >> $O/logcat.txt 2>/dev/null; sleep 1; done ) & L=$!
timeout 2700 bash scripts/android/run_agent.sh
for s in meminfo gfxinfo; do timeout 30 adb shell dumpsys $s com.vipraputra.path.test > $O/$s.txt 2>&1; done
echo "ALIVE emulator: $(timeout 10 adb get-state 2>&1), screenshots: $(find $O -name '*.png' | wc -l)"
kill $L; pkill -f 'logcat -v time'; exit 0
