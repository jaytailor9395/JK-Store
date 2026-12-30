#!/bin/bash
# Installs the test APK, opens it, plays a little, keeps screenshots and the log
mkdir -p emu; P=com.jk.volleyball.test
adb install -r jkvb_x86.apk | tee emu/install.txt
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V AndroidRuntime:E DEBUG:F libc:F ActivityManager:W '*:S' > emu/log.txt &
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher | tee emu/start.txt || true
adb shell monkey -p $P -c android.intent.category.LAUNCHER 1 | tee -a emu/start.txt
shot(){ adb exec-out screencap -p > emu/$1.png; }
sleep 6; shot 01; sleep 30; shot 02
S=$(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1); A=${S%x*}; B=${S#*x}; W=$(( A > B ? A : B )); H=$(( A > B ? B : A )); echo "$W $H" > emu/size.txt
# positions are fractions of a landscape screen; the UI is 720 units tall
U=$(python3 -c "print($H/720)")
t(){ adb shell input tap $(python3 -c "print(int(($1)*$U), int(($2)*$U))"); }
t 230 330; sleep 5; shot 03                       # play
CX=$(python3 -c "print($W/$U/2)"); t $CX 645; sleep 12; shot 04   # start match, gate
t $CX 300; sleep 8; shot 05
BX=$(python3 -c "print($W/$U-128)")
for i in $(seq 1 14); do t $BX 602; sleep 3; shot $(printf %02d $((i+5))); done
adb shell dumpsys gfxinfo $P > emu/gfx.txt || true
adb shell dumpsys meminfo $P | head -40 > emu/mem.txt || true
adb shell pidof $P > emu/pid.txt || echo "NOT RUNNING" > emu/pid.txt
sort -u -k5 emu/log.txt | cut -c1-220 | head -60
cat emu/pid.txt
