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
G=0
for i in $(seq 1 75); do
  sleep 5; shot $(printf %02d $i)
  if [ $G = 0 ] && grep -aq "TOUR ROOM" emu/log.txt; then G=1; C=$(grep -a "TOUR ROOM" emu/log.txt | head -1 | sed 's/.*ROOM \([A-Z0-9]*\).*/\1/'); echo "room $C" > emu/room.txt; (timeout 130 godot --headless --path game -s tools/ci_room.gd -- guest $C rtc 110 > emu/guest.txt 2>&1 &); fi
  grep -aq "TOUR share ok" emu/log.txt && [ ! -f emu/back ] && { sleep 3; shot share; touch emu/back; adb shell input keyevent KEYCODE_BACK; sleep 1; adb shell input keyevent KEYCODE_BACK; }
  grep -aq "TOUR probe" emu/log.txt && [ ! -f emu/pr ] && { touch emu/pr; shot probe; adb shell cmd statusbar expand-notifications; sleep 2; shot notif; adb shell cmd statusbar collapse; }
  grep -aq "TOUR match" emu/log.txt && [ $i -gt 14 ] && [ ! -f emu/notif.txt ] && { adb shell dumpsys notification --noredact | grep -a -A70 "pkg=$P" | grep -a "pkg=\|android.title\|android.text" | head > emu/notif.txt; adb shell dumpsys appwidget | grep -a "volleyball" | head -5 > emu/widget.txt; adb shell dumpsys alarm | grep -a "$P" | head -8 > emu/alarm.txt; }
  grep -aq "TOUR done\|no guest came" emu/log.txt && break
done
# an invitation link opened from another app
adb shell am force-stop $P; sleep 2; adb shell am start -W -a android.intent.action.VIEW -d "jkvb://room/ABCDE" | tee emu/link.txt; sleep 14; shot link
adb shell content query --uri content://media/external/images/media --projection _display_name:relative_path | grep -i "jk" > emu/gallery.txt
adb shell dumpsys meminfo $P | head -40 > emu/mem.txt || true
adb shell pidof $P > emu/pid.txt || echo "NOT RUNNING" > emu/pid.txt
grep -a "TOUR\|FATAL\|SCRIPT\|ERROR" emu/log.txt | cut -c1-260 | head -80
rm -f emu/back emu/pr; true
