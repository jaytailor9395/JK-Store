#!/bin/bash
# Does the game stay open the very first time? Right after boot, again after a fresh install, turned sideways, with a new font size and dark mode
mkdir -p emu; P=com.jk.volleyball.test; O=emu/start.txt; : > $O
adb shell settings put global hide_error_dialogs 1; adb shell settings put secure immersive_mode_confirmations confirmed
adb logcat -G 16M; adb logcat -c; adb logcat -v time > emu/full.txt &
go(){ adb shell am start -W -n $P/com.godot.game.GodotAppLauncher | grep -a "Launch\|Wait"; sleep ${2:-14}; echo "$1: $(adb shell pidof $P || echo CLOSED)" | tee -a $O; }
adb install -r jkvb_x86.apk; go "1 straight after boot, just installed"
adb shell am force-stop $P; go "2 second start"
adb shell pm clear $P; go "3 data cleared"
adb uninstall $P; adb install jkvb_x86.apk; go "4 installed again"
adb shell am force-stop $P; adb uninstall $P; adb shell wm size 432x960; adb shell wm density 165; sleep 3; adb install jkvb_x86.apk; go "5 screen size just changed"
adb uninstall $P; sleep 20; adb install jkvb_x86.apk; go "6 screen size settled"
sleep 10; adb shell settings put system font_scale 1.3; sleep 6; echo "7 bigger letters while open: $(adb shell pidof $P || echo CLOSED)" | tee -a $O
adb shell cmd uimode night yes; sleep 6; echo "8 dark mode while open: $(adb shell pidof $P || echo CLOSED)" | tee -a $O
adb shell am force-stop $P; adb shell am start -n $P/com.godot.game.GodotAppLauncher > /dev/null; sleep 2; adb shell "settings put secure theme_customization_overlay_packages '{\"android.theme.customization.system_palette\":\"FF5722\",\"android.theme.customization.accent_color\":\"FF5722\",\"android.theme.customization.color_source\":\"preset\"}'"; sleep 22; echo "9 theme colour changed two seconds after the start: $(adb shell pidof $P || echo CLOSED)" | tee -a $O; adb exec-out screencap -p > emu/02.png
adb shell settings put system font_scale 1.0; adb exec-out screencap -p > emu/01.png
grep -a "JKLIFE\|GodotActivity\|ActivityTaskManager\|relaunch\|onfig.*hang" emu/full.txt | cut -c1-700 > emu/log.txt; rm -f emu/full.txt; cat $O
