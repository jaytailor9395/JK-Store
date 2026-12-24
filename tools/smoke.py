#!/usr/bin/env python3
"""Emulator par pehla flow: splash, onboarding, terms, home, tour, dobara khulna. Crash ho to fail."""
import os, re, subprocess, sys, time

PKG = "com.jk.store"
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


w, h = map(int, re.findall(r"(\d+)x(\d+)", sh("wm size"))[-1])
dp = int(re.findall(r"(\d+)", sh("wm density"))[-1]) / 160
print("screen", w, h, dp)
print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
adb("logcat", "-c")
bad = []

rec = subprocess.Popen(["adb", "shell", "screenrecord --time-limit 40 --bit-rate 8000000 /sdcard/r.mp4"])
time.sleep(1)
sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
time.sleep(4)
shot("1-page1")
for i in (2, 3, 4):
    sh(f"input tap {int(w - 82 * dp)} {int(h - 86 * dp)}")
    time.sleep(2.2)
    shot(f"{i}-page{i}")
sh(f"input tap {w // 2} {int(h - 86 * dp)}")  # bina tick: aage nahi jaana chahiye
time.sleep(1)
if "terms" in sh(f"run-as {PKG} cat shared_prefs/jk.xml"):
    bad.append("bina tick ke terms paas ho gaye")
sh(f"input tap {int(60 * dp)} {int(h - 154 * dp)}")
time.sleep(.6)
shot("5-ticked")
sh(f"input tap {w // 2} {int(h - 86 * dp)}")
time.sleep(4.5)
shot("6-tour")
for i in range(6):
    if not (tap_text("Next") or tap_text("Done")):
        break
    time.sleep(1.2)
    shot(f"7-tour{i}")
time.sleep(1.5)
shot("8-after-tour")
tap_text("Allow")
time.sleep(1)
shot("9-home")
tap_text("My apps")
time.sleep(1)
shot("10-my-apps")
rec.wait()
adb("pull", "/sdcard/r.mp4", "shots/first.mp4")

prefs = sh(f"run-as {PKG} cat shared_prefs/jk.xml")
print(prefs)
for k in ('name="terms"', 'name="tour"'):
    if k not in prefs:
        bad.append(f"{k} save nahi hua")
if PKG not in sh(f"dumpsys jobscheduler {PKG}"):
    bad.append("background job nahi laga")
sh(f"am force-stop {PKG}")
rec = subprocess.Popen(["adb", "shell", "screenrecord --time-limit 6 --bit-rate 8000000 /sdcard/r2.mp4"])
time.sleep(1)
sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
time.sleep(4)
shot("11-second-open")
rec.wait()
adb("pull", "/sdcard/r2.mp4", "shots/second.mp4")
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
