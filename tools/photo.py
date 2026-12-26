#!/usr/bin/env python3
"""Store ke page ki asli photo: sabko dene wali APK, asli list, aam din ki design. Shots branch test-android15-photo me milti hain."""
import glob, os, subprocess, sys, time
import phone
phone.PKG = "com.jk.store"
from phone import *

PKG = "com.jk.store"
if "again" in sys.argv:
    time.sleep(60)
    adb("wait-for-device")
    adb("uninstall", PKG)
tool = sorted(glob.glob(os.environ["ANDROID_HOME"] + "/build-tools/3*/apksigner"))[-1]
if not os.path.exists("/tmp/t.p12"):
    subprocess.run("keytool -genkeypair -keystore /tmp/t.p12 -storetype PKCS12 -storepass android -alias t -keyalg RSA -keysize 2048 -validity 30 -dname CN=test", shell=True, check=True)
subprocess.run([tool, "sign", "--ks", "/tmp/t.p12", "--ks-pass", "pass:android", "--out", "/tmp/r.apk", "app/build/outputs/apk/release/app-release-unsigned.apk"], check=True)
print(adb("install", "-r", "/tmp/r.apk").stdout.decode())
adb("logcat", "-b", "crash", "-c")
sh("svc wifi enable; cmd wifi connect-network AndroidWifi open")
sh(f"pm grant {PKG} android.permission.POST_NOTIFICATIONS; appops set {PKG} REQUEST_INSTALL_PACKAGES allow; appops set {PKG} GET_USAGE_STATS allow")
time.sleep(20)
sh("settings put global sysui_demo_allowed 1")
D = "am broadcast -a com.android.systemui.demo -e command "
for x in ("enter", "clock -e hhmm 1000", "battery -e level 100 -e plugged false", "network -e wifi show -e level 4 -e fully true -e mobile hide", "notifications -e visible false", "status -e location hide -e bluetooth hide -e volume hide"):
    sh(D + x)
start()
time.sleep(4)
shot("p01-pehli-baar")
tap_text("Continue")
time.sleep(6)
shot("p02-home-fest")
part("Festival")
shot("p03-festival")
find_tap("Tahevar ki design")
time.sleep(5)
sh(f"am force-stop {PKG}")
start()
time.sleep(8)
shot("p10-home")
for i in range(5):
    swipe(.5, .72, .5, .42, 700)
    time.sleep(1.2)
    shot(f"p11-home{i}")


def link(p):
    sh(f"am start -a android.intent.action.VIEW -d 'jkstore://app?id={p}' {PKG}")
    time.sleep(9)


# sab chhoti apps lagao, taaki My apps bhara dikhe
for p in ("com.jk.calculator", "com.jk.ludo", "com.jk.player"):
    link(p)
    shot("p20-" + p.split(".")[-1])
    tap_text("Install")
    for i in range(30):
        time.sleep(2)
        if has(p):
            break
        tap_text("Install", dialog=True)
    time.sleep(2)
    shot("p21-" + p.split(".")[-1])
    back()
link("com.jk.cargame")
shot("p30-car")
swipe(.5, .72, .5, .45, 700)
time.sleep(1)
shot("p31-car")
swipe(.5, .4, .5, .8, 500)
time.sleep(1)
if tap_text("Install"):
    for i in range(5):
        shot(f"p32-download{i}")
    for i in range(80):
        time.sleep(2)
        if "CONFIRM" in sh("dumpsys activity activities | grep -m4 -i resumed") or "packageinstaller" in sh("dumpsys window | grep mCurrentFocus"):
            break
    time.sleep(1)
    shot("p33-popup")
    for i in range(20):
        tap_text("Install", dialog=True)
        time.sleep(3)
        if has("com.jk.cargame"):
            break
    time.sleep(3)
    shot("p34-open")
sh(f"am force-stop {PKG}")
start()
time.sleep(6)
shot("p40-home-installed")
part("Dikhawat")
for k in ("Reels", "Game Zone", "Mood"):
    find_tap(k)
    time.sleep(1)
shot("p40b-home-settings")
sh(f"am force-stop {PKG}")
start()
time.sleep(5)
shot("p40c-home-on")
if tap_text("Reels"):
    time.sleep(7)
    for i in range(4):
        shot(f"p41-reels{i}")
        swipe(.5, .75, .5, .25, 250)
        time.sleep(6)
    sh("input keyevent 4")
    time.sleep(2)
if tap_text("Game Zone"):
    time.sleep(4)
    shot("p42-gamezone")
    sh("input keyevent 4")
    time.sleep(2)
if tap_text("Mood"):
    time.sleep(3)
    shot("p43-mood")
    sh("input keyevent 4")
    time.sleep(2)
tap_text("Category")
time.sleep(3)
shot("p44-category")
tap_text("My apps")
time.sleep(3)
shot("p45-myapps")
tap_text("Settings")
time.sleep(2)
shot("p46-settings")
part("Security aur App Health")
time.sleep(1)
if tap_text("Full System Diagnostic") or find_tap("Full System Diagnostic"):
    time.sleep(45)
shot("p47-security")
back()
part("Dikhawat")
find_tap("Dark")
time.sleep(5)
sh(f"am force-stop {PKG}")
start()
time.sleep(6)
shot("p50-dark")
link("com.jk.ludo")
shot("p51-dark-ludo")
finish()
