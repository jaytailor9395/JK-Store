#!/usr/bin/env python3
"""History ka alag page: Updates aur Patches do alag list, patti khulti band hoti hai, dark me bhi theek."""
import time
from phone import *

fresh()
for n in range(2):
    if n:
        sh("cmd uimode night yes")
    app("Namoona C")
    shot(f"v{n}-1-app")
    find_tap("Version history")
    time.sleep(4)
    shot(f"v{n}-2-list")
    want("Updates (4)", "do list")
    want("Version 1.0", "poori list")
    tap_text("Version 1.1")
    time.sleep(1.5)
    shot(f"v{n}-3-open")
    want("- Dark theme" if shows("- Dark theme") else "Dark theme", "patti khuli")
    tap_text("Patches (2)")
    time.sleep(1.5)
    shot(f"v{n}-4-patch")
    want("Patch 2", "patch list")
    want("- Second small fix", "naya patch khula hua")
    if shows("Version 1.0"):
        bad.append("patch ki list me version bhi dikha")
    tap_text("Patch 1")
    time.sleep(1.5)
    want("- First small fix", "purana patch khula")
    sh("input keyevent 4")
    time.sleep(1.5)
    want("Downloads", "wapas app page par")
alive()
finish()
