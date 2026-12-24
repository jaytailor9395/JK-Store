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


dp = 1


def size():
    """Abhi ki screen (ghumane ke baad bhi sahi)."""
    m = re.search(r"cur=(\d+)x(\d+)", sh("dumpsys window displays"))
    return int(m.group(1)), int(m.group(2))


def start():
    sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(5)


def margin(w):
    return max(24 * dp, (w - 640 * dp) / 2)


def onboarding(tag):
    w, h = size()
    m = margin(w)
    for i in range(1, 5):
        shot(f"{tag}-page{i}")
        if i < 4:
            sh(f"input tap {int(w - m - 58 * dp)} {int(h - 86 * dp)}")
            time.sleep(2.2)


dp = int(re.findall(r"(\d+)", sh("wm density"))[-1]) / 160
print("screen", size(), "dp", dp)
print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
adb("logcat", "-c")
bad = []
sh("settings put system accelerometer_rotation 0")

start()
onboarding("1")
# ghuma kar: isi jagah se chalna chahiye
sh("settings put system user_rotation 1")
time.sleep(3)
shot("2-rotated-terms")
sh(f"pm clear {PKG}")
start()
onboarding("3-rotated")
sh("settings put system user_rotation 0")
time.sleep(3)

w, h = size()
sh(f"input tap {w // 2} {int(h - 86 * dp)}")  # bina tick: aage nahi jaana chahiye
time.sleep(1)
if "terms" in sh(f"run-as {PKG} cat shared_prefs/jk.xml"):
    bad.append("bina tick ke terms paas ho gaye")
sh(f"input tap {int(margin(w) + 36 * dp)} {int(h - 154 * dp)}")
time.sleep(.6)
shot("4-ticked")
sh(f"input tap {w // 2} {int(h - 86 * dp)}")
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
sh("settings put system user_rotation 1")
time.sleep(3)
shot("8-rotated-home")
sh("settings put system user_rotation 0")

prefs = sh(f"run-as {PKG} cat shared_prefs/jk.xml")
for k in ('name="terms"', 'name="tour"'):
    if k not in prefs:
        bad.append(f"{k} save nahi hua")
if PKG not in sh("dumpsys jobscheduler"):
    bad.append("background job nahi laga")
sh(f"am force-stop {PKG}")
start()
shot("9-second-open")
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
