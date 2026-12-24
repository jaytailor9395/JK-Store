#!/usr/bin/env python3
"""Emulator par pehla flow: splash, onboarding, terms, home, tour, dobara khulna. Crash ho to fail."""
import os, re, subprocess, sys, time

PKG = "com.jk.store.test"
os.makedirs("shots", exist_ok=True)


def adb(*a, **k):
    return subprocess.run(["adb", *a], capture_output=True, **k)


def sh(cmd):
    return adb("shell", cmd).stdout.decode(errors="replace")


def shot(name):
    with open(f"shots/{name}.png", "wb") as f:
        f.write(adb("exec-out", "screencap", "-p").stdout)


def tap_text(text):
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    m = re.search(r'text="' + re.escape(text) + r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', x)
    if not m:
        print("NAHI MILA:", text)
        return False
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
    return True


dp = 1


def size():
    """Abhi ki screen (ghumane ke baad bhi sahi)."""
    m = re.search(r"cur=(\d+)x(\d+)", sh("dumpsys window displays"))
    return int(m.group(1)), int(m.group(2))


def start():
    sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(5)


def rotate(on):
    """Screen ko aada/seedha karo (har Android par chalta hai)."""
    sh(f"wm size {H}x{W}" if on else "wm size reset")
    time.sleep(4)


def onboarding(tag):
    for i in range(1, 5):
        shot(f"{tag}-page{i}")
        if i < 4:
            tap_text("Next")
            time.sleep(2.2)


dp = int(re.findall(r"(\d+)", sh("wm density"))[-1]) / 160
W, H = map(int, re.findall(r"(\d+)x(\d+)", sh("wm size"))[-1])
print("screen", W, H, "dp", dp)
print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
adb("logcat", "-c")
bad = []

start()
onboarding("1")
# ghuma kar: isi jagah se chalna chahiye
rotate(True)
shot("2-rotated-terms")
sh(f"pm clear {PKG}")
time.sleep(4)
start()
onboarding("3-rotated")
rotate(False)

tap_text("Agree and continue")  # bina tick: aage nahi jaana chahiye
time.sleep(1)
if "terms" in sh(f"run-as {PKG} cat shared_prefs/jk.xml"):
    bad.append("bina tick ke terms paas ho gaye")
tap_text("Maine terms padh liye, main sehmat hoon")
time.sleep(.6)
shot("4-ticked")
tap_text("Agree and continue")
time.sleep(5)
for i in range(6):
    shot(f"5-tour{i}")
    if not (tap_text("Next") or tap_text("Done")):
        break
    time.sleep(1.5)
tap_text("Allow")
time.sleep(1)
shot("6-home")
tap_text("My apps")
time.sleep(1)
shot("7-my-apps")
rotate(True)
shot("8-rotated-home")
rotate(False)

prefs = sh(f"run-as {PKG} cat shared_prefs/jk.xml")
for k in ('name="terms"', 'name="tour"'):
    if k not in prefs:
        bad.append(f"{k} save nahi hua")
if PKG not in sh("dumpsys jobscheduler"):
    bad.append("background job nahi laga")
sh(f"am force-stop {PKG}")
start()
shot("9-second-open")
# store ki asli app (signed release) install karke dekho
if tap_text("Install"):
    time.sleep(2)
    shot("10-allow-screen")
    sh("input keyevent 4")
    sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
    sh("settings put secure install_non_market_apps 1")
    time.sleep(2)
    if "com.jk.store\n" not in sh("pm list packages com.jk.store").replace("\r", "") + "\n":
        tap_text("Install")
    for i in range(15):
        time.sleep(2)
        if i in (0, 2):
            shot(f"11-installing{i}")
        tap_text("Install") or tap_text("INSTALL") or tap_text("Next") or tap_text("NEXT")
        if re.search(r"package:com\.jk\.store\s*$", sh("pm list packages com.jk.store"), re.M):
            break
    else:
        bad.append("store se install nahi hua")
    time.sleep(3)
    shot("12-installed")
    print("INSTALL:", re.findall(r"versionName=\S+|installerPackageName=\S+", sh("dumpsys package com.jk.store")))
else:
    print("INSTALL test nahi hua: store khali hai")
sh(f"cmd jobscheduler run -f {PKG} 1")
time.sleep(4)

log = adb("logcat", "-d").stdout.decode(errors="replace")
with open("shots/log.txt", "w") as f:
    f.write("\n".join(l for l in log.splitlines() if "JKStore" in l or "AndroidRuntime" in l or PKG in l))
if "FATAL EXCEPTION" in log:
    bad.append("app crash hui")
    print(log[log.index("FATAL EXCEPTION") - 200:][:4000])
print("GADBAD:" if bad else "SAB THEEK", bad)
sys.exit(bool(bad))
