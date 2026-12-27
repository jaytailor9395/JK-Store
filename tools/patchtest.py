#!/usr/bin/env python3
"""JK Store ka patch asli Android par: lagna, yaad rehna, nakli rukna, wapas hatna, crash par khud hatna."""
import json, os, re, subprocess, sys, time
from xml.sax.saxutils import escape
import phone
from phone import *
import patch

CODE = int(re.search(r"versionCode (\d+)", open("app/build.gradle").read()).group(1))
if "again" in sys.argv:
    time.sleep(60)
    adb("wait-for-device")
    adb("uninstall", PKG)
if not os.path.exists("/tmp/debug.p12"):  # test APK jis key se bani, patch bhi usi se
    home_ = os.path.expanduser("~")
    where = next(p for p in (f"{os.environ.get('ANDROID_USER_HOME', '')}/debug.keystore", f"{os.environ.get('XDG_CONFIG_HOME', home_ + '/.config')}/.android/debug.keystore", f"{home_}/.android/debug.keystore") if os.path.exists(p))
    subprocess.run(["keytool", "-importkeystore", "-srckeystore", where, "-srcstorepass", "android",
                    "-destkeystore", "/tmp/debug.p12", "-deststoretype", "PKCS12", "-deststorepass", "android"], check=True)
print(adb("install", "-r", "app/build/outputs/apk/debug/app-debug.apk").stdout.decode())
adb("logcat", "-c")
adb("logcat", "-b", "crash", "-c")
sh("svc wifi enable; cmd wifi connect-network AndroidWifi open")
time.sleep(15)

FULL = {"words": {"Settings": ["Pasand", "Choices", "", ""], "Naam, aasman aur aaj ka inaam": ["Patch wala lakhan", "", "", ""]},
        "colors": {"accent": ["#0E6E78", "#6CD0DB"]}, "normal": {"z_mood": True, "z_pack": True}, "off": ["z_check", "z_pack"],
        "news": [["Patch ki pehli line", "First line", "", ""]]}
assert not patch.check(FULL), patch.check(FULL)


def give(n, d, spoil=False, code=CODE):
    e = patch.envelope(d, code, n, "/tmp/debug.p12", "android")
    if spoil:
        e["data"] = e["data"].replace("Pasand", "Nakli!")
    sh(f"am force-stop {PKG}")
    time.sleep(.5)
    x = re.sub(r"\n?\s*<string name=\"test_patch\">.*?</string>", "", pref("jk"), flags=re.S)
    x = x.replace("</map>", f'<string name="test_patch">{escape(json.dumps([e]))}</string>\n</map>')
    adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())
    start()
    time.sleep(12)


def saved():
    try:
        return json.loads(sh(f"run-as {PKG} cat files/patch.json"))["patch"]
    except ValueError:
        return 0


def expect(n, why):
    if saved() != n:
        bad.append(f"{why}: patch {saved()} hai, {n} hona tha")


start()
tap_text("Continue") or bad.append("Continue nahi mila")
time.sleep(4)
tap_text("Allow")
time.sleep(3)
popup()
want("Settings", "patch se pehle")
shot("01-pehle")
sh(f"am force-stop {PKG}")

give(1, FULL)
expect(1, "pehla patch")
want("Pasand", "patch ka shabd bina dobara khole")
want("Mood", "patch se chalu hissa")
x = xml()
if 'text="App pack"' in x or 'text="APK check"' in x:
    bad.append("patch se band hissa dikha")
shot("02-patch-1")
alive()

part("Dikhawat", tab="Pasand")
find_tap("Patch wala lakhan")
shot("03-dikhawat")
back()
part("Updates aur download", tab="Pasand")
for _ in range(5):
    if shows("Patch"):
        break
    swipe(.5, .7, .5, .45)
want("Patch", "Settings me patch")
if f"Patch 1" not in xml():
    bad.append("Settings me Patch 1 nahi")
shot("04-updates")
home()
want("Pasand", "dobara kholne par")
part("Jaankari", tab="Pasand")
find_tap("Kya naya hai")
time.sleep(2)
want("Patch ki pehli line", "Kya naya hai")
shot("05-naya")

give(2, FULL, spoil=True)
expect(1, "nakli patch ruka")
give(2, FULL, code=CODE + 1)
expect(1, "doosre version ka patch ruka")
give(1, {})
expect(1, "purana number ruka")
want("Pasand", "purana patch chalta raha")

give(2, {})
expect(2, "khaali patch")
want("Settings", "sab wapas pehle jaisa")
if 'text="Mood"' in xml():
    bad.append("khaali patch ke baad bhi Mood dikha")
shot("06-wapas")
alive()

give(3, FULL)
expect(3, "teesra patch")
for i in range(2):  # khulte hi crash, do baar
    sh(f"am force-stop {PKG}")
    sh(f"monkey -p {PKG} -c android.intent.category.LAUNCHER 1")
    time.sleep(7)
    print(sh(f"am crash {PKG}"))
    time.sleep(4)
print(pref("jk")[-600:])
expect(0, "2 crash ke baad patch hata")
adb("logcat", "-b", "crash", "-c")
sh("am broadcast -a android.intent.action.CLOSE_SYSTEM_DIALOGS")
start()
time.sleep(12)
expect(0, "kharab patch dobara nahi laga")
want("Settings", "crash ke baad app theek")
shot("07-crash-ke-baad")
alive()

print("GALTI:", bad)
sys.exit(1 if bad else 0)
