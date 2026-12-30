#!/bin/bash
# Installs the test APK, opens it, plays a little, keeps screenshots and the log
mkdir -p emu; P=com.jk.volleyball.test
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell settings put global hide_error_dialogs 1
adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0
# a small screen, because this machine draws without a graphics card
adb shell wm size 432x960; adb shell wm density 165; sleep 25
adb install -r jkvb_x86.apk | tee emu/install.txt
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V Godot:V GodotActivity:V AndroidRuntime:E DEBUG:F libc:F ActivityTaskManager:W '*:S' > emu/log.txt &
adb logcat -b events -v time > emu/ev_all.txt &
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher | tee emu/start.txt || true
shot(){ adb exec-out screencap -p > emu/$1.png; }
W=960; H=432; U=$(python3 -c "print($H/720)")
t(){ adb shell input tap $(python3 -c "print(int(($1)*$U), int(($2)*$U))"); }
hold(){ X=$(python3 -c "print(int(($1)*$U))"); Y=$(python3 -c "print(int(($2)*$U))"); adb shell input swipe $X $Y $X $Y $3; }
sleep 14; shot 01
adb shell pidof $P > emu/pid0.txt; [ -s emu/pid0.txt ] || { echo died >> emu/pid0.txt; sleep 20; adb shell am start -W -n $P/com.godot.game.GodotAppLauncher; }
sleep 10; shot 02
adb shell pidof $P > emu/pid1.txt
t 230 330; sleep 8; shot 04                        # play -> setup
CX=$(python3 -c "print($W/$U/2)"); t $CX 645; sleep 14; shot 05   # start match, gate
t $CX 300; sleep 12; shot 06
BX=$(python3 -c "print($W/$U-128)")
for i in $(seq 1 24); do hold $BX 602 $(( i%3==0 ? 900 : 60 )); sleep 2; [ $((i%2)) = 0 ] && shot $(printf %02d $((i/2+6))); done
# home button and back in: the match must still be there
adb shell input keyevent KEYCODE_HOME; sleep 4; shot 20; adb shell pidof $P > emu/pid2.txt; adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1; sleep 8; shot 21
adb shell input keyevent KEYCODE_BACK; sleep 5; shot 22
adb shell dumpsys gfxinfo $P > emu/gfx.txt || true
adb shell dumpsys meminfo $P | head -40 > emu/mem.txt || true
adb shell pidof $P > emu/pid.txt || echo "NOT RUNNING" > emu/pid.txt
grep -E 'volleyball|configuration_changed' emu/ev_all.txt | tail -80 > emu/ev.txt; rm emu/ev_all.txt
sort -u -k5 emu/log.txt | cut -c1-220 | head -60
cat emu/pid2.txt emu/pid0.txt emu/pid1.txt emu/pid.txt
