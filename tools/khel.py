#!/usr/bin/env python3
"""1.0.3 ke 18 feature asli Android par: Reels, Game Zone, mood, pack, poster, story, vote…"""
import re, time
from phone import *

G = "com.jk.sample.f"


def zone(name):
    """Home ki line se; daayein chhupa ho to khiska kar."""
    home()
    for _ in range(6):
        x = xml()
        m = re.search(r'text="' + name + r'"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', x)
        w, h = size()
        if m:
            a, b, c, d = map(int, m.groups())
            if c <= w and c - a > 20 * dp:
                sh(f"input tap {(a + c) // 2} {(b + d) // 2}")
                time.sleep(3)
                return True
        r = re.search(r'text="(?:Game Zone|Mood|App pack|Meri top 5|Reels)"[^>]*bounds="\[\d+,(\d+)\]\[\d+,(\d+)\]"', x)
        if not r:
            break
        y = (int(r.group(1)) + int(r.group(2))) // 2
        sh(f"input swipe {int(w * .75)} {y} {int(w * .3)} {y} 500")
        time.sleep(1)
    bad.append(f"home par {name} nahi mila")
    shot("nahi-" + name.replace(" ", ""))
    return False


def done(name):
    alive()
    print("== HO GAYA:", name, flush=True)


fresh()
setp("string", "test_list", None)
x = pref("jk").replace("</map>", '<string name="test_list">tools/testdata/khel.json</string>\n</map>')
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())
home()
time.sleep(6)
home()
for _ in range(20):  # dheema emulator: splash hatne tak ruko
    x = xml()
    if 'text="Game Zone"' in x:
        break
    time.sleep(3)
shot("01-home")
for t in ("Reels", "Game Zone"):
    if f'text="{t}"' not in x:
        bad.append(f"home par {t} nahi")

# --- story
if tap_desc("Story: Nayi khabar"):
    time.sleep(2)
    shot("02-story")
    want("Nayi khabar", "story")
    if "Doosri khabar" not in xml():  # 7 second me agli aa jaati hai
        want("Dekho", "story ka button")
    swipe(.8, .3, .8, .3, 60)
    time.sleep(1)
    shot("03-story-2")
    if "Doosri khabar" not in xml() and "Search apps" not in xml():
        bad.append("agli story nahi khuli")
    time.sleep(12)  # khud aage badhe aur aakhir me band ho
    if "Doosri khabar" in xml() and "Search" not in xml():
        bad.append("story khud band nahi hui")
if 'name="stories"' not in pref("jk"):
    bad.append("dekhi hui story yaad nahi")
done("story")

# --- reels
if zone("Reels"):
    time.sleep(5)
    shot("04-reels")
    x = xml()
    if 'content-desc="Namoona A"' not in x:
        bad.append("pehli reel Namoona A nahi")
    if "Awaaz chalu karo" not in x:
        bad.append("reel me awaaz ka button nahi")
    tap_desc("Awaaz chalu karo")
    time.sleep(1)
    if "Awaaz band karo" not in xml():
        bad.append("reel ki awaaz nahi badli")
    swipe(.5, .7, .5, .25, 250)
    time.sleep(2.5)
    shot("05-reel-2")
    if 'content-desc="Namoona B"' not in xml() and 'content-desc="Namoona Daud"' not in xml():
        bad.append("khiskane par agli reel nahi")
    swipe(.5, .25, .5, .7, 250)
    time.sleep(3)
    if 'content-desc="Namoona A"' not in xml():
        bad.append("wapas pehli reel nahi")
    if tap_desc("App ka page"):
        time.sleep(2.5)
        want("About this app", "reel se app ka page") if "About this app" in xml() else None
        shot("06-page")
done("reels")

# --- kone wala chhota player
app("Namoona A")
for _ in range(10):
    if "Trailer chal raha hai" in xml():
        break
    time.sleep(1)
else:
    bad.append("trailer khud nahi chala")
for _ in range(4):
    swipe(.5, .72, .5, .2)
    if "Chhota player band karo" in xml():
        break
time.sleep(1.5)
shot("07-mini")
x = xml()
m = re.search(r'content-desc="Trailer [^"]*"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', x)
if not m or (int(m.group(3)) - int(m.group(1))) > 240 * dp or "Chhota player band karo" not in x:
    bad.append("chhota player nahi aaya")
else:
    a, b, c, d = map(int, m.groups())
    sh(f"input tap {a + (c - a) // 3} {(b + d) // 2}")
    time.sleep(2)
    shot("08-mini-wapas")
    m = re.search(r'content-desc="Trailer [^"]*"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml())
    if not m or int(m.group(3)) - int(m.group(1)) < 260 * dp:
        bad.append("chhota player wapas bada nahi hua")
    swipe(.5, .72, .5, .2)
    swipe(.5, .72, .5, .2)
    time.sleep(1)
    tap_desc("Chhota player band karo")
    time.sleep(1)
    if "Chhota player band karo" in xml():
        bad.append("chhota player band nahi hua")
done("mini")

# --- mere phone par chalegi?
app("Namoona Daud")
want("✓  Tumhare phone par achhi chalegi  ›", "phone ki jaanch")
tap_text("✓  Tumhare phone par achhi chalegi  ›")
time.sleep(1.5)
shot("09-jaanch")
want("Processor", "jaanch ki sheet")
sh("input keyevent 4")
time.sleep(1)
app("Namoona B")
want("!  Chalegi, par thodi dheemi ho sakti hai  ›", "kam RAM")
done("jaanch")

# --- update se pehle kya naya
adb("install", "tools/testdata/b1.apk")
app("Namoona B")
if tap_text("Is update me kya naya hai  ›"):
    time.sleep(2)
    shot("10-kya-naya")
    want("Update karo", "kya naya ki sheet")
    if 'content-desc="Photo 2"' not in xml():
        bad.append("kya naya me photo nahi")
    sh("input keyevent 4")
    time.sleep(1)
else:
    bad.append("kya naya wali line nahi")
done("kya naya")

# --- game zone
app("Namoona Daud")
tap_text("Install")
wait_for(G, 1, "11-game-install")
if zone("Game Zone"):
    shot("12-game-zone")
    want("Aage khelo", "game zone")
    x = xml()
    if "°C" not in x or "RAM khali" not in x:
        bad.append("phone ki haalat nahi")
    find_tap("Permission kholo")
    time.sleep(3)
    shot("13-permission")
sh(f"appops set {PKG} GET_USAGE_STATS allow")
setp("int", "rest_min", 1)
zone("Game Zone")
tap_text("Khelo")
time.sleep(4)
if tap_text("Phir bhi khelo"):
    time.sleep(4)
    print("PHONE TAIYAR NAHI THA (emulator)")
top = sh("dumpsys activity activities | grep -m3 -i resumed")
if G not in top:
    bad.append("Khelo se game nahi khuli: " + top[:200])
for i in range(30):  # 1 minute ki limit; Android alarm thoda der se bhej sakta hai
    time.sleep(6)
    if "se khel rahe ho" in sh("dumpsys notification --noredact"):
        print("AARAM KI YAAD:", (i + 1) * 6, "second")
        break
    if i == 14:
        print("ALARM:", sh(f"dumpsys alarm | grep -A3 {PKG} | head -12"))
        print("JOB:", sh(f"cmd jobscheduler run -f {PKG} 1").strip())
else:
    bad.append("aaram ki yaad nahi aayi")
zone("Game Zone")
shot("14-game-samay")
swipe(.5, .8, .5, .3)
shot("15-game-samay")
if "Is hafte" not in xml():
    bad.append("khelne ka samay nahi")
done("game zone")

# --- mood
if zone("Mood"):
    tap_text("Dosto ke saath")
    time.sleep(1)
    tap_text("Internet nahi hai")
    time.sleep(1)
    shot("16-mood")
    if "Namoona Daud" not in xml():
        swipe(.5, .8, .5, .4)
    want("Namoona Daud", "mood ka jawab")
done("mood")

# --- pack
if zone("App pack"):
    shot("17-pack")
    for n in ("Namoona Daud", "Namoona C"):
        find_tap(n)
        time.sleep(.6)
    find_tap("2 apps ka pack bhejo")
    time.sleep(2.5)
    shot("18-pack-qr")
    want("Link bhejo", "pack ki sheet")
    tap_text("Link bhejo")
    time.sleep(3)
    shot("19-pack-share")
    sh("input keyevent 4")  # share wala panna JK Store ke task me hi rehta hai
    time.sleep(1)
    if 'name="packs" value="1"' not in pref("ledger"):
        bad.append("pack ki ginti nahi")
sh(f"am force-stop {PKG}")
adb("shell", f"am start -a android.intent.action.VIEW -d 'jkstore://app?pack=com.jk.sample.f,com.jk.sample.c,../bura&n=Meri%20games' {PKG}")
time.sleep(8)
shot("20-pack-khula")
want("Meri games", "dost ka pack")
want("Namoona C", "dost ke pack ki app")
done("pack")

# --- poster
if zone("Meri top 5"):
    time.sleep(2)
    shot("21-poster")
    if "Namoona Daud" not in xml():
        bad.append("poster me app nahi")
    find_tap("Status par lagao ya bhejo")
    time.sleep(4)
    shot("22-poster-share")
    sh("input keyevent 4")
    time.sleep(1)
    if "JK-Top-5.png" not in sh(f"run-as {PKG} ls cache"):
        bad.append("poster ki file nahi bani")
done("poster")

# --- aane wali aur vote
home()
if find_tap("Namoona Hockey"):
    time.sleep(3)
    shot("23-aane-wali")
    want("Namoona Hockey", "aane wali app")
    tap_text("Aaye tab batana")
    time.sleep(1.5)
    want("✓ Aate hi batayenge", "yaad ka button")
    find_tap("Patang")
    time.sleep(1)
    want("✓  Patang", "vote")
    find_tap("WhatsApp par vote bhejo") if "WhatsApp par vote bhejo" in xml() else None
    shot("24-vote")
done("aane wali")

# --- jagah khali
part("Jagah khali karo", "My apps")
shot("25-jagah")
find_tap("Namoona Daud")
time.sleep(1)
shot("26-jagah-chuna")
x = xml()
m = re.search(r'text="(\d app hatao[^"]*)"', x)
if m:
    tap_text(m.group(1))
    time.sleep(3)
    for t in ("OK", "Uninstall"):
        if tap_text(t, dialog=True):
            break
    time.sleep(5)
    if has(G):
        bad.append("jagah khali se app nahi hati")
else:
    bad.append("hatane ka button nahi")
shot("27-jagah-baad")
done("jagah")

# --- subah ek hi khabar
setp("boolean", "dummy", "true")
x = pref("jk").replace("</map>", '<set name="dawn_list">\n<string>Namoona A</string>\n<string>Namoona B</string>\n</set>\n</map>')
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())
home()
print("JOB:", sh(f"cmd jobscheduler run -f {PKG} 1").strip())
time.sleep(12)
hour = int(sh("date +%H").strip() or 12)
told = "2 apps raat me nayi ho gayi" in sh("dumpsys notification --noredact")
print("SUBAH:", hour, told)
if 7 <= hour < 23 and not told:
    bad.append("subah ki khabar nahi")
if (hour < 7 or hour >= 23) and told:
    bad.append("raat me hi khabar aa gayi")
done("subah")

# --- banner par trailer: ek baar phone me aata hai
if "mp4" not in sh(f"run-as {PKG} ls cache/clip"):
    print("CLIP:", sh(f"run-as {PKG} ls -l cache/clip"))
home()
time.sleep(4)
shot("28-home")
swipe(.5, .6, .5, .35)
x = xml()
m = re.search(r'text="All"[^>]*bounds="\[\d+,\d+\]\[\d+,(\d+)\]"', x)
if m:
    w, h = size()
    y = min(int(m.group(1)) + int(90 * dp), int(h * .85))
    sh(f"input swipe {int(w * .8)} {y} {int(w * .2)} {y} 250")
    time.sleep(4)
    shot("28b-banner")
for i, lang in enumerate(("1", "3")):
    setp("int", "lang", lang)
    home()
    shot(f"29-bhasha-{lang}")
finish()
