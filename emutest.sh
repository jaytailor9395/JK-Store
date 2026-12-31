#!/bin/bash
# Installs the test APK and lets the game's own tour walk through it; keeps screenshots and the log
mkdir -p emu; P=com.jk.volleyball.test
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put global hide_error_dialogs 1
adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0
adb shell wm size 432x960; adb shell wm density 165; sleep 25
adb install -r jkvb_x86.apk | tee emu/install.txt
adb shell pm grant $P android.permission.POST_NOTIFICATIONS; adb shell pm grant $P android.permission.RECORD_AUDIO
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V Godot:V GodotActivity:V AndroidRuntime:E DEBUG:F libc:F ActivityTaskManager:W '*:S' > emu/log.txt &
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher | tee emu/start.txt || true
sleep 12; adb shell pidof $P || { echo died >> emu/start.txt; sleep 15; adb shell am start -W -n $P/com.godot.game.GodotAppLauncher; }
shot(){ adb exec-out screencap -p > emu/$1.png; }
G=0; QUICK=0
[ $QUICK = 1 ] || for i in $(seq 1 75); do
  sleep 5; shot $(printf %02d $i)
  if [ $G = 0 ] && grep -aq "TOUR ROOM" emu/log.txt; then G=1; C=$(grep -a "TOUR ROOM" emu/log.txt | head -1 | sed 's/.*ROOM \([A-Z0-9]*\).*/\1/'); echo "room $C" > emu/room.txt; (timeout 130 godot --headless --path game -s tools/ci_room.gd -- guest $C rtc 110 > emu/guest.txt 2>&1 &); fi
  grep -aq "TOUR share ok" emu/log.txt && [ ! -f emu/back ] && { sleep 3; shot share; touch emu/back; adb shell input keyevent KEYCODE_BACK; sleep 1; adb shell input keyevent KEYCODE_BACK; }
  grep -aq "TOUR probe" emu/log.txt && [ ! -f emu/pr ] && { touch emu/pr; shot probe; adb shell cmd statusbar expand-notifications; sleep 2; shot notif; adb shell cmd statusbar collapse; }
  grep -aq "TOUR match" emu/log.txt && [ $i -gt 14 ] && [ ! -f emu/notif.txt ] && { adb shell dumpsys notification --noredact | grep -a -A70 "pkg=$P" | grep -a "pkg=\|android.title\|android.text" | head > emu/notif.txt; adb shell dumpsys appwidget | grep -a "volleyball" | head -5 > emu/widget.txt; adb shell dumpsys alarm | grep -a "$P" | head -8 > emu/alarm.txt; }
  grep -aq "TOUR done\|no guest came" emu/log.txt && break
done
# an invitation link opened from another app
adb shell am force-stop $P; sleep 2; adb shell am start -W -a android.intent.action.VIEW -d "jkvb://room/ABCDE" | tee emu/link.txt; sleep 25; shot link
# the same invitation as a web link, in Chrome, the way WhatsApp opens it
top(){ adb shell dumpsys activity activities | grep -a "topResumedActivity\|ResumedActivity:" | head -2 | tee -a emu/web.txt; }
L(){ for i in $(seq 1 $2); do grep -aq "$1" emu/log.txt && return; sleep 1; done; echo "never: $1" >> emu/web.txt; }
web(){ adb shell "am start -a android.intent.action.VIEW -p com.android.chrome -d 'https://jaytailor9395.github.io/vb/?r=$1'" >> emu/web.txt; }
echo "chrome --disable-fre --no-first-run --no-default-browser-check" > ccl; adb push ccl /data/local/tmp/chrome-command-line; adb shell am set-debug-app --persistent com.android.chrome; adb shell dumpsys package com.android.chrome | grep -m1 versionName > emu/web.txt
adb shell am force-stop $P; adb shell settings put system user_rotation 0; sleep 3
echo "== closed game, page opens it by itself?" >> emu/web.txt; web KLMNP; sleep 6; shot web1; L 'LINK room KLMNP' 90; top; sleep 4; shot web2
if ! tail -2 emu/web.txt | grep -q volleyball; then echo "== tap the button" >> emu/web.txt; for k in 1 2 3; do adb shell uiautomator dump /sdcard/u.xml >/dev/null; B=$(adb shell cat /sdcard/u.xml | tr '>' '\n' | grep -a "રૂમ ખોલો" | grep -o 'bounds="[^"]*"' | head -1 | grep -o '[0-9]*' | tr '\n' ' '); [ -n "$B" ] && break; sleep 4; done; echo "button $B" >> emu/web.txt; set -- $B; [ -n "$4" ] && adb shell input tap $((($1+$3)/2)) $((($2+$4)/2)); L 'LINK room KLMNP' 90; shot web3; top; fi
echo "== game already open, second link" >> emu/web.txt; adb shell am force-stop com.android.chrome; L 'screen page' 60; (timeout 150 godot --headless --path game -s tools/ci_room.gd -- host QRSTU rtc 140 > emu/host.txt 2>&1 &); sleep 12; web QRSTU; L 'LINK room QRSTU' 40; sleep 8; shot web4; L 'screen match' 40; sleep 12; shot web6; top; grep -a "connected\|score" emu/host.txt >> emu/web.txt
grep -a "LINK room" emu/log.txt >> emu/web.txt
adb shell content query --uri content://media/external/images/media --projection _display_name:relative_path | grep -i "jk" > emu/gallery.txt
adb shell dumpsys meminfo $P | head -40 > emu/mem.txt || true
adb shell pidof $P > emu/pid.txt || echo "NOT RUNNING" > emu/pid.txt
echo "== game not installed" >> emu/web.txt; adb uninstall $P; adb shell am force-stop com.android.chrome; web VWXYZ; sleep 12; shot web5; top; cat emu/web.txt
grep -a "TOUR\|FATAL\|SCRIPT\|ERROR" emu/log.txt | cut -c1-260 | head -80
rm -f emu/back emu/pr; true
