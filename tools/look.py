#!/usr/bin/env python3
"""1.0.9: navi design, icon badalna, refresh ka character, card share, maintenance. Dark, bada akshar aur Gujarati bhi."""
import json, re, subprocess, threading, time
from xml.sax.saxutils import escape
from phone import *

fresh()
start()
time.sleep(3)
popup()
for k in ("mood", "z_story", "z_reels", "z_game", "z_mood", "z_pack", "z_top", "z_soon"):
    setp("boolean", k, None)
setp("int", "color", 0)
setp("boolean", "fest", None)
x = pref("jk").replace("</map>", '<boolean name="fest" value="false" />\n<string name="name">Jay</string>\n</map>')
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())


def tour(tag):
    home()
    time.sleep(4)
    shot(f"{tag}-1-home")
    swipe(.5, .75, .5, .35)
    shot(f"{tag}-2-home")
    tap_text(S)
    time.sleep(2)
    shot(f"{tag}-3-settings")
    swipe(.5, .8, .5, .3)
    shot(f"{tag}-4-settings")
    find_tap("Jaldi aayega") if S == "Settings" else None
    time.sleep(1.5)
    if S == "Settings" and "SoonActivity" not in sh("dumpsys activity activities | grep -m3 -i resumed"):
        bad.append("Settings ka aakhri card nahi khula")
    alive()
    home()
    tap_desc(P)
    time.sleep(3)
    shot(f"{tag}-5-profile")
    swipe(.5, .75, .5, .3)
    shot(f"{tag}-6-profile")
    sh("input keyevent 4")
    alive()


S, P = "Settings", "Profile"
tour("a")
app("Namoona A")
shot("a-7-app")
want("Install", "app page par button")
swipe(.5, .75, .5, .25)
swipe(.5, .75, .5, .25)
want("Install", "scroll ke baad bhi button")
shot("a-8-app-neeche")

# ek tap wale button
home()
tap_text("Settings")
time.sleep(1.5)
tap_text("Sirf Wi-Fi")
time.sleep(1)
if 'name="wifi_only" value="true"' not in pref("jk"):
    bad.append("Sirf Wi-Fi on nahi hua")
shot("b-quick")
tap_text("Sirf Wi-Fi")
tap_text("Dark")
time.sleep(4)
if 'name="theme" value="2"' not in pref("jk"):
    bad.append("Dark on nahi hua")
tour("dark")
app("Namoona A")
shot("dark-7-app")
setp("int", "theme", 1)

setp("int", "lang", 3)
S, P = "સેટિંગ", "પ્રોફાઇલ"
tour("gu")
setp("int", "lang", 0)
setp("int", "size", 3)
S, P = "Settings", "Profile"
tour("bada")
setp("int", "size", 1)

# refresh ka character: khinch kar roka hua
w, h = size()
for n in (1, 2, 3):
    setp("int", "puller", n)
    home()
    time.sleep(2)
    t = threading.Thread(target=lambda: sh(f"input swipe {w // 2} {int(h * .35)} {w // 2} {int(h * .8)} 3500"))
    t.start()
    time.sleep(3)
    shot(f"c-puller-{n}")
    t.join()
    time.sleep(.3)
    shot(f"c-puller-{n}-go")
alive()

# card ki photo
home()
tap_desc("Profile")
time.sleep(2)
find_tap("Card share karo")
time.sleep(4)
shot("d-share")
with open("shots/d-JK-Card.png", "wb") as f:
    f.write(adb("exec-out", f"run-as {PKG} cat cache/JK-Card.png").stdout)
if os.path.getsize("shots/d-JK-Card.png") < 20000:
    bad.append("card ki photo nahi bani")
sh("input keyevent 4")

# icon badalna: app band na ho, bahar jaate hi lage, naye icon se khule
home()
part("Dikhawat")
for _ in range(20):  # upar "Kaala" theme bhi hai, isliye pehle icon wali jagah tak
    if 'text="Store ka icon"' in xml() and len(re.findall('text="Tiranga"', xml())):
        break
    swipe(.5, .7, .5, .45)
find_tap("Tiranga")
time.sleep(2)
shot("e-icon-chuna")
want("Store ka icon", "icon chunne ke baad app khuli rahi")
now = lambda: re.findall(r"com\.jk\.store\.Icon\w+", sh(f"cmd package query-activities -a android.intent.action.MAIN -c android.intent.category.LAUNCHER {PKG}") + sh(f"cmd package resolve-activity --brief -c android.intent.category.LAUNCHER {PKG}"))
print("pehle", now())
sh("input keyevent 3")
time.sleep(9)
print("baad me", now(), 'icon_want' in pref("jk"))
if "icon_want" in pref("jk"):
    bad.append("bahar jaane par icon nahi laga")
home()
time.sleep(3)
want("My apps", "naye icon se app khuli")
if "com.jk.store.IconFlag" not in now():
    bad.append("naya icon launcher me nahi")
alive()

# maintenance
def shut(o):
    sh(f"am force-stop {PKG}")
    time.sleep(.5)
    x = re.sub(r"\n?\s*<string name=\"test_shut\">.*?</string>", "", pref("jk"), flags=re.S)
    x = x.replace("</map>", f'<string name="test_shut">{escape(json.dumps(o))}</string>\n</map>')
    adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())
    start()
    time.sleep(10)


shut({"on": True, "until": "", "en": "", "gu": "", "hi": ""})
want("JK Store me kaam chal raha hai", "maintenance")
shot("f-band")
shut({"on": True, "until": "2020-01-01 10:00", "en": "x"})
if shows("JK Store me kaam chal raha hai"):
    bad.append("samay nikalne par bhi band raha")
shut({"on": False})
want("My apps", "maintenance khatam")
alive()
finish()
