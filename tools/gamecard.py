#!/usr/bin/env python3
"""JK Volleyball (test) ka card JK Store ki Profile me: level, rank, pichhle match. Game pehle se lagi aur ek baar khuli honi chahiye."""
import time
from phone import *

fresh()
home()
for _ in range(6):  # dheema emulator: splash hatne tak dabna kho jaata hai
    time.sleep(6)
    if shows("Tumhara naam"):
        break
    tap_desc("Profile")
del bad[:]
want("Tumhara naam", "Profile khula")
shot("card-1-profile")
for _ in range(14):
    if shows("Khel ka profile"):
        break
    swipe(.5, .75, .5, .4)
else:
    bad.append("Profile me khel ka hissa nahi dikha")
swipe(.5, .7, .5, .5)
shot("card-2-list")
want("JK Volleyball", "game ka naam")
tap_text("JK Volleyball")
time.sleep(4)
shot("card-3-match")
want("Pichhle match", "match ki list")
want("Jeet", "jeeta hua match")
want("Haar", "haara hua match")
alive()
finish()
