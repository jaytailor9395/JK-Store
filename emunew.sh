#!/bin/bash
# The new parts on a real Android: patch, clan, friends, notifications while the game is closed, the card in JK Store
mkdir -p emu; P=com.jk.volleyball.test; (cd srv && exec python3 -m http.server 8123 > ../emu/http.txt 2>&1) & echo $! > srv.pid
adb shell settings put secure immersive_mode_confirmations confirmed; adb shell settings put global hide_error_dialogs 1; adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0
adb shell wm size 432x960; adb shell wm density 165; sleep 25; adb install -r jkvb_x86.apk | tee emu/install.txt; adb shell pm grant $P android.permission.POST_NOTIFICATIONS
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V Godot:V GodotActivity:V AndroidRuntime:E DEBUG:F libc:F JobScheduler:W '*:S' > emu/log.txt 2>&1 &
S="adb shell am start -W -n $P/com.godot.game.GodotAppLauncher"; $S | tee emu/start.txt || true; sleep 12; adb shell pidof $P || { sleep 15; $S; }
shot(){ adb exec-out screencap -p > emu/$1.png; }
L(){ for i in $(seq 1 $2); do grep -aq "$1" emu/log.txt && return 0; sleep 1; done; echo "never: $1" | tee -a emu/new.txt; return 1; }
J(){ for i in $(seq 1 60); do [ "$(grep -ac JKMAIL emu/log.txt)" -gt $N ] && break; sleep 1; done; sleep 2; grep -a JKMAIL emu/log.txt | tail -1 | cut -c1-300 >> emu/new.txt; }
notes(){ echo "== $1" >> emu/new.txt; adb shell dumpsys notification --noredact | grep -a -A70 "pkg=$P" | grep -a "android.title\|android.text\|postTime" | head -14 >> emu/new.txt; }
L "TOUR SOC" 150 || { shot stuck; adb logcat -d -b all | grep -a -i "godot\|volleyball\|AndroidRuntime" | tail -300 > emu/full.txt; cat emu/new.txt; grep -a "TOUR\|JKPATCH\|FATAL\|SCRIPT\|ERROR" emu/log.txt | head -40; exit 0; }; F=$(grep -a "TOUR SOC" emu/log.txt | head -1 | sed 's/.*SOC \([A-Z0-9]*\) \([A-Z0-9]*\).*/\1 \2/'); echo "codes $F" >> emu/new.txt; rm -f /tmp/go; (timeout 430 godot --headless --path game -s tools/ci_soc.gd -- $F > emu/friend.txt 2>&1 &)
for k in clan friends world games history; do L "SHOT $k" 200 && shot n_$k || { shot n_no_$k; break; }; done; L NEWDONE 60; shot n_home
adb shell dumpsys jobscheduler | grep -a "$P" | head -8 >> emu/new.txt
# the game goes to the background; the friend writes; the check is run now instead of in 15 minutes
adb shell input keyevent KEYCODE_HOME; sleep 5; touch /tmp/go; sleep 14; N=$(grep -ac JKMAIL emu/log.txt); adb shell cmd jobscheduler run -f $P 71 >> emu/new.txt 2>&1; J 1; notes "in the background"; adb shell cmd statusbar expand-notifications; sleep 3; shot n_note1; adb shell cmd statusbar collapse
adb shell am kill $P; sleep 3; echo "after kill, pid: $(adb shell pidof $P)" >> emu/new.txt; touch /tmp/go; sleep 14; N=$(grep -ac JKMAIL emu/log.txt); adb shell cmd jobscheduler run -f $P 71 >> emu/new.txt 2>&1; J 2; notes "game closed"; echo "pid of the check: $(adb shell pidof $P)" >> emu/new.txt; adb shell cmd statusbar expand-notifications; sleep 3; shot n_note2; adb shell cmd statusbar collapse
# a clan link from another app
adb shell am start -W -a android.intent.action.VIEW -d "jkvb://clan/ABCDEFGHJK" >> emu/new.txt 2>&1; sleep 40; shot n_link
adb shell am force-stop $P; $S; sleep 25; grep -a "JKPATCH" emu/log.txt | cut -c1-160 >> emu/new.txt; adb shell am force-stop $P
# JK Store shows the game's card
if [ -f store/app/build/outputs/apk/debug/app-debug.apk ]; then adb shell settings put system user_rotation 0; adb shell wm size reset; adb shell wm density reset; adb install -r store/app/build/outputs/apk/debug/app-debug.apk; (cd store && timeout 420 python3 tools/gamecard.py > ../emu/store.txt 2>&1); cp store/shots/*.png emu/ 2>/dev/null; tail -25 emu/store.txt; fi
kill $(cat srv.pid); pkill -f ci_soc.gd; pkill -f "adb logcat -v time"; cat emu/new.txt emu/friend.txt; grep -a "TOUR\|JKPATCH\|FATAL\|SCRIPT\|ERROR" emu/log.txt | cut -c1-260 | head -60; true
