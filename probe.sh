#!/usr/bin/env bash
# does the app stay up on this emulator setup? prints a short status, saves screenshots
cd tool; mkdir -p results/$PERSONA; P=com.vipraputra.path.test
adb wait-for-device; sleep 25; adb install -r -g app.apk | tail -1
adb logcat -c
A=$(adb shell cmd package resolve-activity --brief $P | tail -1 | tr -d '\r')
adb shell am start -n "$A" $EXTRA | tail -1
for i in 1 2 3 4 5; do sleep 18
  timeout 15 adb exec-out screencap -p > results/$PERSONA/p$i.png
  echo "PROBE $PERSONA t$i pid=$(timeout 10 adb shell pidof $P) front=$(timeout 10 adb shell dumpsys activity activities 2>/dev/null | grep -m1 -oE 'topResumedActivity.*' | cut -c1-110) png=$(stat -c %s results/$PERSONA/p$i.png)"
done
timeout 20 adb shell uiautomator dump /data/local/tmp/u.xml; timeout 10 adb exec-out cat /data/local/tmp/u.xml > results/$PERSONA/u.xml
echo "PROBE $PERSONA nodes=$(grep -o 'clickable="true"' results/$PERSONA/u.xml | wc -l)"
timeout 20 adb logcat -d -v time > results/$PERSONA/logcat.txt
exit 0
