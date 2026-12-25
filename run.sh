#!/usr/bin/env bash
cd tool; mkdir -p "results/$PERSONA"
( while true; do adb wait-for-device; adb logcat -v time flutter:V AndroidRuntime:E ActivityManager:W libc:F DEBUG:F '*:S' >> "results/$PERSONA/logcat.txt" 2>/dev/null; sleep 2; done ) & L=$!
bash scripts/android/run_agent.sh
adb shell dumpsys meminfo com.vipraputra.path.test > "results/$PERSONA/meminfo.txt" 2>&1
adb shell dumpsys gfxinfo com.vipraputra.path.test > "results/$PERSONA/gfxinfo.txt" 2>&1
kill $L; pkill -f 'adb logcat' ; exit 0
