#!/usr/bin/env python3
"""Sabko dene wali APK, asli store ki list ke saath: pehli baar khulna, asli app ka page, testing ke hisse gayab, asli install."""
import glob, os, re, subprocess, sys, time
import phone
phone.PKG = "com.jk.store"
from phone import *

PKG = "com.jk.store"
SDK = int(sh("getprop ro.build.version.sdk"))
GAME = "com.jk.cargame"
if "again" in sys.argv:
    time.sleep(60)
    adb("wait-for-device")
    adb("uninstall", PKG)
tool = sorted(glob.glob(os.environ["ANDROID_HOME"] + "/build-tools/3*/apksigner"))[-1]
if not os.path.exists("/tmp/t.p12"):  # sirf is test ki phenkne wali key
    subprocess.run("keytool -genkeypair -keystore /tmp/t.p12 -storetype PKCS12 -storepass android -alias t -keyalg RSA -keysize 2048 -validity 30 -dname CN=test", shell=True, check=True)
subprocess.run([tool, "sign", "--ks", "/tmp/t.p12", "--ks-pass", "pass:android", "--out", "/tmp/r.apk", "app/build/outputs/apk/release/app-release-unsigned.apk"], check=True)
print(adb("install", "-r", "/tmp/r.apk").stdout.decode())
adb("logcat", "-G", "16M")
adb("logcat", "-c")
adb("logcat", "-b", "crash", "-c")
time.sleep(20)
start()
for i in range(4):
    shot(f"01-welcome{i}")
    if i < 3:
        tap_text("Next")
        time.sleep(2.2)
tap_text("Maine terms padh liye, main sehmat hoon")
time.sleep(.6)
tap_text("Agree and continue")
time.sleep(5)
for i in range(9):
    if not (tap_text("Next") or tap_text("Done")):
        break
    time.sleep(1.5)
tap_text("Allow")
time.sleep(5)
shot("02-home")
x = xml()
if "JK Car Game" not in x:
    bad.append("asli app home par nahi")
for t in ("Namoona", "Test ke liye"):
    if t in x:
        bad.append("namoona cheez dikhi: " + t)
swipe(.5, .7, .5, .35)
shot("03-home")
tap_text("Category")
time.sleep(2)
shot("04-category")
tap_text("Settings")
time.sleep(1.5)
shot("05-settings")
seen = xml()
swipe(.5, .8, .5, .3)
seen += xml()
if 'text="App test"' in seen:
    bad.append("App test release me dikha")
swipe(.5, .3, .5, .9)
part("Festival")
shot("06-festival")
if shows("Testing") or shows("Tareekh daal kar dekho"):
    bad.append("Festival testing release me dikhi")
back()
part("Jaankari")
page_ok = find_tap("Kya naya hai")
time.sleep(2)
want("Version 1.0.0", "kya naya hai")
back()
back()
part("Security aur App Health")
find_tap("Quick Security Scan")
time.sleep(20)
shot("07-scan")
x = xml()
for _ in range(6):
    swipe(.5, .75, .5, .35)
    x += xml()
if "sign:FAIL" not in x:
    bad.append("test key se bani APK ko nakli nahi pehchana")
print("SCAN:", re.findall(r'content-desc="(\w+:[A-Z ]+)"', x))
back()
back()
tap_text("Search")
time.sleep(1.5)
sh("input text Car")
time.sleep(1)
sh("input keyevent 111")
time.sleep(1.5)
shot("08-search")
m = re.findall(r'text="JK Car Game"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
if m:
    a, b, c, d = map(int, m[-1])
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
    time.sleep(6)
    shot("09-game")
    x = xml()
    swipe(.5, .75, .5, .35)
    shot("10-game")
    swipe(.5, .75, .5, .35)
    shot("11-game")
    swipe(.5, .3, .5, .9)
    swipe(.5, .3, .5, .9)
    if 'text="Install"' in x:  # is emulator par chal sakti ho to asli 100 MB ka poora safar
        sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
        sh("settings put secure install_non_market_apps 1")
        tap_text("Install")
        time.sleep(2)
        shot("12-download")
        for i in range(60):
            time.sleep(3)
            if has(GAME) >= 1:
                break
            if i > 3:
                tap_text("Install", dialog=True) or tap_text("INSTALL", dialog=True)
        time.sleep(4)
        shot("13-installed")
        print("GAME:", has(GAME))
        if not has(GAME):
            bad.append("asli game install nahi hui")
    else:
        print("Is emulator par game nahi chalti:", "Not supported" in x)
else:
    bad.append("asli app search me nahi")
finish()
