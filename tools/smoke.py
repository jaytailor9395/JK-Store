#!/usr/bin/env python3
"""Emulator par pehla flow: splash, onboarding, terms, home, tour, dobara khulna. Crash ho to fail."""
import os, re, subprocess, sys, time

PKG = "com.jk.store.test"
os.makedirs("shots", exist_ok=True)


def adb(*a, **k):
    try:
        return subprocess.run(["adb", *a], capture_output=True, timeout=90, **k)
    except subprocess.TimeoutExpired:  # emulator kabhi jawab nahi deta; poora test na atke
        print("ADB ATKA:", a, flush=True)
        return subprocess.CompletedProcess(a, 1, b"", b"")


def sh(cmd):
    return adb("shell", cmd).stdout.decode(errors="replace")


def shot(name):
    with open(f"shots/{name}.png", "wb") as f:
        f.write(adb("exec-out", "screencap", "-p").stdout)


def alive():
    """App crash hui to wahin ruko, wajah chhapo."""
    log = adb("logcat", "-d", "-b", "crash").stdout.decode(errors="replace")
    if "system_server" in log or "DeadSystemException" in log:  # emulator khud gira, hamari app nahi: ek baar aur
        print("EMULATOR KA SYSTEM GIRA, dobara", flush=True)
        open("shots/retry", "w").close()
        sys.exit(3)
    if "FATAL EXCEPTION" in log and PKG in log:
        print("CRASH:", log[-5000:], flush=True)
        with open("shots/crash.txt", "w") as f:
            f.write(log)
        sys.exit(1)


def tap_text(text, dialog=False, above=None):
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
        print("NAHI MILA:", text, flush=True)
        alive()
        return False
    a, b, c, d = map(int, m.groups())
    print("DABAYA:" if d > b and (not above or (b + d) // 2 <= above) else "NEECHE:", text, (a, b, c, d), flush=True)
    if c <= a or d <= b or above and (b + d) // 2 > above:  # nav bar ke neeche chhupa hai, pehle scroll karo
        return False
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
    time.sleep(6)
    popup()


popped = [0]


def popup():
    """Broadcast ka khaas popup: sirf ek baar aana chahiye."""
    if "Badi khabar" in (sh("uiautomator dump /sdcard/u.xml") and sh("cat /sdcard/u.xml")):
        popped[0] += 1
        shot(f"80-popup-{popped[0]}")
        tap_text("Theek hai")
        time.sleep(1)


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
if "again" in sys.argv:
    time.sleep(60)
    adb("wait-for-device")
    for x in (PKG, "com.jk.sample.a", "com.jk.sample.b", "com.jk.sample.c"):
        adb("uninstall", x)
print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
adb("logcat", "-G", "16M")
adb("logcat", "-c")
adb("logcat", "-b", "crash", "-c")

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
for i in range(9):
    shot(f"5-tour{i}")
    if not (tap_text("Next") or tap_text("Done")):
        break
    time.sleep(1.5)
tap_text("Allow")
for _ in range(4):
    time.sleep(2)
    popup()
    if popped[0]:
        break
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


def find_tap(text):
    """Dikhe nahi to neeche scroll karke dhoondho."""
    for _ in range(14):
        w, h = size()
        if tap_text(text, above=int(h - 60 * dp)):
            return True
        sh(f"input swipe {w // 2} {int(h * .7)} {w // 2} {int(h * .4)} 400")
        time.sleep(1)
    bad.append(f"'{text}' button nahi mila")
    return False


def tap_desc(desc):
    sh("uiautomator dump /sdcard/u.xml")
    m = re.search(r'content-desc="' + desc + r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', sh("cat /sdcard/u.xml"))
    if not m:
        bad.append(desc + " nahi mila")
        alive()
        return
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")


def shows(text):
    sh("uiautomator dump /sdcard/u.xml")
    return f'text="{text}"' in sh("cat /sdcard/u.xml")


def part(name, tab="Settings"):
    """Settings ka ek vibhag kholo."""
    tap_text(tab)
    time.sleep(1.2)
    find_tap(name)
    time.sleep(2)


def back(desc="Back"):
    tap_desc(desc)
    time.sleep(1.5)


tap_text("Settings")
time.sleep(1.5)
shot("20-settings")
part("Dikhawat")
find_tap("Dark")
time.sleep(4)
shot("21-settings-dark")
back()
shot("21-settings-dark-home")
part("Dikhawat")
find_tap("Phone jaisa")
time.sleep(4)
back()
tap_text("Category")
time.sleep(1.5)
shot("21b-category")
rec = subprocess.Popen(["adb", "shell", "screenrecord --time-limit 8 --bit-rate 16000000 /sdcard/m.mp4"])
time.sleep(1.5)
tap_text("Tools")
time.sleep(2)
shot("21c-category-page")
if not shows("Namoona A"):
    bad.append("category page khali")
back()
rec.wait()
adb("pull", "/sdcard/m.mp4", "shots/morph.mp4")
tap_text("Search")
time.sleep(2)
shot("22-search")
sh("input text Namoona")
time.sleep(1)
shot("23-results")
if "Namoona B" not in (sh("uiautomator dump /sdcard/u.xml") and sh("cat /sdcard/u.xml")):
    bad.append("search nahi chala")
sh("input keyevent 4")
time.sleep(1)
sh(f"am force-stop {PKG}")
time.sleep(1)
rec = subprocess.Popen(["adb", "shell", "screenrecord --time-limit 7 --bit-rate 12000000 /sdcard/s.mp4"])
time.sleep(1)
sh(f"am start -n {PKG}/com.jk.store.MainActivity")
for i in range(10):
    shot(f"24-splash{i}")
rec.wait()
adb("pull", "/sdcard/s.mp4", "shots/splash.mp4")
time.sleep(1)
adb("install", "tools/testdata/b1.apk")  # purana version: "Update" dikhna chahiye
adb("install", "tools/testdata/c1.apk")
sh("cmd uimode night yes")
start()
shot("10-dark-home")
sh("cmd uimode night no")
time.sleep(3)
shot("11-home-apps")
rotate(True)
shot("12-home-aada")
rotate(False)
tap_text("Category")
time.sleep(1.5)
tap_text("Tools")
time.sleep(2)
find_tap("Install")  # Tools ki top app: Namoona A
time.sleep(2)
shot("13-allow-screen")
sh("input keyevent 4")
time.sleep(1)
sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
sh("settings put secure install_non_market_apps 1")
time.sleep(1)
rec = subprocess.Popen(["adb", "shell", "screenrecord --time-limit 14 --bit-rate 12000000 /sdcard/i.mp4"])
time.sleep(1.5)
if not has("com.jk.sample.a") and not tap_text("Install", dialog=True):  # purane Android par pehla tap hi kaafi hota hai
    tap_text("Install")
for i in range(3):
    shot(f"14-morph{i}")
wait_for("com.jk.sample.a", 1, "14-installing")
for i in range(3):
    shot(f"14-done{i}")
rec.wait()
adb("pull", "/sdcard/i.mp4", "shots/install.mp4")
sh("input keyevent 4") if not tap_text("Done") and "packageinstaller" in sh("dumpsys window | grep mCurrentFocus") else None
time.sleep(2)

if not shows("Home"):
    back()

# My apps: do update hain, sirf C chun kar karo
tap_text("My apps")
time.sleep(2)
shot("14b-updates")
tap_text("Chuno")
time.sleep(1.2)
tap_desc("Namoona C")
time.sleep(1)
shot("14c-chuna")
if not tap_text("Chuni hui 1 update karo"):
    bad.append("chuni hui update ka button nahi mila")
wait_for("com.jk.sample.c", 2, "14d-chuni-update")
if has("com.jk.sample.b") != 1:
    bad.append("bina chuni app bhi update ho gayi")
time.sleep(3)
shot("14e-update-ke-baad")

# app band: notification aani chahiye
sh("input keyevent 3")
time.sleep(2)
sh(f"am kill {PKG}")
sh(f"run-as {PKG} kill -9 $(pidof {PKG})")
time.sleep(1)
sh(f"run-as {PKG} sed -i /seen_com.jk.sample.b/d shared_prefs/jk.xml")
sh(f"run-as {PKG} sed -i /gone3_t1/d shared_prefs/cast.xml")
print("JOB:", sh(f"cmd jobscheduler run -f {PKG} 1").strip())
time.sleep(8)
if f"pkg={PKG}" not in sh("dumpsys notification --noredact").split("mArchive")[0]:
    bad.append("update ki notification nahi aayi")
if "Navi app aave chhe" not in sh("dumpsys notification --noredact"):
    bad.append("broadcast ki notification nahi aayi")
sh("cmd statusbar expand-notifications")
time.sleep(2)
shot("15-notification")
if not tap_text("Namoona B ka naya version"):
    sh("cmd statusbar collapse")
    bad.append("notification dabi nahi")
    start()
    find_tap("Namoona B")
time.sleep(4)
shot("16-detail")
if not shows("Downloads"):
    bad.append("notification se app page nahi khula")
find_tap("Update")
wait_for("com.jk.sample.b", 2, "17-updating")
time.sleep(3)
shot("18-updated")
print("INSTALL A:", has("com.jk.sample.a"), "UPDATE B:", has("com.jk.sample.b"), "UPDATE C:", has("com.jk.sample.c"))
tap_text("Uninstall")
time.sleep(3)
shot("19-uninstall")
tap_text("OK", dialog=True)
time.sleep(4)
if has("com.jk.sample.b"):
    bad.append("uninstall nahi hua")
shot("25-end")
sh(f"am force-stop {PKG}")
start()
shot("26-bell")
for page, desc in (("27-notifications", "(?:Notifications|[0-9]+ nayi notifications)"), ("28-profile", "Profile")):
    sh("uiautomator dump /sdcard/u.xml")
    m = re.search(r'content-desc="' + desc + r'[^"]*"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', sh("cat /sdcard/u.xml"))
    if not m:
        bad.append(desc + " button nahi mila")
        continue
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
    time.sleep(2)
    shot(page)
    if desc == "Profile":
        tap_text("Naam likho")
        sh("input text Jay")
        time.sleep(1)
        shot("29-profile-naam")
        sh("input keyevent 4")
        time.sleep(1)
    sh("input keyevent 4")
    time.sleep(1.5)
shot("30-home-final")


def want(text, why):
    if not shows(text):
        bad.append(f"{why}: '{text}' nahi dikha")


def swipe(x1, y1, x2, y2, ms=400):
    w, h = size()
    sh(f"input swipe {int(w * x1)} {int(h * y1)} {int(w * x2)} {int(h * y2)} {ms}")
    time.sleep(1.3)


def spot(text):
    sh("uiautomator dump /sdcard/u.xml")
    m = re.search(r'text="' + re.escape(text) + r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', sh("cat /sdcard/u.xml"))
    if not m:
        bad.append(text + " nahi mila")
        alive()
        return None
    a, b, c, d = map(int, m.groups())
    return (a + c) // 2, (b + d) // 2


# --- home: khinch kar refresh, simatti search patti
w, h = size()
p = subprocess.Popen(["adb", "shell", f"input swipe {w // 2} {int(h * .36)} {w // 2} {int(h * .8)} 700"])
time.sleep(.55)
shot("51-khincha")
p.wait()
shot("51b-refresh")
time.sleep(2)
for i in range(4):
    swipe(.5, .7, .5, .45)
    shot(f"52-home-{i}")
tap_desc("Search apps")
time.sleep(2)
sh("input text crikcet")
time.sleep(1.5)
sh("input keyevent 4")
time.sleep(1)
shot("53-galat-spelling")
want("Namoona Cricket", "galat spelling")
want("Kya tum ye dhoondh rahe ho?", "galat spelling")
# daba kar menu, phir save
xy = spot("Gali cricket ka maza")
if xy:
    sh(f"input swipe {xy[0]} {xy[1]} {xy[0]} {xy[1]} 900")
    time.sleep(1.2)
    shot("54-menu")
    want("Share", "menu")
    tap_text("Save karo")
    time.sleep(1)
find_tap("Gali cricket ka maza")
time.sleep(2)
shot("55-cricket")
tap_desc("Share")
time.sleep(2)
shot("56-qr")
want("Link bhejo", "QR")
sh("input keyevent 4")
time.sleep(1)
back()
tap_text("Home")
time.sleep(1)
tap_text("Search")
time.sleep(1.5)
sh("input keyevent 4")
time.sleep(1)
shot("57-pichli-search")
want("Pichli search", "purani search")
# category: khisko, chhanto
tap_text("Category")
time.sleep(1.5)
tap_text("Games")
time.sleep(2)
shot("58-games")
tap_text("Chhoti size")
time.sleep(1.5)
shot("58b-chhoti-size")
swipe(.85, .6, .1, .6, 250)
shot("59-khiska")
want("Namoona B", "category khiskana")
back()
# My apps: save, jagah, history, backup
tap_text("My apps")
time.sleep(1.5)
for i in range(2):
    swipe(.5, .75, .5, .3)
    shot(f"60-my-apps-{i}")
find_tap("Update history")
time.sleep(2)
shot("61-history")
want("Version 1.0 install hui", "history")
back()
find_tap("Backup aur restore")
time.sleep(2)
shot("62-backup")
tap_text("File save karo")
time.sleep(4)
if shows("Recent"):  # purane Android me pehle folder chunna padta hai
    tap_desc("Show roots")
    time.sleep(1.5)
    tap_text("Downloads")
    time.sleep(2)
shot("62b-save-screen")
for _ in range(3):  # purane Android me pehla tap sirf side menu band karta hai
    if not (tap_text("SAVE", dialog=True) or tap_text("Save", dialog=True)):
        break
    time.sleep(3)
if not shows("Backup banao"):
    if int(sh("getprop ro.build.version.sdk")) < 26:  # is emulator ka file chunne wala page SAVE par kuch nahi karta
        print("BACKUP TEST IS ANDROID PAR NAHI HUA")
    else:
        bad.append("backup save ke baad wapas nahi aaya")
    for _ in range(3):
        if shows("Backup banao"):
            break
        sh("input keyevent 4")
        time.sleep(1.5)
    sh("input keyevent 4")
if int(sh("getprop ro.build.version.sdk")) >= 26:
    sh("pm uninstall com.jk.sample.a")
    time.sleep(1)
    find_tap("Backup file chuno")
    time.sleep(4)
    if not tap_text("JK-Store-backup.json", dialog=True):
        shot("62c-file-chuno")
        tap_desc("Show roots")
        time.sleep(1.5)
        tap_text("Downloads")
        time.sleep(2)
        tap_text("JK-Store-backup.json", dialog=True)
    time.sleep(3)
    if not shows("Backup banao"):
        tap_text("JK-Store-backup.json", dialog=True)
        time.sleep(3)
    shot("63-restore")
    want("1 app install karo", "restore")
if shows("Backup banao"):
    back()
# link se seedha app page: khuli app me aur band app se
for n in range(2):
    print(sh(f"am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d 'jkstore://app?id=com.jk.sample.c'").strip())
    time.sleep(3 if n == 0 else 7)
    shot(f"64-link-{n}")
    want("Downloads", "link")
    if n == 0:
        sh(f"am force-stop {PKG}")
        time.sleep(1)
tap_text("JK Verified")
time.sleep(2.5)
shot("65-verified")
want("✓ Phone me lagi file asli hai", "asli file ki jaanch")
sh("input keyevent 4")
time.sleep(1)
find_tap("Saare version dekho")
time.sleep(1.5)
shot("66-versions")
back()
if int(sh("getprop ro.build.version.sdk")) >= 25 and "Update all" not in sh(f"dumpsys shortcut {PKG}"):
    bad.append("icon ke shortcut nahi bane")
# naya icon aur widget
part("Dikhawat")
find_tap("Tiranga")
time.sleep(3)
shot("67-icon")
if "IconFlag" not in sh(f"cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.LAUNCHER {PKG}") + sh(f"dumpsys package {PKG}").split("enabledComponents")[-1][:200]:
    bad.append("icon nahi badla")
if int(sh("getprop ro.build.version.sdk")) >= 26 and find_tap("JK Store widget lagao"):
    time.sleep(3)
    shot("68-widget-dialog")
    for t in ("Add to home screen", "Add automatically", "ADD AUTOMATICALLY", "Add to Home screen"):
        if tap_text(t, dialog=True):
            break
    time.sleep(3)
    sh("input keyevent 3")
    time.sleep(3)
    shot("69-phone-home")
sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
time.sleep(4)
if not shows("Phone ki home screen") and not shows("Tiranga"):
    start()
    part("Dikhawat")
find_tap("Laal")
time.sleep(3)
back()
# nayi app ka nishan
sh(f"am force-stop {PKG}")
sh(f"run-as {PKG} sed -i /com.jk.sample.e/d shared_prefs/shelf.xml")
start()
tap_text("Category")
time.sleep(1.5)
shot("70-naya-nishan")
want("Naya", "nayi app ka nishan")
tap_text("Settings")
time.sleep(1.5)
for i in range(3):
    swipe(.5, .75, .5, .25)
time.sleep(2)
shot("71-tiranga-0")
time.sleep(.4)
shot("71-tiranga-1")

# naye settings
part("Updates aur download")
shot("31-settings-updates")
tap_text("Abhi naya version dekho")
time.sleep(2)
back()
part("Dikhawat")
find_tap("Bhasha")
time.sleep(1)
shot("32-bhasha")
tap_text("ગુજરાતી")
time.sleep(4)
shot("33-gujarati-settings")
back("પાછા")
shot("33b-gujarati-vibhag")
if not tap_text("હોમ"):
    bad.append("Gujarati nahi lagi")
time.sleep(1.5)
shot("34-gujarati-home")
part("દેખાવ", "સેટિંગ")
find_tap("ભાષા")
time.sleep(1)
tap_text("Hinglish")
time.sleep(4)
tap_desc("Neela")
time.sleep(4)
shot("36-neela")
find_tap("Akshar ka size")
time.sleep(1)
tap_text("Bahut bada")
time.sleep(4)
back()
tap_text("Home")
time.sleep(1.5)
shot("37-neela-bada-home")
if "set to" in sh("locksettings set-pin 1234"):
    part("Suraksha")
    find_tap("App lock")
    time.sleep(1)
    sh(f"am force-stop {PKG}")
    start()
    if shows("Home"):
        bad.append("lock ke baad bhi andar dikha")
    shot("38-lock")
    sh("input text 1234")
    sh("input keyevent 66")
    time.sleep(4)
    shot("39-lock-khula")
    if not shows("Home"):
        bad.append("PIN ke baad nahi khula")
else:
    print("LOCK test is Android par nahi")


def page(name, shot_name, act=None, wants=None):
    find_tap(name)
    time.sleep(1.5)
    if wants and not shows(wants):
        bad.append(f"{name} page theek nahi")
    if act:
        act()
    shot(shot_name)
    tap_desc("Back")
    time.sleep(1.2)


def open_answer():
    tap_text("App kaise install karun?")
    time.sleep(1)


def fill_report():
    tap_text("Download ruk jaata hai")
    tap_text("Kya hua, thoda likho")
    sh("input text test")
    sh("input keyevent 4")
    time.sleep(1)


sh("locksettings clear --old 1234")  # tareekh badalne par phone khud lock na ho
# --- broadcast
tap_text("Home")
time.sleep(1.5)
shot("81-suchna")
want("Navi app aave chhe", "suchna card")
x = sh("cat /sdcard/u.xml")
if "Aaj raat 8 baje" not in x:
    bad.append("chalti patti nahi")
for t in ("Bhavishya wala", "Sirf khaas app"):
    if t in x:
        bad.append(f"galat message dikha: {t}")
if popped[0] != 1:
    bad.append(f"popup {popped[0]} baar aaya")
find_tap("Navi app aave chhe")
time.sleep(2)
shot("82-channel")
want("JK Channel", "channel")
swipe(.5, .7, .5, .3)
shot("82b-channel")
want("Badi khabar", "channel")
back()
tap_text("Home")
time.sleep(1)
tap_desc("Hatao")
time.sleep(1.5)
if shows("Navi app aave chhe"):
    bad.append("suchna card hata nahi")

# --- tahevar: server ke India samay se
import datetime
D = datetime.date.fromisoformat
fest = [t.split() for t in re.findall(r'"(\w+ \d{4}-[\d -]+)"', open("app/src/main/java/com/jk/store/Fest.java").read())]
names = re.findall(r'"([^"]+)"', re.search(r"NAME = \{(.*?)\}", open("app/src/main/java/com/jk/store/Fest.java").read()).group(1))
ids = re.findall(r'"([^"]+)"', re.search(r" ID = \{(.*?)\}", open("app/src/main/java/com/jk/store/Fest.java").read()).group(1))


def festival(day):
    best = None
    for f in fest:
        a, b = D(f[1]), D(f[-1])
        k = (a - day).days if day < a else (day - b).days if day > b else 0
        if k <= 5 and (best is None or k <= best[0]):
            best = (k, names[ids.index(f[0])])
    return best and best[1]


today = festival((datetime.datetime.now(datetime.timezone.utc) + datetime.timedelta(hours=5, minutes=30)).date())
print("AAJ KA TAHEVAR:", today)


def now_line():
    """Settings ke card par abhi kya likha hai."""
    tap_text("Settings")
    time.sleep(1.5)
    find_tap("Festival")
    time.sleep(2)
    sh("uiautomator dump /sdcard/u.xml")
    t = re.findall(r'text="([^"]*)"', sh("cat /sdcard/u.xml"))
    return t


wishes = dict(zip(names, re.findall(r'"([^"]+)"', re.search(r"WISH = \{(.*?)\}", open("app/src/main/java/com/jk/store/Fest.java").read()).group(1))))
t = now_line()
shot("83-festival")
if today and wishes[today] not in t:
    bad.append(f"aaj ka tahevar {today} nahi dikha")
swipe(.5, .8, .5, .2)
shot("83b-festival")
back()
# phone ki tareekh Diwali par: kuch nahi badalna chahiye
sh("settings put global auto_time 0")
adb("root")
time.sleep(3)
adb("wait-for-device")
real = int(time.time())
sh("date 102912002027.00")
if "2027" in sh("date"):
    sh("input keyevent 224")
    sh("input keyevent 82")
    sh(f"am force-stop {PKG}")
    start()
    t = now_line()
    shot("84-galat-tareekh")
    if "Happy Diwali" in t or (today and wishes[today] not in t):
        bad.append("phone ki tareekh badalne se design badli")
    back()
    sh(f"date -u @{int(time.time())}") or sh(time.strftime("date -u %m%d%H%M%Y.%S", time.gmtime()))
else:
    print("PHONE KI TAREEKH NAHI BADLI, test chhoda")
sh("settings put global auto_time 1")
sh(time.strftime("date -u %m%d%H%M%Y.%S", time.gmtime()))
time.sleep(1)
every = names if int(sh("getprop ro.build.version.sdk")) == 35 else ["Diwali", "Holi", "Christmas"]
for n in every:
    part("Festival")
    find_tap(n)
    time.sleep(3.5)
    want(wishes[n], "testing")
    if n in ("Diwali", "Christmas", "Holi", "Eid", "Uttarayan", "New Year"):
        find_tap("Splash dobara dekho")
        time.sleep(1.6)
        for i in range(3):
            shot(f"86-splash-{ids[names.index(n)]}-{i}")
        time.sleep(4)
    else:
        back()
        tap_text("Home")
        time.sleep(1.5)
    shot(f"85-{ids[names.index(n)]}")
    alive()
part("Festival")
find_tap("Automatic par wapas jao")
time.sleep(3)
back()
for day, w in (("2027-10-26", "Diwali"), ("2027-07-01", None), ("2028-09-23", "Navratri"), ("2031-08-10", "Janmashtami"), ("2026-12-30", "New Year")):
    n = (D(day) - D("1970-01-01")).days
    sh(f"am force-stop {PKG}")
    sh(f"run-as {PKG} sed -i 's/<int name=.fest_date. value=.[0-9]*. .>/<int name=\"fest_date\" value=\"{n}\" \\/>/' shared_prefs/jk.xml")
    start()
    t = now_line()
    if w and wishes[w] not in t or not w and any(x in t for x in wishes.values()):
        bad.append(f"{day} par {w} nahi")
    back()
part("Festival")
find_tap("Automatic par wapas jao")
time.sleep(3)
find_tap("Tahevar ki design")
time.sleep(3)
back()
tap_text("Home")
time.sleep(1.5)
shot("87-aam-design")

# --- App test: apne aap wale saare pass hone chahiye
def results():
    return dict(re.findall(r'<int name="(\w+)" value="(\d)"', sh(f"run-as {PKG} cat shared_prefs/tests.xml")))


part("App test")
shot("88-app-test")
tap_text("Auto test chalao")
for _ in range(40):
    time.sleep(3)
    if shows("Auto test chalao") and len(results()) >= 26:
        break
shot("88b-auto")
got = results()
notes = sh(f"run-as {PKG} cat shared_prefs/tests.xml")
print("APP TEST:", got, flush=True)
if len(got) < 25:
    bad.append(f"auto test kam chale: {len(got)}")
for k, v in got.items():
    if v == "2":
        bad.append(f"app test fail: {k} " + "".join(re.findall(f'name="n_{k}">([^<]*)', notes)))
tap_text("Agla test: Splash animation")
time.sleep(8)
shot("88c-patti")
want("✓ Pass", "test ki patti")
tap_text("✓ Pass")
time.sleep(3)
shot("88d-wapas")
if results().get("splash") != "1":
    bad.append("pass ka nishan nahi laga")
tap_text("Agla test: App ka tour")
time.sleep(4)
for _ in range(9):
    if not (tap_text("Next") or tap_text("Done")):
        break
    time.sleep(1.5)
time.sleep(1)
tap_text("✕ Fail")
time.sleep(3)
if results().get("tour") != "2":
    bad.append("fail ka nishan nahi laga")
want("Agla test: Home ki screen", "agla test")
shot("88e-agla")
back()

part("Madad")
shot("42-madad")
page("Help aur documentation", "43-help", open_answer, "Update kaise milega?")
page("Problem batao", "44-report", fill_report, "Kuch aur")
page("Community", "45-community", None, "Telegram")
find_tap("JK Store share karo")
time.sleep(3)
shot("40-share")
if not shows("Madad"):
    sh("input keyevent 4")
    time.sleep(1.5)
back()
part("Suraksha")
find_tap("Screenshot allow karo")
time.sleep(1.5)
shot("48-blocked")
if os.path.getsize("shots/48-blocked.png") > 80000:
    bad.append("screenshot band nahi hua")
tap_text("Screenshot allow karo")
time.sleep(1)
back()
part("App log")
shot("49-log")
find_tap("Poora log banao")
time.sleep(4)
shot("50-log-taiyar")
if not shows("Log taiyar hai"):
    bad.append("log nahi bana")
log_text = sh(f"run-as {PKG} cat cache/JK-Store-log.txt")
with open("shots/app-log.txt", "w") as f:
    f.write(log_text)
for need in ("== PHONE ==", "com.jk.sample.c", "DOWNLOAD", "INSTALL", "SETTING", "== SYSTEM LOG =="):
    if need not in log_text:
        bad.append("log me nahi: " + need)
if "Jay" in log_text.split("== SYSTEM LOG ==")[0]:
    bad.append("log me naam aa gaya")
back()
part("Jaankari")
page("About JK Store", "46-about", None, "Developer")
page("Kya naya hai", "47-news", None, "Version 1.0")
find_tap("Privacy policy")
time.sleep(1.5)
shot("41-privacy")
tap_text("THEEK HAI") or tap_text("Theek hai")
time.sleep(1)
shot("41b-reset-se-pehle")
find_tap("Sab reset karo")
time.sleep(1.5)
shot("41c-reset-dabaya")
tap_text("Reset karo") or tap_text("RESET KARO") or bad.append("reset nahi mila")
time.sleep(4)
shot("42-reset")
if 'name="color"' in sh(f"run-as {PKG} cat shared_prefs/jk.xml"):
    bad.append("reset nahi hua")
sh("locksettings clear --old 1234")

log = adb("logcat", "-d").stdout.decode(errors="replace")
with open("shots/log.txt", "w") as f:
    f.write("\n".join(l for l in log.splitlines() if "JKStore" in l or "AndroidRuntime" in l or PKG in l))
if re.search(r"Process: " + re.escape(PKG), log):
    bad.append("app crash hui")
    print(log[log.index("FATAL EXCEPTION") - 200:][:4000])
import gzip
with gzip.open("shots/full-log.gz", "wt") as f:  # emulator ka poora log, system gire to wajah yahin milegi
    f.write(log)
if len(re.findall(r"Entered the Android system server", log)) or "*** FATAL EXCEPTION IN SYSTEM PROCESS" in log:
    print("EMULATOR KA SYSTEM DOBARA CHALA")
print("GADBAD:" if bad else "SAB THEEK", bad)
sys.exit(bool(bad))
