#!/usr/bin/env bash
cd tool; O=results/$PERSONA; mkdir -p $O; P=com.vipraputra.path.test
( while true; do echo "$(date +%T) $(free -m | awk '/Mem/{print "used="$3" avail="$7}') emu=$(ps -C qemu-system-x86_64-headless,qemu-system-x86_64 -o rss=,pcpu= | tr '\n' ' ')" >> $O/host.txt; sleep 4; done ) & M=$!
adb wait-for-device; sleep 20; adb install -r -g app.apk | tail -1
timeout 230 adb logcat -v time > $O/logcat.txt & 
A=$(adb shell cmd package resolve-activity --brief $P | tail -1 | tr -d '\r')
adb shell am start -n "$A" | tail -1
for i in 1 2 3 4 5 6; do sleep 14
  timeout 15 adb exec-out screencap -p > $O/p$i.png
  echo "PROBE $PERSONA t$i pid=$(timeout 10 adb shell pidof $P 2>&1) png=$(stat -c %s $O/p$i.png) $(tail -1 $O/host.txt)"
done
timeout 20 adb shell uiautomator dump /data/local/tmp/u.xml; timeout 10 adb exec-out cat /data/local/tmp/u.xml > $O/u.xml
echo "PROBE $PERSONA nodes=$(grep -o 'clickable="true"' $O/u.xml | wc -l)"
sudo dmesg | tail -15 > $O/dmesg.txt; grep -iE 'oom|killed|segfault|trap' $O/dmesg.txt | sed 's/^/PROBE dmesg /'
find /tmp /home/runner/.android -iname '*crash*' -newer app.apk 2>/dev/null | head | sed 's/^/PROBE crashfile /'
kill $M; exit 0
