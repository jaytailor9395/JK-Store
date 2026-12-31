#!/bin/bash
# 0.7.0 on a real Android: the whole match filmed from the opening picture to the closing card, replay films in HD and Full HD, the camera button, the bottle
mkdir -p emu srv; printf ${1:-rec} > srv/tour.txt; P=com.jk.volleyball.test; (cd srv && exec python3 -m http.server 8123 > ../emu/http.txt 2>&1) & echo $! > srv.pid
adb shell settings put secure immersive_mode_confirmations confirmed; adb shell settings put global hide_error_dialogs 1; adb shell settings put system user_rotation 1; adb shell settings put system accelerometer_rotation 0
adb shell wm size 540x1200; adb shell wm density 210; sleep 25; adb install -r jkvb_x86.apk | tee emu/install.txt; adb shell pm grant $P android.permission.POST_NOTIFICATIONS; adb shell pm grant $P android.permission.RECORD_AUDIO
adb logcat -G 16M; adb logcat -c; adb logcat -v time godot:V Godot:V GodotActivity:V AndroidRuntime:E DEBUG:F libc:F ACodec:V MediaCodec:V OMXNodeInstance:V SoftAVCEnc:V C2SoftAvcEnc:V CCodec:V GraphicBufferSource:V MPEG4Writer:I MediaMuxer:V BufferQueueProducer:E OMXMaster:V SoftwareRenderer:V '*:S' > emu/log.txt 2>&1 &
S="adb shell am start -W -n $P/com.godot.game.GodotAppLauncher"; $S | tee emu/start.txt || true
for i in 1 2 3; do sleep 12; adb shell pidof $P > /dev/null && break; echo "closed by a screen change, started again" >> emu/start.txt; $S >> emu/start.txt; done
shot(){ adb exec-out screencap -p > emu/$1.png; }
L(){ for i in $(seq 1 $2); do grep -aq "$1" emu/log.txt && return 0; sleep 1; done; echo "never: $1" | tee -a emu/new.txt; return 1; }
for i in 1 2 3 4 5 6; do sleep 4; shot a_open$i; done
L "TOUR HOME" 200; sleep 4; shot b_home
touch emu/x; [ "${1:-rec}" = diag ] || for k in open gate play photo result end film_wide film_tall; do L "SHOT $k" 420 && shot c_$k || shot c_no_$k; done; L "TOUR RECDONE" 300; shot c_end
adb root; sleep 3; adb pull /data/data/$P/files/share/ emu/share 2>&1 | tail -1; ls -la emu/share; cp emu/share/*.mp4 emu/ 2>/dev/null; adb shell content query --uri content://media/external/video/media --projection _display_name:relative_path:duration > emu/gallery.txt; cat emu/gallery.txt
adb shell dumpsys meminfo $P | head -30 > emu/mem.txt; kill $(cat srv.pid); pkill -f "adb logcat -v time"; grep -a "TOUR\|REC\|film\|JKPATCH\|FATAL\|SCRIPT\|ERROR" emu/log.txt | cut -c1-260 | head -90; true
