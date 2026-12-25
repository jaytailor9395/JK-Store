#!/usr/bin/env python3
"""Version history ka alag page: khulta hai, patti khulti band hoti hai, dark me bhi theek."""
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
    want("Version 1.0", "poori list")
    tap_text("Version 1.1")
    time.sleep(1.5)
    shot(f"v{n}-3-open")
    want("Dark theme", "patti khuli")
    sh("input keyevent 4")
    time.sleep(1.5)
    want("Downloads", "wapas app page par")
alive()
finish()
