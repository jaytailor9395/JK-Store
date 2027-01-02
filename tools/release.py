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
sh("svc wifi enable; cmd wifi connect-network AndroidWifi open")
time.sleep(20)
start()
shot("01-splash")
tap_text("Continue") or bad.append("Continue nahi mila")
time.sleep(3)
time.sleep(1)
allow()
time.sleep(5)
shot("02-home")
x = xml()
for t in ("Next", "Skip", "Shuru karo", "Reels", "Game Zone", "Mood"):
    if f'text="{t}"' in x:
        bad.append("home par nahi hona chahiye: " + t)
for t in ("Namoona", "Test ke liye"):
    if t in x:
        bad.append("namoona cheez dikhi: " + t)
swipe(.5, .7, .5, .35)
shot("03-home")
x += xml()
for _ in range(4):  # upar tahevar ka banner aur JK Store khud, car game thoda neeche
    if "JK Car Game" in x:
        break
    swipe(.5, .7, .5, .4)
    x += xml()
else:
    bad.append("asli app home par nahi")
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
want("Version " + re.search(r'versionName "([^"]+)"', open("app/build.gradle").read()).group(1), "kya naya hai")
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
def popups():
    # Android 15 ek hi popup ke liye andar se doosri line bhi likhta hai (InstallStart -> PackageInstallerActivity): wo nahi ginni
    return len(re.findall(r"START u0 [^\n]*CONFIRM_(?:INSTALL|PERMISSIONS)(?![^\n]*/com.android.packageinstaller.PackageInstallerActivity)", sh("logcat -d -s ActivityTaskManager:I ActivityManager:I")))
# do app ek saath: do hi popup, ek ke baad ek, aur jaldi Install dabane par bhi dobara nahi
sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
sh("settings put secure install_non_market_apps 1")
adb("logcat", "-c")
sh(f"am start -a android.intent.action.VIEW -d 'jkstore://app?pack=com.jk.calculator,com.jk.ludo' {PKG}")
time.sleep(6)
shot("13b-pack")
tap_text("Sab install karo") or bad.append("Sab install karo nahi")
two = ("com.jk.calculator", "com.jk.ludo")
for i in range(40):
    time.sleep(1)
    x = xml()
    if "parsing the package" in x or "parse" in x.lower():
        bad.append("parse package ki gadbad dikhi")
        shot("13c-parse")
        break
    if all(has(p) for p in two):
        break
    tap_text("Install", dialog=True) or tap_text("INSTALL", dialog=True)
time.sleep(6)
shot("13d-pack-baad")
print("DO APP:", [has(p) for p in two], "POPUP:", popups())
if not all(has(p) for p in two):
    bad.append("dono app nahi lagi")
if popups() != 2:
    bad.append(f"2 app par {popups()} popup")
start()
time.sleep(2)
back()
start()
time.sleep(3)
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
    time.sleep(6)
    shot("09b-trailer")
    print("TRAILER:", re.findall(r'content-desc="(Trailer [^"]*|Phir se[^"]*)"', xml()))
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
        def button(what):
            m = re.search(r'content-desc="' + what + r' · (\d+)%"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
            if m:
                n, a, b, c, d = map(int, m.groups())
                sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
                return n
        tap_text("Install")
        at = button("Roko")  # 4 raaston wala download: roko, thodi der baad wahin se aage
        shot("12-download")
        if at is not None:
            time.sleep(4)
            y = button("Aage badhao")
            print("ROKA:", at, "AAGE:", y)
            if y is None and "Aage badhao" not in xml() and at < 60:
                bad.append("rok kar aage nahi badha")
        else:
            print("ROKA: download itni jaldi hua ki rokne ka mauka nahi mila")
        time.sleep(2)
        sh("input keyevent 3")  # app se bahar: download chalta rahe, upar dikhe, aur ho jaane par install poochhe
        time.sleep(4)
        sh("cmd statusbar expand-notifications")
        time.sleep(2)
        shot("12b-notification")
        if not re.search("JK Car Game download ho (rahi hai|gayi)", sh("dumpsys notification --noredact").split("mArchive")[0]):  # ek hi baar padho: beech me badal sakti hai
            bad.append("chalte download ki notification nahi")
        sh("cmd statusbar collapse")
        for i in range(60):
            if "JK Car Game download ho gayi" in sh("dumpsys notification --noredact"):
                break
            time.sleep(3)
        else:
            bad.append("app se bahar download poora nahi hua")
        sh("cmd statusbar expand-notifications")
        time.sleep(2)
        shot("12c-ho-gayi")
        sh("cmd statusbar collapse")
        time.sleep(1)
        start()
        shot("12d-wapas")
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
        print("KUL POPUP:", popups())
        if popups() != 3:
            bad.append(f"3 app par {popups()} popup")
        # purana 1.0.0 lagao: Update dikhta rahe, aur Wi-Fi par naya khud aa jaaye
        find_tap("Version history")
        time.sleep(3)
        shot("14-versions")
        find_tap("Version 1.0.0")
        time.sleep(1.5)
        find_tap("Ye version lagao")
        time.sleep(1.5)
        tap_text("DATA MITAO AUR LAGAO") or tap_text("Data mitao aur lagao") or bad.append("purane version ka sawal nahi")
        for i in range(60):
            time.sleep(3)
            if has(GAME) == 0 or tap_text("OK", dialog=True):
                break
        for i in range(20):
            time.sleep(3)
            if has(GAME) == 1:
                break
            tap_text("Install", dialog=True)
        print("PURANA:", has(GAME))
        if has(GAME) != 1:
            bad.append("1.0.0 nahi laga")
        time.sleep(3)
        shot("15-versions")
        sh("input keyevent 4")
        time.sleep(3)
        for _ in range(3):
            swipe(.5, .3, .5, .85)
        shot("16-purane-ke-baad")
        want("Update", "1.0.0 ke baad")
        x = sh(f"dumpsys package {PKG}")
        for t in ("UPDATE_PACKAGES_WITHOUT_USER_ACTION", "QUERY_ALL_PACKAGES"):
            if t in x:
                bad.append("permission abhi bhi hai: " + t)
        home()
        tap_text("Settings")
        time.sleep(1.5)
        tap_text("Auto download") or bad.append("Auto download ka button nahi")  # shuru me band: user khud on kare
        time.sleep(1)
        shot("16b-auto-download")
        sh(f"am force-stop {PKG}")
        sh("svc wifi enable; cmd wifi connect-network AndroidWifi open; svc data disable")  # emulator 3G par hota hai; ye kaam sirf Wi-Fi par chalta hai
        for i in range(20):
            time.sleep(3)
            if "bytes from" in sh("ping -c1 -W2 github.com"):
                break
        start()
        time.sleep(8)
        sh("input keyevent 3")
        time.sleep(3)
        print("WIFI:", sh(f"cmd jobscheduler run -f {PKG} 3").strip())
        for i in range(60):
            time.sleep(3)
            if "JK Car Game download ho gayi" in sh("dumpsys notification --noredact").split("mArchive")[0]:
                break
        else:
            bad.append("Wi-Fi par naya version nahi aaya")
        if has(GAME) != 1:
            bad.append("khud chuna 1.0.0 apne aap badal gaya")
        sh("cmd statusbar expand-notifications")
        time.sleep(2)
        shot("17-wifi")
        sh("cmd statusbar collapse")
        start()
        shot("17b-update")
        tap_text("Update")
        for i in range(30):
            time.sleep(3)
            if has(GAME) > 1:
                break
            tap_text("Update", dialog=True) or tap_text("Install", dialog=True)
        print("WAPAS NAYA:", has(GAME))
        shot("18-wapas-naya")
        if has(GAME) < 2:
            bad.append("Update se naya nahi laga")
    else:
        print("Is emulator par game nahi chalti:", "Not supported" in x)
else:
    bad.append("asli app search me nahi")
finish()
