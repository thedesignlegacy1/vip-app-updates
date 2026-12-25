#!/usr/bin/env bash
# Real Play Store image, no account: does the app stay open, online and offline?
cd tool; O=results/$PERSONA; mkdir -p $O; P=com.vipraputra.path.test
adb wait-for-device; sleep 30; adb install -r -g app.apk | tail -1
timeout 330 adb logcat -v time > $O/logcat.txt &
A=$(adb shell cmd package resolve-activity --brief $P | tail -1 | tr -d '\r')
go() { adb shell am force-stop $P; adb shell am start -n "$A" | tail -1; for i in 1 2 3 4; do sleep 12
  timeout 15 adb exec-out screencap -p > $O/$1-$i.png; echo "PROBE $1 t$i pid=$(timeout 10 adb shell pidof $P 2>&1)"; done; }
adb shell pm list packages com.android.vending; go online; go online2
adb shell cmd connectivity airplane-mode enable; sleep 3; go offline
echo "PROBE end"; exit 0
