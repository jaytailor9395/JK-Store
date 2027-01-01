#!/bin/bash
# The test app on a phone: freezes with a real touch, marks with a real finger, then lets it try itself and brings the report back
mkdir -p emu; P=com.jk.volleyball.test
adb shell settings put secure immersive_mode_confirmations confirmed; adb shell settings put global hide_error_dialogs 1
adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0
adb shell wm size 432x960; adb shell wm density 165; sleep 25
adb install -r jkvb_x86.apk | tee emu/install.txt; adb shell pm grant $P android.permission.POST_NOTIFICATIONS; adb shell pm grant $P android.permission.RECORD_AUDIO
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V Godot:V GodotActivity:V AndroidRuntime:E DEBUG:F libc:F '*:S' > emu/log.txt &
adb shell am start -W -n $P/com.godot.game.GodotAppLauncher | tee emu/start.txt || true
shot(){ adb exec-out screencap -p > emu/$1.png; }
L(){ for i in $(seq 1 $2); do grep -aq "$1" emu/log.txt && return 0; sleep 1; done; echo "never: $1" >> emu/miss.txt; return 1; }
L "TT ready" 300; shot t01_home
adb shell input tap 37 196; sleep 9; shot t02_frozen
adb shell input swipe 330 160 420 230 900; sleep 3; adb shell input swipe 560 200 640 260 900; sleep 4; shot t03_ring
adb shell input tap 880 402; sleep 9; shot t04_kind
adb shell input tap 420 60; sleep 2; shot t05_chosen
K=$(grep -a "TT btn save" emu/log.txt | tail -1 | grep -o "[0-9]* [0-9]*$"); echo "save at $K" >> emu/start.txt; adb shell input tap $K; sleep 6; shot t06_saved
for k in p0 a1 c3 ball bw gate v_rick cup; do L "TT look $k" 90; sleep 1; shot t10_$k; done
L "TT auto$" 60; for i in $(seq 1 60); do grep -aq "TT auto end" emu/log.txt && break; sleep 10; [ $((i%3)) = 0 ] && shot t20_$i; done
L "TT report" 240; sleep 2; shot t30_report; S=$(grep -a "TT btn send" emu/log.txt | tail -1 | grep -o "[0-9]* [0-9]*$"); adb shell input tap $S; sleep 6; shot t31_share; adb shell input keyevent KEYCODE_BACK; sleep 1
L "TT done" 120
adb exec-out run-as $P sh -c "'cat files/test/JK-Volleyball-Test-Report.pdf'" > emu/report.pdf; ls -la emu/report.pdf
adb shell dumpsys meminfo $P | head -40 > emu/mem.txt || true
# thrown out of memory while it was open: does it say so the next time?
P1=$(adb shell pidof $P); adb shell run-as $P kill -9 $P1; sleep 3; adb logcat -c; adb shell am start -W -n $P/com.godot.game.GodotAppLauncher; sleep 60; adb shell run-as $P cat files/test/errors.json | head -c 3000 > emu/errors.txt
grep -a "TT \|FATAL\|SCRIPT\|ERROR" emu/log.txt | cut -c1-260 | head -120; cat emu/miss.txt 2>/dev/null; true
