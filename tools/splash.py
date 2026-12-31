#!/usr/bin/env python3
"""Naya splash har haal me, aur JK Store ka khud purane version (1.0.5) se naye par jaana."""
import hashlib, json, os, re, subprocess, sys, time
from phone import *

SDK = int(sh("getprop ro.build.version.sdk"))
NEW = "app/build/outputs/apk/debug/app-debug.apk"
CODE = int(re.search(r"versionCode (\d+)", open("app/build.gradle").read()).group(1))
TERMS = "Terms &amp; Conditions"


def film(name, sec, act):
    rec = subprocess.Popen(["adb", "shell", f"screenrecord --time-limit {sec} --bit-rate 12000000 /sdcard/f.mp4"])
    time.sleep(1)
    act()
    rec.wait()
    adb("pull", "/sdcard/f.mp4", f"shots/{name}.mp4")


def launch():
    sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")


def clean():
    sh(f"pm clear {PKG}")
    sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
    sh(f"pm grant {PKG} android.permission.POST_NOTIFICATIONS")
    time.sleep(2)


def until(text, n=12):
    for _ in range(n):
        if f'text="{text}"' in xml():
            return True
        time.sleep(1)
    return False


def straight(why):
    """Continue ke baad seedha home."""
    time.sleep(4)
    tap_text("Allow")
    popup()
    until("My apps") or bad.append(why + ": Continue ke baad home nahi")
    if re.search('text="(Next|Skip|Shuru karo)"', xml()):
        bad.append(why + ": onboarding ya tour dikha")


if "again" in sys.argv:
    time.sleep(60)
    adb("wait-for-device")
    adb("uninstall", PKG)
sh("settings put secure install_non_market_apps 1")

# --- 1. JK Store khud ko update kare: 1.0.5 ka asli code -> naya version, usi key se
old = "/tmp/old"
if not os.path.exists(old):
    subprocess.run("git fetch -q --depth 1 origin tag jk-store-1.0.5 && git worktree add -f /tmp/old jk-store-1.0.5 && cd /tmp/old && gradle :app:assembleDebug --no-daemon -q", shell=True, check=True)
print(adb("install", "-r", old + "/" + NEW).stdout.decode())
adb("logcat", "-G", "16M")
adb("logcat", "-c")
adb("logcat", "-b", "crash", "-c")
sh("svc wifi disable; svc data disable; cmd connectivity airplane-mode enable")  # list badle nahi, file phone me hi hai
sh(f"run-as {PKG} mkdir -p shared_prefs cache/dl files")
sh(f"run-as {PKG} chmod 771 shared_prefs cache files")
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=b'<?xml version="1.0" encoding="utf-8" standalone="yes" ?>\n<map>\n<int name="terms" value="3" />\n<boolean name="tour" value="true" />\n<boolean name="asked" value="true" />\n<string name="name">Jay</string>\n<int name="color" value="2" />\n<string name="test_list">tools/testdata/nahi-hai.json</string>\n</map>\n')
apk = open(NEW, "rb").read()
me = {"package": PKG, "name": "JK Store", "versionCode": CODE, "versionName": "naya", "minSdk": 24, "size": len(apk), "sha256": hashlib.sha256(apk).hexdigest(), "apk": "https://example.invalid/x.apk"}
where = re.search(r'File file\(Context c\).*?"([^"]+)"', open("app/src/main/java/com/jk/store/Catalog.java").read(), re.S).group(1)
adb("shell", f"run-as {PKG} sh -c 'cat > files/{where}'", input=json.dumps({"apps": [me]}).encode())
adb("push", NEW, "/data/local/tmp/n.apk")
sh(f"chmod 644 /data/local/tmp/n.apk; cat /data/local/tmp/n.apk | run-as {PKG} sh -c 'cat > cache/dl/{PKG}-{CODE}.part'")
sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
start()
sh(f"am start -a android.intent.action.VIEW -d 'jkstore://app?id={PKG}' {PKG}")
time.sleep(5)
shot("s01-purana")
tap_text("Update") or bad.append("1.0.5 me JK Store ka Update button nahi")
for i in range(25):
    time.sleep(2)
    if has(PKG) >= CODE:
        break
    if i == 2:
        shot("s02-popup")
    for t in ("Update", "UPDATE", "Install", "INSTALL"):
        if tap_text(t, dialog=True):
            break
print("KHUD UPDATE:", has(PKG))
if has(PKG) != CODE:
    bad.append("JK Store khud update nahi hua")
time.sleep(3)
x = pref("jk")
if ">Jay<" not in x or 'name="color" value="2"' not in x:
    bad.append("update ke baad settings gayi")
sh(f"am force-stop {PKG}")
launch()
until("My apps") or bad.append("update ke baad home nahi")
shot("s04-purana-user-home")
x = xml()
if 'text="Continue"' in x or 'text="Next"' in x:
    bad.append("update ke baad purane user se dobara poocha")

# --- 2. pehli baar, bina internet
clean()
film("pehli", 8, launch)
until("Continue") or bad.append("pehli baar Continue nahi")
shot("s10-pehli")
spot = None
for _ in range(6):
    m = re.search(r'text="Privacy Policy"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
    if m:
        a, b, c, d = map(int, m.groups())
        spot = (a + c) // 2, (b + d) // 2
        break
    time.sleep(1)
print("LINK:", spot)
for t, w in ((TERMS, "Sevaa kya hai"), ("Privacy Policy", "Seedhi baat")):
    tap_text(t) or bad.append(t + " link nahi")
    time.sleep(3)
    want(w, t)
    want("inoxticjaytailor@gmail.com", t + " me sampark")
    shot("s11-" + w.split()[0])
    sh("input keyevent 4")
    time.sleep(2)
    if 'text="Continue"' not in xml():
        bad.append(t + " se wapas aakar splash nahi")
if 'name="terms"' in pref("jk"):
    bad.append("bina Continue terms save")
rotate(True)
until("Continue") or bad.append("ghumane par Continue gaya")
shot("s12-aada")
rotate(False)
until("Continue")
film("aage", 6, lambda: tap_text("Continue"))
if 'name="terms"' not in pref("jk"):
    bad.append("terms save nahi")
straight("pehli baar")
shot("s13-home-bina-internet")

# --- 3. dobara: Continue nahi, 2 second, phir home
sh(f"am force-stop {PKG}")
film("dobara", 7, launch)
until("My apps")
x = xml()
if 'text="Continue"' in x or 'text="My apps"' not in x:
    bad.append("dobara khulne par home nahi")
shot("s20-dobara")
setp("int", "splash_ms", 25000)
launch()
time.sleep(5)
shot("s21a-splash-beech-me")
for _ in range(1):
    tap_text("Privacy Policy") or bad.append("splash par link dikhta nahi")
    time.sleep(2)
    if "InfoActivity" in sh("dumpsys activity activities | grep -m3 -i resumed"):
        time.sleep(3)
        shot("s21-link-beech-me")
        want("Seedhi baat", "splash ka link")
        sh("input keyevent 4")
        time.sleep(3)
        want("Privacy Policy", "link se wapas splash")
        w, h = size()
        sh(f"input tap {w // 2} {h // 2}")  # tap = aage badho
        time.sleep(4)
        want("My apps", "link ke baad home")
        break
else:
    bad.append("splash ke beech link nahi khula")

setp("int", "splash_ms", None)

# --- 4. dark, tahevar, chhota phone, kam animation
sh("cmd uimode night yes")
sh(f"am force-stop {PKG}")
film("dark", 7, launch)
shot("s30-dark")
sh("cmd uimode night no")
setp("int", "theme", 2)  # phone light, app dark
film("app-dark", 6, launch)
setp("int", "theme", None)
clean()
sh("cmd uimode night yes")
launch()
until("Continue")
shot("s31-dark-pehli")
sh("cmd uimode night no")
time.sleep(3)
until("Continue") or bad.append("theme badli to Continue gaya")
sh("wm size 480x800; wm density 240")
clean()
launch()
until("Continue") or bad.append("chhote phone par Continue nahi")
shot("s40-chhota")
sh("wm size 800x480")
time.sleep(4)
shot("s41-chhota-aada")
tap_text("Continue") or bad.append("chhoti aadi screen par Continue nahi dabta")
sh("wm size reset; wm density reset")
time.sleep(3)
clean()
for k in ("window_animation_scale", "transition_animation_scale", "animator_duration_scale"):
    sh(f"settings put global {k} 0")
launch()
until("Continue") or bad.append("bina animation Continue nahi")
shot("s50-bina-animation")
tap_text("Continue")
straight("bina animation")
sh(f"am force-stop {PKG}")
start()
want("My apps", "bina animation dobara")
shot("s51-bina-animation-home")
sh("settings put global animator_duration_scale 1; settings put global window_animation_scale 1; settings put global transition_animation_scale 1")
print("JANK:", " | ".join(re.findall(r"(?:Total frames rendered|Janky frames|90th percentile)[^\n]*", sh(f"dumpsys gfxinfo {PKG}"))[:3]))
sh("cmd connectivity airplane-mode disable; svc wifi enable; svc data enable")

# --- 5. icon: launcher me naya, chune hue icon ko mat badlo
start()
part("Dikhawat")
find_tap("Tiranga")
time.sleep(2)
sh("input keyevent 3")  # app se bahar jaate hi icon badalta hai
time.sleep(10)
adb("install", "-r", NEW)
time.sleep(2)
q = sh(f"cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER {PKG}") if SDK >= 26 else "IconFlag"
if "IconFlag" not in q or "IconRed" in q:
    bad.append("chuna hua icon badal gaya: " + q[:200])

# --- 5b. teen button wala phone: button ki patti alag, uske upar tab bar
if SDK >= 29:
    sh("cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.threebutton")
    time.sleep(4)
    home()
    swipe(.5, .7, .5, .4)
    shot("s55-teen-button")
    tap_text("Settings")
    time.sleep(2)
    shot("s56-teen-button-settings")
    part("Dikhawat")
    shot("s57-teen-button-page")
    sh("cmd uimode night yes")
    time.sleep(4)
    home()
    shot("s58-teen-button-dark")
    sh("cmd uimode night no")
    sh("cmd overlay enable-exclusive --category com.android.internal.systemui.navbar.gestural")
    time.sleep(3)
home()
for k in ("Namaste card", "Reels", "Game Zone", "Mood"):  # Settings se on, home par dikhe
    part("Dikhawat")
    find_tap(k)
    time.sleep(1)
home()
time.sleep(2)
shot("s59-home-sab-on")
want("Mood", "Settings se on")
if not re.search("Namaste|Suprabhat|Shubh|Raat ho gayi", xml()):  # samay ke hisaab se
    bad.append("Namaste card on nahi hua")

# --- 6. baaki JK apps ka kit
kit = f"am start -n {PKG}/com.jk.store.KitActivity"
film("kit-pehli", 6, lambda: sh(kit))
until("Continue") or bad.append("kit: Continue nahi")
shot("s60-kit")
tap_text("Privacy Policy")
time.sleep(3)
want("Seedhi baat", "kit ka link")
sh("input keyevent 4")
time.sleep(2)
film("kit-aage", 5, lambda: tap_text("Continue") or bad.append("kit: wapas aakar Continue nahi"))
want("KIT HOME", "kit ke baad home")
if 'text="Continue"' in xml():
    bad.append("kit: splash hata nahi")
sh(f"am force-stop {PKG}")
film("kit-dobara", 6, lambda: sh(kit))
if 'text="Continue"' in xml() or "KIT HOME" not in xml():
    bad.append("kit: dobara theek nahi")
finish()
