#!/usr/bin/env python3
"""1.0.10: aane wali app Home par, trailer aur photo ke saath. Asli store ki list se, naye phone jaisi setting par."""
import re, time
from phone import *

N = "JK Tennis"
fresh()
start()
time.sleep(3)
popup()
for k in ("mood", "z_story", "z_reels", "z_game", "z_mood", "z_pack", "z_top", "z_soon"):
    setp("boolean", k, None)  # kisi ne kuch nahi chheda
x = pref("jk").replace("</map>", '<string name="test_list">store/apps.json</string>\n</map>')
adb("shell", f"run-as {PKG} sh -c 'cat > shared_prefs/jk.xml'", input=x.replace("\r", "").encode())


def look(tag):
    """Home par card tak jao."""
    home()
    time.sleep(8)
    for _ in range(14):
        m = re.search(r'text="' + N + r'"[^>]*bounds="\[\d+,(\d+)\]\[\d+,(\d+)\]"', xml())
        if m and size()[1] * .3 < int(m.group(1)) < size()[1] * .75:
            shot(f"{tag}-home")
            return True
        swipe(.5, .65, .5, .45)
    bad.append(f"{tag}: home par {N} nahi")
    shot(f"{tag}-nahi")
    return False


if look("a"):
    want("Coming soon", "home ka card")
    if tap_desc(N + ": Trailer dekho"):
        time.sleep(15)
        shot("b-trailer")
        x = xml()
        if "ShotsActivity" not in sh("dumpsys activity activities | grep -m3 -i resumed"):
            bad.append("trailer nahi khula")
        if "Trailer nahi chala" in x or f'text="{N}"' not in x:
            bad.append("trailer chala nahi")
        time.sleep(5)
        shot("b-trailer-2")
        sh("input keyevent 4")
        time.sleep(2)
    tap_text(N)
    time.sleep(6)
    want("Aage kya aayega", "card se page")
    shot("c-page")
    if find_desc("Screenshot 1"):
        time.sleep(5)
        want("1 / 5", "photo poori screen")
        shot("d-photo")
        sh("input keyevent 4")
        time.sleep(1.5)
    find_tap("Aaye tab batana")
    time.sleep(1.5)
    want("✓ Aate hi batayenge", "yaad ka button")
    shot("e-page-neeche")
alive()

setp("int", "theme", 2)
setp("int", "lang", 3)
look("dark-gu")
setp("int", "theme", 1)
setp("int", "lang", 0)

setp("boolean", "z_soon", "false")
home()
time.sleep(5)
for _ in range(10):
    if f'text="{N}"' in xml():
        bad.append("band karne par bhi home par dikha")
        break
    swipe(.5, .7, .5, .4)
finish()
