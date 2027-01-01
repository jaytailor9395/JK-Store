#!/usr/bin/env python3
"""Settings ke andar ke saare page: navi design, on/off, vikalp, theme. Dark, Gujarati aur bada akshar bhi."""
import time
from phone import *

fresh()
start()
time.sleep(3)
popup()

PAGES = ["Security aur App Health", "Updates aur download", "Notifications", "Dikhawat", "Festival", "Suraksha", "App log", "Madad", "Jaankari", "Jaldi aayega"]


def tour(tag, pages, deep=()):
    for i, p in enumerate(pages):
        home()
        part(p)
        time.sleep(1)
        shot(f"{tag}-{i:02d}a")
        for k in range(4 if p in deep else 1):
            swipe(.5, .8, .5, .25)
            time.sleep(.6)
            shot(f"{tag}-{i:02d}{'bcdef'[k]}")
        alive()


def saved(key, kind, value, what):
    time.sleep(1)
    if f'name="{key}" value="{value}"' not in pref("jk"):
        bad.append(f"{what}: {key} {value} nahi hua")


tour("a", PAGES, ("Dikhawat",))

# saamne wale vikalp, on/off aur neeche se uthta panna
home()
part("Updates aur download")
find_tap("3")
saved("together", "int", 2, "saamne wala vikalp")
find_tap("Data saver")
saved("saver", "boolean", "true", "on")
shot("b-chuna")
find_tap("Data saver")
saved("saver", "boolean", "false", "off")
home()
part("Dikhawat")
find_tap("Font")
time.sleep(1.5)
shot("b-panna")
tap_text("Kitab jaisa")
time.sleep(4)
saved("font", "int", 2, "panna")
shot("b-font")
setp("int", "font", 0)
home()
part("Dikhawat")
find_tap("Font")
time.sleep(1.5)
sh("input keyevent 4")
time.sleep(1)
want("Font", "Back se sirf panna band")
home()
part("Dikhawat")
find_tap("Kaala")
time.sleep(4)
saved("theme", "int", 3, "theme")
shot("b-kaala")
setp("int", "theme", 1)

# andar ke bhi andar
for n, (p, t) in enumerate((("Madad", "Help aur documentation"), ("Madad", "Community"), ("Jaankari", "About JK Store"), ("Jaankari", "Privacy Policy"))):
    home()
    part(p)
    find_tap(t)
    time.sleep(2)
    shot(f"c-{n}")
    alive()

setp("int", "theme", 2)
tour("dark", ["Updates aur download", "Dikhawat", "Suraksha", "Security aur App Health", "Jaankari", "Jaldi aayega"])
setp("int", "theme", 1)
setp("int", "size", 3)
tour("bada", ["Updates aur download", "Dikhawat", "Notifications", "Security aur App Health"], ("Updates aur download", "Dikhawat"))
setp("int", "size", 1)
setp("int", "lang", 3)
home()
part("દેખાવ", "સેટિંગ")
shot("gu-0")
for k in range(2):
    swipe(.5, .8, .5, .25)
    shot(f"gu-{k + 1}")
alive()
finish()
