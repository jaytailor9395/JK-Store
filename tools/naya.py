#!/usr/bin/env python3
"""50 naye feature ka test: download rokna, chhota update, purana version, khel, bachchon ka mode, look."""
import re, sys, time
from phone import *

SDK = int(sh("getprop ro.build.version.sdk"))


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


def part_size():
    m = re.findall(r"\s(\d+) \d{4}-", sh(f"run-as {PKG} ls -l cache/dl"))
    return max(map(int, m), default=0)


def diary():
    return sh(f"run-as {PKG} sh -c 'cat files/*log* files/*diary* 2>/dev/null'") + adb("logcat", "-d").stdout.decode(errors="replace")


def done(what):
    print("==", what, "gadbad:", len(bad), flush=True)
    alive()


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
terms = re.search(r"TERMS_VERSION = (\d+)", open("app/src/main/java/com/jk/store/Welcome.java").read()).group(1)
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=(
    f'<?xml version="1.0" encoding="utf-8" standalone="yes" ?>\n<map>\n<int name="terms" value="{terms}" />\n<boolean name="tour" value="true" />\n<boolean name="asked" value="true" />\n</map>\n').encode())
sh(f"pm grant {PKG} android.permission.POST_NOTIFICATIONS")
sh(f"appops set {PKG} REQUEST_INSTALL_PACKAGES allow")
sh("settings put secure install_non_market_apps 1")

# --- look
for _ in range(20):  # emulator ka internet der se aata hai
    if "bytes from" in sh("ping -c1 -W2 github.com") or "bytes from" in sh("ping -c1 -W2 10.0.2.2"):
        break
    time.sleep(3)
time.sleep(5)
start()
time.sleep(3)
popup()
shot("01-home")
if "Inaam dekho" not in xml() and "inaam dekho" not in xml():
    bad.append("aasman ki patti nahi")
swipe(.5, .7, .5, .45)
shot("02-sheesha")
swipe(.5, .7, .5, .3)
shot("03-sheesha")
done("home")

# --- app ka page
app("Namoona A")
shot("10-page")
tap_text("Trailer dekho") or bad.append("trailer nahi")
time.sleep(5)
shot("11-trailer")
if "nahi chala" in xml():
    bad.append("trailer nahi chala")
sh("input keyevent 4")
time.sleep(1.5)
if find_desc("Screenshot 1"):
    time.sleep(2.5)
    want("1 / 2", "bada screenshot")
    shot("12-bada")
    w, h = size()
    sh(f"input tap {w // 2} {h // 2}; input tap {w // 2} {h // 2}")
    time.sleep(1.2)
    shot("12b-zoom")
    sh(f"input tap {w // 2} {h // 2}; input tap {w // 2} {h // 2}")
    time.sleep(1.2)
    sh(f"input swipe {int(w * .8)} {h // 2} {int(w * .2)} {h // 2} 120")
    time.sleep(1.2)
    want("2 / 2", "screenshot khiskana")
    sh("input keyevent 4")
    time.sleep(1.5)
find_tap("Pehle aur baad me")
time.sleep(1)
shot("13-peek")
for _ in range(5):
    if "Ye app kya maangti hai" in xml():
        break
    swipe(.5, .75, .5, .35)
swipe(.5, .7, .5, .5)
shot("14-permission")
if "Photo ya video lene, ya QR scan karne ke liye" not in xml():
    bad.append("permission saaf bhasha me nahi")
find_tap("Doosri app se tulna karo")
time.sleep(2)
find_tap("Namoona B")
time.sleep(1.5)
want("Dhyan dene wali permission", "tulna")
shot("15-tulna")
done("app page")

# --- roko, aage badhao, hatao. Chalte download me uiautomator der karta hai, isliye button ki jagah pehle se
app("Namoona Cricket")
sh("svc power stayon true")
m = re.search(r'text="Install"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
bx, by = ((int(m.group(1)) + int(m.group(3))) // 2, (int(m.group(2)) + int(m.group(4))) // 2) if m else (0, 0)
tap = f"input tap {bx} {by}"
sh(tap)
time.sleep(4)
shot("20-chal-raha")
sh(tap)
time.sleep(1.5)
one = part_size()
time.sleep(2)
two = part_size()
shot("21-ruka")
x = xml()
if not one or one != two:
    bad.append(f"download ruka nahi: {one} {two}")
if "Ruka hua" not in x or 'content-desc="Aage badhao' not in x:
    bad.append("ruka hua nahi likha")
sh(tap)
time.sleep(3)
sh(tap)
time.sleep(1.5)
three = part_size()
print("ROKO:", one, two, three)
if three <= two:
    bad.append(f"wahin se aage nahi chala: {two} {three}")
home()  # app band: jitna aaya bacha rahe
app("Namoona Cricket")
sh(tap)
time.sleep(1.5)
sh(tap)
time.sleep(1.5)
if part_size() <= three:
    bad.append(f"app dobara kholne par shuru se chala: {three} {part_size()}")
setp("int", "together", 0)
home()
tap_text("Search")
time.sleep(1.5)
sh("input text Namoona")
time.sleep(1)
sh("input keyevent 111")
time.sleep(1.5)
spots = [tuple(map(int, m)) for m in re.findall(r'text="Install"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())]
sh("; ".join(f"input tap {(a + c) // 2} {(b + d) // 2}" for a, b, c, d in spots[:4]))
time.sleep(1)
shot("22-line")
app("Namoona Cricket")
sh(tap)
time.sleep(1)
sh("input keyevent 4")
time.sleep(1)
tap_text("My apps")
time.sleep(1.5)
find_tap("Downloads")
time.sleep(2)
shot("23-downloads")
for _ in range(3):
    if not tap_text("Download hatao"):
        break
    time.sleep(1.5)
want("Abhi koi download nahi chal raha.", "download hatana")
if "com.jk.sample.d" in sh(f"run-as {PKG} ls cache/dl"):  # baaki ki aadhi files app band karne se bachi hain, wahi chahiye
    bad.append("hatane par bhi aadhi file padi hai: " + sh(f"run-as {PKG} ls -l cache/dl"))
back()
setp("int", "together", None)
done("download")

# --- chhota update
adb("install", "tools/testdata/c1.apk")
app("Namoona C")
x = xml()
if "Sirf" not in x:
    bad.append("chhote update ka size nahi")
shot("30-chhota")
tap_text("Update")
wait_for("com.jk.sample.c", 2, "31-chhota-update")
time.sleep(2)
if "chhota update" not in diary():
    bad.append("update patch se nahi, poori file se hua")

# --- purana version, aur version chhodna
adb("install", "tools/testdata/b2.apk")
app("Namoona B")
find_tap("Ye version lagao")
time.sleep(1.5)
shot("32-purana")
tap_text("DATA MITAO AUR LAGAO") or tap_text("Data mitao aur lagao") or bad.append("purane version ka sawal nahi aaya")
time.sleep(2)
tap_text("OK", dialog=True)
for i in range(18):
    time.sleep(2)
    if has("com.jk.sample.b") == 1:
        break
    tap_text("Install", dialog=True) or tap_text("INSTALL", dialog=True)
if has("com.jk.sample.b") != 1:
    bad.append("purana version nahi laga")
app("Namoona B")
shot("33-purana-laga")
want("Open", "purane version ke baad")
find_tap("Naya version wapas dikhao")
time.sleep(1.5)
find_tap("Ye version mat dikhao")
time.sleep(1)
if 'name="skip_com.jk.sample.b" value="2"' not in pref("jk"):
    bad.append("version chhodna yaad nahi raha")
done("version")

# --- raat ka download
app("Namoona A")
find_tap("Raat ko download karo")
time.sleep(1.5)
want("Raat ka download hatao", "raat ka download")
sh("input keyevent 3")
print("RAAT:", sh(f"cmd jobscheduler run -f {PKG} 2").strip())
time.sleep(9)
if part_size() != 8596:
    bad.append(f"raat ko file nahi aayi: {part_size()}")
if "Namoona A download ho gayi" not in sh("dumpsys notification --noredact"):
    bad.append("raat ke download ki khabar nahi")
app("Namoona A")
tap_text("Install")
wait_for("com.jk.sample.a", 1, "34-raat-install")

# --- meri list, chhupi app
app("Namoona A")
find_tap("List me daalo")
time.sleep(1.5)
sh("input text fav")
time.sleep(.5)
shot("40-list")
tap_text("BANAO") or tap_text("Banao")
time.sleep(1.5)
home()
tap_text("My apps")
time.sleep(1)
find_tap("Meri list")
time.sleep(1.5)
want("fav", "meri list")
want("Namoona A", "meri list")
shot("41-list")
back()

# --- inaam, khel, report
home()
tap_text("My apps")
time.sleep(1)
find_tap("Inaam")
time.sleep(2)
shot("42-inaam")
x = pref("ledger")
if 'name="streak" value="1"' not in x:
    bad.append("streak nahi")
was = int((re.findall(r'name="points" value="(\d+)"', x) or [0])[0])
m = re.search(r'content-desc="Ungli se ghiso"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
if not m:
    swipe(.5, .7, .5, .4)
    m = re.search(r'content-desc="Ungli se ghiso"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
if m:
    a, b, c, d = map(int, m.groups())
    n = max(4, int((d - b) / (22 * dp)))
    for i in range(n):
        y = b + (d - b) * (i + .5) / n
        sh(f"input swipe {int(a + 30 * dp)} {int(y)} {int(c - 14 * dp)} {int(y)} 260")
        if i == n // 3:
            shot("43-ghiso")
    time.sleep(3)
    shot("44-inaam-mila")
    now = int((re.findall(r'name="points" value="(\d+)"', pref("ledger")) or [0])[0])
    if now <= was or 'name="scratch"' not in pref("ledger"):
        bad.append(f"scratch se points nahi: {was} {now}")
else:
    bad.append("scratch card nahi")
find_tap("JK Catch")
time.sleep(2)
tap_text("Khelo")
for i in range(8):
    swipe(.3 if i % 2 else .7, .8, .7 if i % 2 else .3, .8, 500)
    if i == 3:
        shot("45-khel")
for _ in range(20):
    if shows("Phir se"):
        break
    time.sleep(2)
shot("46-khel-khatm")
back()
back()
find_tap("Meri report")
time.sleep(2)
shot("47-report")
want("Nayi apps", "report")
tap_text(f"JK Rewind {time.strftime('%Y')}")
for i in range(5):
    time.sleep(2)
    shot(f"48-rewind{i}")
    w, h = size()
    sh(f"input tap {int(w * .7)} {h // 2}")
time.sleep(1)
if tap_text("Photo share karo"):
    time.sleep(3)
    shot("49-share")
    if not sh(f"run-as {PKG} ls -l cache/rewind.png").strip():
        bad.append("rewind ki photo nahi bani")
    sh("input keyevent 4")
else:
    bad.append("rewind share nahi")
done("khel")

# --- beta, aasan, kaala, font, rang
setp("boolean", "beta", "true")
app("Namoona Puzzle")
want("Beta version", "beta club")
shot("50-beta")
setp("boolean", "beta", None)
setp("int", "theme", 3)
home()
shot("51-kaala")
app("Namoona Cricket")
shot("52-kaala-page")
setp("int", "theme", None)
setp("boolean", "easy", "true")
home()
shot("53-aasan")
setp("boolean", "easy", None)
setp("boolean", "fest", "false")  # tahevar ke rang ke bina
setp("int", "color", 6)
setp("int", "font", 2)
home()
shot("54-font-wallpaper")
setp("int", "color", None)
setp("int", "font", None)
setp("boolean", "fest", None)
home()
part("Dikhawat")
shot("55-dikhawat")
swipe(.5, .8, .5, .2)
shot("56-dikhawat")
swipe(.5, .8, .5, .2)
shot("57-dikhawat")
back()
part("Jaldi aayega")
shot("58-jaldi")
want("App maango aur vote karo", "jaldi aayega")
back()
done("look")

# --- bachchon ka mode
part("Suraksha")
shot("60-suraksha")
find_tap("Bachchon ka mode")
time.sleep(1.5)
sh("input text 4826")
shot("61-pin")
tap_text("CHALU KARO") or tap_text("Chalu karo")
time.sleep(4)
if 'name="kids" value="true"' not in pref("jk"):
    bad.append("bachchon ka mode on nahi hua")
if "4826" in pref("jk"):
    bad.append("PIN khula hua save hai")
home()
tap_text("Category")
time.sleep(1.5)
shot("62-bachche")
if "Games" in xml():
    bad.append("bachchon ke mode me baaki apps dikhi")
tap_text("Settings")
time.sleep(1.5)
want("PIN daalo", "Settings par PIN")
sh("input text 1111")
tap_text("KHOL DO") or tap_text("Khol do")
time.sleep(1.5)
if shows("Suraksha"):
    bad.append("galat PIN se khul gaya")
tap_text("Settings")
time.sleep(1.5)
sh("input text 4826")
tap_text("KHOL DO") or tap_text("Khol do")
time.sleep(2)
find_tap("Suraksha")
time.sleep(2)
find_tap("Bachchon ka mode")
time.sleep(1.5)
sh("input text 4826")
tap_text("KHOL DO") or tap_text("Khol do")
time.sleep(4)
if 'name="kids" value="true"' in pref("jk"):
    bad.append("bachchon ka mode band nahi hua")

# --- fingerprint (phone ka PIN) install se pehle
if SDK >= 28:  # purane emulator me PIN lagane ki command nahi
    sh("locksettings set-pin 1234")
    setp("boolean", "finger", "true")
    adb("uninstall", "com.jk.sample.a")
    app("Namoona A")
    tap_text("Install")
    time.sleep(3)
    shot("63-pehchaan")
    if part_size() or "com.jk.store.test" in sh("dumpsys activity activities | grep -m1 -i resumedactivity"):
        bad.append("bina pehchaan install shuru")
    sh("input text 1234")
    sh("input keyevent 66")
    wait_for("com.jk.sample.a", 1, "64-pehchaan-ke-baad")
    sh("locksettings clear --old 1234")
    setp("boolean", "finger", None)
done("suraksha")

# --- app chhupana
home()
tap_text("Search")
time.sleep(1.5)
sh("input text Puzzle")
sh("input keyevent 111")
time.sleep(1.5)
m = re.findall(r'text="Namoona Puzzle"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
if m:
    a, b, c, d = map(int, m[-1])
    sh(f"input swipe {(a + c) // 2} {(b + d) // 2} {(a + c) // 2} {(b + d) // 2} 900")
    time.sleep(1.5)
    shot("65-menu")
    tap_text("Ye app chhupao") or bad.append("chhupane ka option nahi")
    time.sleep(1.5)
    tap_text("CHHUPAO") or tap_text("Chhupao")
    time.sleep(1.5)
    if "com.jk.sample.e" not in pref("jk"):
        bad.append("app chhupi nahi")
    home()
    part("Suraksha")
    find_tap("Chhupi hui apps")
    time.sleep(1.5)
    tap_text("Namoona Puzzle") or bad.append("chhupi list me nahi")
    time.sleep(1.5)
    if re.search(r'<set name="hidden">[^/]*com.jk.sample.e', pref("jk")):
        bad.append("app wapas nahi aayi")
else:
    bad.append("Puzzle nahi mili")

# --- bina internet: khel
sh("svc wifi disable; svc data disable")
time.sleep(4)
home()
time.sleep(6)
shot("70-bina-internet")
if tap_text("Khelo"):
    time.sleep(2)
    shot("71-khel")
else:
    if SDK >= 28:
        bad.append("bina internet khel ka button nahi")
sh("svc wifi enable; svc data enable")
time.sleep(5)
home()
rotate(True)
shot("72-aada")
rotate(False)
finish()
