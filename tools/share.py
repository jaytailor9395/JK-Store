#!/usr/bin/env python3
"""Bahar se lagi app ka verify, bina internet bhejna, dost se aayi file: asli, nakli, parayi."""
import glob, os, re, subprocess, sys, time
from phone import *


def source(pkg):
    m = re.search(r"installerPackageName=(\S+)", sh(f"dumpsys package {pkg}"))
    return m.group(1) if m else ""


def content(name):
    """Downloads ki file ka content:// pata, jaisa Files app deta hai."""
    sh(f"am broadcast -a android.intent.action.MEDIA_SCANNER_SCAN_FILE -d file:///sdcard/Download/{name}")
    sh("content call --method scan_volume --uri content://media --arg external_primary")
    for _ in range(8):
        for l in sh("content query --uri content://media/external/file --projection _id:_data").splitlines():
            m = re.search(r"_id=(\d+), _data=.*/" + re.escape(name) + "$", l.strip())
            if m:
                return "content://media/external/file/" + m.group(1)
        time.sleep(2)
    bad.append(name + " media me nahi mili")
    return ""


def give(path, name):
    adb("push", path, "/sdcard/Download/" + name)
    u = content(name)
    print("VIEW:", sh(f"am start -a android.intent.action.VIEW -d {u} -t application/vnd.android.package-archive --grant-read-uri-permission -n {PKG}/com.jk.store.LinkActivity").strip())
    time.sleep(7)


fresh()
start()
time.sleep(8)
popup()
# 1. bahar se lagi app
adb("install", "tools/testdata/c2.apk")
app("Namoona C")
shot("s1-bahar")
want("Ye app JK Store se nahi lagi hai", "bahar se lagi app ki patti")
print("PEHLE:", source("com.jk.sample.c"))
find_tap("JK Store se verify karo")
for i in range(12):
    time.sleep(2)
    if i == 0:
        shot("s2-verify")
    if source("com.jk.sample.c") == PKG:
        break
    for t in ("Install", "INSTALL", "Update", "UPDATE", "NEXT"):
        if tap_text(t, dialog=True):
            break
time.sleep(4)
print("BAAD:", source("com.jk.sample.c"))
if source("com.jk.sample.c") != PKG:
    bad.append("verify ke baad bhi JK Store se lagi hui nahi")
shot("s3-verify-baad")
if shows("Ye app JK Store se nahi lagi hai"):
    bad.append("verify ke baad patti nahi hati")
# 2. bhejna
tap_desc("Share")
time.sleep(2)
shot("s4-share")
tap_text("Bina internet bhejo")
time.sleep(2)
shot("s5-kadam")
want("Pehle JK Store bhejo", "pehla kadam")
tap_text("App bhejo")
time.sleep(8)
shot("s6-chooser")
sh("input keyevent 4")
time.sleep(4)
want("✓", "kadam poora ka nishan")
shot("s7-kadam-poora")
app("Namoona A")
tap_desc("Share")
time.sleep(2)
tap_text("Bina internet bhejo")
time.sleep(2)
shot("s8-pehle-install")
# 3. bina internet dost ki file
sh("cmd connectivity airplane-mode enable")
sh("svc wifi disable; svc data disable")
time.sleep(4)
give("tools/testdata/a1.apk", "Namoona-A.apk")
shot("s9-asli")
want("Asli file hai, JK Store se jaanchi hui", "asli file")
tap_text("Install")
wait_for("com.jk.sample.a", 1, "s10-install")
time.sleep(3)
shot("s11-lag-gayi")
if source("com.jk.sample.a") != PKG:
    bad.append("dost wali app JK Store ke naam par nahi lagi: " + source("com.jk.sample.a"))
# 4. nakli: wahi app, kisi aur ki key
tool = sorted(glob.glob(os.environ["ANDROID_HOME"] + "/build-tools/3*/apksigner"))[-1]
subprocess.run("rm -f /tmp/n.p12; keytool -genkeypair -keystore /tmp/n.p12 -storetype PKCS12 -storepass android -alias n -keyalg RSA -keysize 2048 -validity 30 -dname CN=nakli", shell=True, check=True)
subprocess.run([tool, "sign", "--ks", "/tmp/n.p12", "--ks-pass", "pass:android", "--out", "/tmp/nakli.apk", "tools/testdata/b2.apk"], check=True)
give("/tmp/nakli.apk", "nakli.apk")
shot("s12-nakli")
want("Ye asli file nahi hai", "nakli file")
if has("com.jk.sample.b"):
    bad.append("nakli app lag gayi")
# 5. adhoori file
open("/tmp/adhoori.apk", "wb").write(open("tools/testdata/b2.apk", "rb").read()[:3000])
give("/tmp/adhoori.apk", "adhoori.apk")
shot("s13-adhoori")
want("File nahi khuli", "adhoori file")
home()
part("Madad")
find_tap("Dost se aayi app lagao")
time.sleep(2)
shot("s14-khaali")
want("File chuno", "file chunne ka page")
sh("cmd connectivity airplane-mode disable")
sh("svc wifi enable; svc data enable")
# 6. link ki jaanch aur card. Naye Android ka emulator har akshar par 2-3 second leta hai aur adb 90 second me band: wahan chhote link.
NEW = int(sh("getprop ro.build.version.sdk")) >= 31
def link(u, why, ok):
    m = re.search(r'class="android.widget.EditText"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
    if not m:
        bad.append("link ka dabba nahi")
        return
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}; " + ("input keycombination 113 29; input keyevent 67" if NEW else "input keyevent KEYCODE_MOVE_END; input keyevent " + " ".join(["67"] * 110)))
    for i in range(0, len(u), 8 if NEW else 999):  # Android 15 emulator har akshar par 5 second, adb 90 second me band
        sh(f"input text '{u[i:i + (8 if NEW else 999)]}'")
    for _ in range(25):  # emulator dheere type karta hai: poora link aane do
        if u in xml():
            break
        time.sleep(2)
    else:
        bad.append(why + ": link poora type nahi hua")
    time.sleep(1.5)
    want("Ye link JK Store ka hai. Download ke baad file bhi jaancho." if ok else "Ye JK Store ka link nahi hai. Isse app install mat karo.", why)


link("jaytailor9395.github.io" if NEW else "https://github.com/jaytailor9395/JK-Store/releases/download/x/JK-Store.apk", "asli link", True)
shot("s15-link-asli")
link("github.com/x/a.apk" if NEW else "https://github.com/jaytailor9395/JK-Store-x/releases/a.apk", "milta-julta link", False)
shot("s16-link-nakli")
if not NEW:
    link("https://jaytailor9395.github.io.evil.com/a.apk", "nakli website", False)
sh("input keyevent 111")
home()
time.sleep(3)
find_tap("APK check")
time.sleep(2)
want("Tumhari JK app asli hai?", "home ke card se page")
back()
time.sleep(1)
shot("s17-home-card")
tap_text("My apps")
time.sleep(2)
shot("s18-meri-apps")
want("APK check", "My apps ka card")
if os.path.exists("tools/extra.py"):
    exec(open("tools/extra.py").read())
alive()
finish()
