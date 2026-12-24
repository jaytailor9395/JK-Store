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


def tap_text(text, dialog=False):
    """dialog=True: sirf Android ke apne popup me dabao, hamari app me nahi."""
    sh("uiautomator dump /sdcard/u.xml")
    x = sh("cat /sdcard/u.xml")
    if "responding" in x:  # emulator ka launcher kabhi atak jaata hai
        print("ANR POPUP:", re.findall(r'text="([^"]*responding[^"]*)"', x))
        if PKG in x.split("responding")[0][-300:] or "JK Store" in "".join(re.findall(r'text="([^"]*responding)', x)):
            bad.append("hamari app atki")
        sh("am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS")
        m = re.search(r'text="Wait"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', x)
        if m:
            a, b, c, d = map(int, m.groups())
            sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
        time.sleep(3)
        sh("uiautomator dump /sdcard/u.xml")
        x = sh("cat /sdcard/u.xml")
    if dialog and f'package="{PKG}"' in x:
        return False
    m = re.search(r'text="' + re.escape(text) + r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', x)
    if not m:
        print("NAHI MILA:", text)
        return False
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
    return True


dp = 1
bad = []


def size():
    """Abhi ki screen (ghumane ke baad bhi sahi)."""
    m = re.search(r"cur=(\d+)x(\d+)", sh("dumpsys window displays"))
    return int(m.group(1)), int(m.group(2))


sh("settings put global hide_error_dialogs 1")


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
def has(pkg):
    m = re.search(r"versionCode=(\d+)", sh(f"dumpsys package {pkg}"))
    return int(m.group(1)) if m else 0


def wait_for(pkg, v, tag):
    """Android ka apna install popup dabao aur version aane tak ruko."""
    for i in range(15):
        time.sleep(2)
        if i == 1:
            shot(tag)
        if has(pkg) >= v:
            return
        for t in ("Install", "INSTALL", "Update", "UPDATE", "NEXT"):
            if tap_text(t, dialog=True):
                break
    bad.append(f"{pkg} version {v} nahi laga")


adb("install", "tools/testdata/b1.apk")  # purana version: "Update" dikhna chahiye
sh("cmd uimode night yes")
start()
shot("10-dark-home")
sh("cmd uimode night no")
time.sleep(3)
shot("11-home-apps")
rotate(True)
shot("12-home-aada")
rotate(False)
tap_text("Install")
time.sleep(2)
shot("13-allow-screen")
sh("input keyevent 4")
time.sleep(1)
sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
sh("settings put secure install_non_market_apps 1")
time.sleep(1)
tap_text("Install")
wait_for("com.jk.sample.a", 1, "14-installing")
sh("input keyevent 4") if not tap_text("Done") and "packageinstaller" in sh("dumpsys window | grep mCurrentFocus") else None
time.sleep(2)

# app band: notification aani chahiye
sh("input keyevent 3")
time.sleep(2)
sh(f"am kill {PKG}")
sh(f"run-as {PKG} sed -i /seen_com.jk.sample.b/d shared_prefs/jk.xml")
sh(f"cmd jobscheduler run -f {PKG} 1")
time.sleep(8)
if f"pkg={PKG}" not in sh("dumpsys notification --noredact").split("mArchive")[0]:
    bad.append("update ki notification nahi aayi")
sh("cmd statusbar expand-notifications")
time.sleep(2)
shot("15-notification")
if not tap_text("Namoona B ka naya version"):
    start()
time.sleep(4)
shot("16-detail")
tap_text("Update")
wait_for("com.jk.sample.b", 2, "17-updating")
time.sleep(3)
shot("18-updated")
print("INSTALL A:", has("com.jk.sample.a"), "UPDATE B:", has("com.jk.sample.b"))
tap_text("Uninstall")
time.sleep(3)
shot("19-uninstall")
tap_text("OK", dialog=True)
time.sleep(4)
if has("com.jk.sample.b"):
    bad.append("uninstall nahi hua")
shot("20-end")

log = adb("logcat", "-d").stdout.decode(errors="replace")
with open("shots/log.txt", "w") as f:
    f.write("\n".join(l for l in log.splitlines() if "JKStore" in l or "AndroidRuntime" in l or PKG in l))
if "FATAL EXCEPTION" in log:
    bad.append("app crash hui")
    print(log[log.index("FATAL EXCEPTION") - 200:][:4000])
print("GADBAD:" if bad else "SAB THEEK", bad)
sys.exit(bool(bad))
