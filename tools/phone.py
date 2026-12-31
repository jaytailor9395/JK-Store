"""Emulator ko chalane ke auzaar: dabao, dhoondho, photo lo."""
import gzip, os, re, subprocess, sys, time

PKG = "com.jk.store.test"
bad = []
popped = [0]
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
    spots = [tuple(map(int, m)) for m in re.findall(r'text="' + re.escape(text) + r'"[^>]*bounds="\[(-?\d+),(-?\d+)\]\[(\d+),(\d+)\]"', x)]
    if not spots:
        print("NAHI MILA:", text, flush=True)
        alive()
        return False
    top = 0
    if above:
        nav = re.search(r'text="My apps"[^>]*bounds="\[\d+,(\d+)\]', x)
        if nav and int(nav.group(1)) > size()[1] * .7:
            above = min(above, int(nav.group(1)) - int(4 * dp))
            head = re.search(r'content-desc="Profile"[^>]*bounds="\[\d+,\d+\]\[\d+,(\d+)\]', x)
            top = int(head.group(1)) if head else 0
    for a, b, c, d in spots:
        y = (b + d) // 2
        if c <= a or d <= b or above and (y > above or y < top):  # chhupa hua, pehle scroll karo
            continue
        print("DABAYA:", text, (a, b, c, d), flush=True)
        sh(f"input tap {(a + c) // 2} {y}")
        return True
    print("NEECHE:", text, spots, flush=True)
    return False


def size():
    """Abhi ki screen (ghumane ke baad bhi sahi)."""
    for _ in range(4):  # emulator kabhi khaali jawab deta hai
        m = re.search(r"cur=(\d+)x(\d+)", sh("dumpsys window displays"))
        if m:
            return int(m.group(1)), int(m.group(2))
        time.sleep(3)
    return W, H


def start():
    sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(6)
    popup()


def allow():
    """Notification ki ijazat ka popup dheere emulator me der se aata hai: home dikhne tak ruko."""
    for _ in range(10):
        if tap_text("Allow"):
            time.sleep(1.5)
            return True
        if int(sh("getprop ro.build.version.sdk")) < 33:
            return False
        time.sleep(2)
    return False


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
    """Dikhe nahi to neeche scroll karke dhoondho. Sheeshe ke peeche (header, nav bar) wala nahi dabta."""
    for _ in range(24):
        w, h = size()
        if tap_text(text, above=int(h - 60 * dp)):
            return True
        sh(f"input swipe {w // 2} {int(h * .7)} {w // 2} {int(h * .4)} 400")
        time.sleep(1)
    bad.append(f"'{text}' button nahi mila")
    return False


def tap_desc(desc):
    """Naam se nishan dabao; nav bar ke peeche ho to thoda upar khiska kar."""
    for go in range(3):
        sh("uiautomator dump /sdcard/u.xml")
        x = sh("cat /sdcard/u.xml")
        w, h = size()
        nav = re.search(r'text="My apps"[^>]*bounds="\[\d+,(\d+)\]', x)
        end = int(nav.group(1)) if nav and int(nav.group(1)) > h * .7 else h
        spots = [tuple(map(int, m)) for m in re.findall(r'content-desc="' + desc + r'"[^>]*bounds="\[(-?\d+),(-?\d+)\]\[(\d+),(\d+)\]"', x)]
        for a, b, c, d in spots:
            if c > a and d > b and b < end - 20 * dp and (b + min(d, end)) // 2 > 0:
                sh(f"input tap {(a + c) // 2} {(max(0, b) + min(d, end)) // 2}")
                return True
        if not spots:
            break
        sh(f"input swipe {w // 2} {int(h * .6)} {w // 2} {int(h * .4)} 300")
        time.sleep(1)
    bad.append(desc + " nahi mila")
    alive()
    return False


def shows(text):
    sh("uiautomator dump /sdcard/u.xml")
    return f'text="{text}"' in sh("cat /sdcard/u.xml")


def part(name, tab="Settings"):
    """Settings ka ek vibhag kholo. Dheere emulator me tab ka dabna kho jaaye to ek baar aur."""
    for go in range(2):
        tap_text(tab)
        time.sleep(1.2 + go * 2)
        n = len(bad)
        if find_tap(name):
            break
        if go == 0:
            del bad[n:]
            sh(f"am force-stop {PKG}")
            start()
    time.sleep(2)


def back(desc="Back"):
    tap_desc(desc)
    time.sleep(1.5)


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


def xml():
    sh("uiautomator dump /sdcard/u.xml")
    return sh("cat /sdcard/u.xml")


def find_desc(desc):
    """Content description wala, scroll karke."""
    for _ in range(12):
        w, h = size()
        for m in re.findall(r'content-desc="' + desc + r'"[^>]*bounds="\[(-?\d+),(-?\d+)\]\[(\d+),(\d+)\]"', xml()):
            a, b, c, d = map(int, m)
            if d - b > 20 * dp and (b + d) // 2 < h - 100 * dp:
                sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
                return True
        sh(f"input swipe {w // 2} {int(h * .7)} {w // 2} {int(h * .45)} 400")
        time.sleep(1)
    bad.append(desc + " nahi mila")
    return False


def home():
    sh(f"am force-stop {PKG}")
    start()


def app(name):
    """Search se app ka page."""
    home()
    tap_text("Search")
    time.sleep(1.5)
    sh("input text " + name.replace(" ", "%s"))
    time.sleep(1)
    sh("input keyevent 111")
    time.sleep(1)
    spots = [m for m in re.findall(r'text="' + name + r'"[^>]*class="android.widget.TextView"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())]
    if not spots:
        bad.append(name + " search me nahi mili")
        return
    a, b, c, d = map(int, spots[-1])
    sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
    time.sleep(2.5)


def pref(name):
    return sh(f"run-as {PKG} cat shared_prefs/{name}.xml")


def setp(kind, key, value):
    """App band karke pasand badlo."""
    sh(f"am force-stop {PKG}")
    time.sleep(.5)
    x = re.sub(r"\n?\s*<[^>]*name=\"" + key + r"\"[^>]*/>", "", pref("jk"))
    if value is not None:
        x = x.replace("</map>", f'<{kind} name="{key}" value="{value}" />\n</map>')
    adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())


def fresh():
    """Tour aur terms chhod kar taiyar app."""
    if "again" in sys.argv:
        time.sleep(60)
        adb("wait-for-device")
        for x in (PKG, "com.jk.sample.a", "com.jk.sample.b", "com.jk.sample.c"):
            adb("uninstall", x)
    print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
    adb("logcat", "-G", "16M")
    adb("logcat", "-c")
    adb("logcat", "-b", "crash", "-c")
    sh(f"run-as {PKG} mkdir -p shared_prefs")
    sh(f"run-as {PKG} chmod 771 shared_prefs")  # Android khud itna hi khula rakhta hai
    terms = re.search(r"int VERSION = (\d+)", open("app/src/main/java/com/jk/store/Legal.java").read()).group(1)
    adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=(
        f'<?xml version="1.0" encoding="utf-8" standalone="yes" ?>\n<map>\n<int name="terms" value="{terms}" />\n<boolean name="tour" value="true" />\n<boolean name="mood" value="true" />\n<boolean name="z_story" value="true" />\n<boolean name="z_reels" value="true" />\n<boolean name="z_game" value="true" />\n<boolean name="z_mood" value="true" />\n<boolean name="z_pack" value="true" />\n<boolean name="z_top" value="true" />\n<boolean name="z_soon" value="true" />\n<boolean name="asked" value="true" />\n</map>\n').encode())
    sh(f"pm grant {PKG} android.permission.POST_NOTIFICATIONS")
    sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
    sh("settings put secure install_non_market_apps 1")
    sh("svc wifi enable; cmd wifi connect-network AndroidWifi open")  # kabhi emulator 3G par reh jaata hai
    for _ in range(20):  # emulator ka internet der se aata hai
        if "bytes from" in sh("ping -c1 -W2 github.com") or "bytes from" in sh("ping -c1 -W2 10.0.2.2"):
            break
        time.sleep(3)
    time.sleep(5)


def finish():
    """Crash dekho, log rakho, nateeja batao."""
    log = adb("logcat", "-d").stdout.decode(errors="replace")
    with open("shots/log.txt", "w") as f:
        f.write("\n".join(l for l in log.splitlines() if "JKStore" in l or "AndroidRuntime" in l or PKG in l))
    if re.search(r"Process: " + re.escape(PKG), log):
        bad.append("app crash hui")
        i = log.index("Process: " + PKG)
        print(log[max(0, i - 300):i + 4000])
    with gzip.open("shots/full-log.gz", "wt") as f:  # emulator ka poora log, system gire to wajah yahin milegi
        f.write(log)
    if len(re.findall(r"Entered the Android system server", log)) or "*** FATAL EXCEPTION IN SYSTEM PROCESS" in log:
        print("EMULATOR KA SYSTEM DOBARA CHALA")
    print("GADBAD:" if bad else "SAB THEEK", bad)
    sys.exit(bool(bad))


sh("settings put global hide_error_dialogs 1")
dp = int(re.findall(r"(\d+)", sh("wm density"))[-1]) / 160
W, H = map(int, re.findall(r"(\d+)x(\d+)", sh("wm size"))[-1])
