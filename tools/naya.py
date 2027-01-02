#!/usr/bin/env python3
"""50 naye feature ka test: download rokna, chhota update, purana version, khel, bachchon ka mode, look."""
import os, re, sys, time
from phone import *

SDK = int(sh("getprop ro.build.version.sdk"))


def part_size():
    m = re.findall(r"\s(\d+) \d{4}-", sh(f"run-as {PKG} ls -l cache/dl"))
    return max(map(int, m), default=0)


def diary():
    return sh(f"run-as {PKG} sh -c 'cat files/*log* files/*diary* 2>/dev/null'") + adb("logcat", "-d").stdout.decode(errors="replace")


def done(what):
    print("==", what, "gadbad:", len(bad), flush=True)
    alive()


fresh()

# --- look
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
# trailer page par hi: Wi-Fi par khud, scroll karne par ruke, wapas wahin se, poori screen bhi
def film(play=True):
    """Dabao, phir beech ka Roko: ruke hue me button tikte hain, wahan samay padho. Wapas chalu bhi karo."""
    m = re.search(r'content-desc="Trailer [^"]*"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
    if not m:
        bad.append("trailer page par nahi")
        return -1
    a, b, c, d = map(int, m.groups())
    mid = f"input tap {(a + c) // 2} {(b + d) // 2}"
    sh(f"input tap {(a + c) // 2} {int(b + (d - b) * .22)}; sleep .4; " + mid)
    time.sleep(1)
    x = xml()
    if "Trailer ruka hai" not in x or 'content-desc="Chalao"' not in x:
        bad.append("trailer ka Roko nahi chala")
    t = re.search(r'text="(\d+):(\d\d)"', x)
    shot("11b-trailer-button")
    if play:
        sh(mid)
    return int(t.group(1)) * 60 + int(t.group(2)) if t else -1


setp("boolean", "mini", "false")  # kone wala player alag test me (khel.py)
app("Namoona A")
for _ in range(8):
    if "Trailer chal raha hai" in xml():
        break
    time.sleep(1)
else:
    bad.append("Wi-Fi par trailer khud nahi chala")
shot("11-trailer")
if size()[0] > size()[1]:  # chaudi screen: trailer ke neeche ke button Install patti se upar laao
    swipe(.5, .7, .5, .45)
one = film()
swipe(.5, .8, .5, .2)
swipe(.5, .8, .5, .2)
time.sleep(20)
for _ in range(3):
    swipe(.5, .3, .5, .85)
time.sleep(4)
if size()[0] > size()[1]:
    swipe(.5, .7, .5, .45)
two = film(play=False)
print("TRAILER:", one, two)
if one < 0 or two < 0:
    bad.append(f"trailer ke button nahi: {one} {two}")
elif not one < two < one + 25:
    bad.append(f"scroll par trailer ruka nahi ya aage nahi badha: {one} {two}")
if find_desc("Poori screen"):
    time.sleep(5)
    shot("11c-poori-screen")
    if "nahi chala" in xml():
        bad.append("trailer nahi chala")
    sh("input keyevent 4")
    time.sleep(3)
    shot("11d-wapas")
    if "Trailer ruka hai" not in xml():
        bad.append("poori screen se aakar trailer page par nahi")
setp("boolean", "film", "false")
app("Namoona A")
time.sleep(4)
want("Trailer dekho", "setting band ho to trailer khud na chale")
tap_text("Trailer dekho")
time.sleep(5)
for _ in range(5):
    if "Trailer chal raha hai" in xml():
        break
    time.sleep(2)
else:
    bad.append("dabane par trailer nahi chala")
shot("11e-dabakar")
setp("boolean", "film", None)
app("Namoona A")
if find_desc("Screenshot 1"):
    time.sleep(2.5)
    want("1 / 2", "bada screenshot")
    shot("12-bada")
    w, h = size()
    sh(f"input swipe {int(w * .8)} {h // 2} {int(w * .2)} {h // 2} 700")
    time.sleep(2.5)
    want("2 / 2", "screenshot khiskana")
    sh(f"input tap {w // 2} {h // 2}; input tap {w // 2} {h // 2}")
    time.sleep(1.2)
    shot("12b-zoom")
    sh(f"input tap {w // 2} {h // 2}; input tap {w // 2} {h // 2}")
    time.sleep(1.2)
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
# --- badi file: upar notification me chalta download; app se bahar jaane par bhi chale
app("Namoona Puzzle")
if tap_text("Install"):
    time.sleep(3)
    n = sh("dumpsys notification --noredact").split("mArchive")[0]
    if "Namoona Puzzle download ho rahi hai" not in n:
        bad.append("chalte download ki notification nahi")
    sh("input keyevent 3")
    time.sleep(1)
    one = part_size()
    time.sleep(15)
    two = part_size()
    print("BAHAR:", one, two)
    if two <= one:
        bad.append(f"app se bahar jaate hi download ruka: {one} {two}")
    if "Loads" not in sh(f"dumpsys activity services {PKG}"):
        bad.append("peeche ki service nahi")
    sh("cmd statusbar expand-notifications")
    time.sleep(2)
    shot("23b-notification")
    if tap_text("Roko") or tap_text("ROKO"):
        time.sleep(2)
        one = part_size()
        time.sleep(3)
        print("NOTIFICATION SE ROKO:", one, part_size())
        if part_size() != one:
            bad.append("notification ka Roko nahi chala")
        shot("23c-ruka")
        if "Loads" in sh(f"dumpsys activity services {PKG} | grep ServiceRecord"):
            bad.append("rukne par bhi service chal rahi hai")
        if tap_text("Aage badhao") or tap_text("AAGE BADHAO"):
            time.sleep(3)
            if part_size() <= one:
                bad.append("notification ka Aage badhao nahi chala")
        if tap_text("Hatao") or tap_text("HATAO"):
            time.sleep(3)
            if "com.jk.sample.e" in sh(f"run-as {PKG} ls cache/dl"):
                bad.append("notification ka Hatao nahi chala")
            if "Namoona Puzzle" in sh("dumpsys notification --noredact").split("mArchive")[0]:
                bad.append("hatane par bhi notification padi hai")
    sh("cmd statusbar collapse")
    home()
    sh(f"run-as {PKG} sh -c 'rm -f cache/dl/com.jk.sample.e*'")  # purane Android me notification khuli nahi hoti, button chhupe rehte hain
else:
    bad.append("Puzzle ka Install nahi")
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
find_tap("Version history")
time.sleep(3)
tap_text("Version 1.0")
time.sleep(1.5)
tap_text("Ye version lagao") or bad.append("Ye version lagao nahi mila")
time.sleep(1.5)
shot("32-purana")
tap_text("DATA MITAO AUR LAGAO") or tap_text("Data mitao aur lagao") or bad.append("purane version ka sawal nahi aaya")
for _ in range(8):  # pehle file aati hai, phir Android hatane ko poochta hai
    time.sleep(2)
    if has("com.jk.sample.b") == 0 or tap_text("OK", dialog=True):
        break
for i in range(18):
    time.sleep(2)
    if has("com.jk.sample.b") == 1:
        break
    tap_text("Install", dialog=True) or tap_text("INSTALL", dialog=True)
if has("com.jk.sample.b") != 1:
    bad.append("purana version nahi laga")
app("Namoona B")
shot("33-purana-laga")
want("Update", "purane version ke baad bhi naya milna chahiye")
want("Uninstall", "purane version ke baad")
find_tap("Ye version mat dikhao")
time.sleep(1.5)
if 'name="skip_com.jk.sample.b" value="2"' not in pref("jk"):
    bad.append("version chhodna yaad nahi raha")
find_tap("Naya version wapas dikhao")
time.sleep(1)
# Wi-Fi ka kaam (user ne on kiya ho tabhi): naya sirf download ho, lage nahi
setp("boolean", "auto", "true")
home()
# (roz wali jaanch app khulte hi chalti hai aur Wi-Fi wala kaam laga deti hai)
for _ in range(30):
    time.sleep(2)
    if 'name="got_com.jk.sample.b" value="2"' in pref("jk") and "com.jk.sample.b-2" in sh(f"run-as {PKG} ls cache/dl"):
        break
else:
    bad.append("Wi-Fi par naya version download nahi hua")
if has("com.jk.sample.b") != 1:
    bad.append("khud chuna purana version apne aap badal gaya")
# JK Store ne hi lagayi app, Wi-Fi, screen band: purana 1.0.10 yahan bina pooche naya laga deta tha
for k in ("old_com.jk.sample.b", "got_com.jk.sample.b"):
    setp("long", k, None)
home()
time.sleep(8)
sh("input keyevent 223")
time.sleep(3)
print("PEECHE:", sh(f"cmd jobscheduler run -f {PKG} 3").strip())
time.sleep(30)
if has("com.jk.sample.b") != 1:
    bad.append("bina pooche naya version lag gaya")
if 'name="got_com.jk.sample.b" value="2"' not in pref("jk"):
    bad.append("peeche wala kaam chala hi nahi")
sh("input keyevent 224; wm dismiss-keyguard")
time.sleep(3)
app("Namoona B")
shot("33b-update")
adb("logcat", "-c")
tap_text("Update") or bad.append("Update button nahi")
time.sleep(9)
shot("33c-poocha")
if has("com.jk.sample.b") != 1:
    bad.append("Update dabane par Android ne poocha nahi")
if "CONFIRM_" not in sh("logcat -d -s ActivityTaskManager:I ActivityManager:I"):
    bad.append("Android ka popup nahi khula")
wait_for("com.jk.sample.b", 2, "33d-wapas-naya")
# purani JK Store ka nishan: us phone me bhi Update wapas aaye
adb("uninstall", "com.jk.sample.b")
adb("install", "tools/testdata/b1.apk") if os.path.exists("tools/testdata/b1.apk") else None
if has("com.jk.sample.b") == 1:
    setp("long", "skip_com.jk.sample.b", 2)
    setp("boolean", "old_fixed", None)
    app("Namoona B")
    want("Update", "purani JK Store se aaye phone me")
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
sh("input text f")
time.sleep(.5)
shot("40-list")
tap_text("BANAO") or tap_text("Banao")
time.sleep(1.5)
home()
tap_text("My apps")
time.sleep(1)
find_tap("Meri list")
time.sleep(1.5)
want("f", "meri list")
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
tap_text(f"JK Rewind {time.strftime('%Y', time.gmtime(time.time() + 19800))}")  # app India ka saal dikhati hai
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
    print("PEHCHAAN:", part_size(), sh("dumpsys activity activities | grep -i resumedactivity")[:400])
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
