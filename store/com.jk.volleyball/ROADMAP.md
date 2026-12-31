# JK Volleyball: Roadmap & Feature List

Govind Park Society, Utran | Gujarati + Hindi

**Status, 31 Dec 2026:** test build 0.4.1, a native Android game (Godot 4.6, no WebView), about 107 MB. Full project: branch `jk-volleyball`.
Out of 100 features: **93 done, 6 partly done, 1 not started.** What is left needs something from outside the game; see below.

| Step | What | Status |
|---|---|---|
| 1 | One phone vs computer | ✅ Built |
| 2 | Same-WiFi room, 1 phone = 1 player | ✅ Built, needs a try on real phones |
| 3 | Online rooms, ranks, voice chat | ✅ Built, needs a try on real phones |

JK Store still lists the old WebView APK until the new one is approved.

---

## 🔎 Checked so far

- Every mode was played by a bot to its result without an error: 1 to 6 a side, time, cup, all daily rules, drills, tutorial
- Two copies of the game played one match with the same score on both, over WiFi, over the real internet, and over the slower second route; a friend who dropped out came back to his own place
- Android 14 emulator: menus, match, result, share sheet, gallery, reminder, an online room against another computer, and the invitation link opened in Chrome: it opened the game and joined a real room by itself. The widget's look was drawn there, but it was not placed on a home screen
- **Not checked yet:** a real phone (speed, heat, touch, sound), two real phones in one room, the microphone, a Bluetooth controller

## 🧩 What is left, and what it needs

| Feature | What it needs |
|---|---|
| 5. Real buildings | Photos or video of gate, road and plot |
| 35. Voice chat, 74. Controller | A try on real phones |
| 47. Shared progress with Cricket, Ludo, Car | The same change in those apps |
| 48. Clan, 50. Worldwide leaderboard, 56. Messages from friends | A small server of our own |
| 77. History in the JK Store profile | A change in JK Store |

Rooms use free public servers to let two phones find each other. They cost nothing, but nobody promises they will always be up. Everything sent through them is locked with the room code.

---

## 📋 100-Feature Master List

✅ done: 93 | 🟡 partly: 6 | ⬜ not started: 1 (checked against test build 0.4.1, 31 Dec 2026)

### 🎮 Core Game (1–25)
1. ✅ Gujarati + Hindi only (player names stay in English letters, as given)
2. ✅ 14-player roster, jersey numbers (JAY 26 main)
3. ✅ Player select before match
4. ✅ Random opponent team name
5. 🟡 Real Govind Park location (gate→road→plot) (gate, road with traffic, and plot are there; buildings stay approximate until real photos or video come)
6. ✅ Single-device vs Computer (Step 1)
7. ✅ Local Room multiplayer, 1 phone=1 player (Step 2) (the host sees nearby phones by itself; checked with two copies of the game on one computer, not yet on two phones)
8. ✅ Full Online multiplayer with rooms (Step 3) (phone to phone over the internet with a 5-letter code; if the network blocks that, a slower second route is used; relies on free public servers)
9. ✅ Govind Park 1 vs Govind Park 2 mode (against the computer, or with friends in a room)
10. ✅ Host controls who/how many play (host taps a name to change team, or splits at random; 1 to 6 a side; empty places can be filled by the computer)
11. ✅ Joystick — momentum-based movement
12. ✅ MOVE button — context Serve/Bump/Set/Smash
13. ✅ DIVE button — Dive/Pancake/Sprawl (dive, one-hand pancake, sprawl)
14. ✅ Settings — control on/off, camera, sensitivity (joystick on/off, speed and side, small button on/off, button size, timing ring, hints, camera, replay camera)
15. ✅ Manual + Random position select
16. ✅ Serve hold-charge + release
17. ✅ Timing-based hit (Perfect/Good/Miss) + shot variants (Tip, Roll shot, Power spike, Wipe) (perfect/good/miss, smash, tip, roll shot, points off the block's hands)
18. ✅ Real ball physics (gravity/arc, net collision)
19. ✅ Automatic footwork/positioning (split-step, shuffle, approach-run)
20. ✅ Automatic blocking (single/double/triple) + rotation rules (rotation; 1, 2 or 3 player blocks)
21. ✅ AI difficulty: Easy/Medium/Hard
22. ✅ Stamina system (tired legs run slower and jump lower)
23. ✅ Point-stage: freeze→slow-mo replay→banner→score count-up
24. ✅ Multi-angle replay + cinematic match-point camera (7 replay angles, match-point close-up)
25. ✅ Match rules: 25pts/set (win by 2), Best of 3, custom override (any number of points from 3 to 50, 1/3/5 sets, win by 2)

### 🌐 Modes & Atmosphere (26–35)
26. ✅ 2v2 Mini mode (smaller court, lower net)
27. ✅ Mix Mode + Custom Mix Mode (save preset) (players, gravity, net, power, jump, wind, block; up to 6 saved)
28. ✅ Time Attack mode (3 minutes)
29. ✅ Daily Challenge Modifier (a different rule and goal every day, +150 XP)
30. ✅ Weekend Bonus XP (double XP on Saturday and Sunday)
31. ✅ Beat-Your-Best (your own record becomes the goal)
32. ✅ Society League/Tournament bracket (8-team cup and 6-team league)
33. ✅ Crowd/bhid — shout, flags, random name-call (crowd shouts and calls players by name; both teams' supporters wave flags)
34. ✅ Day/night + weather variation + dynamic crowd scaling (day, evening, night; clear, cloud, rain, fog, wind; crowd grows during the match)
35. 🟡 Voice chat (mic) multiplayer (built into rooms, mic off until you turn it on; not yet tried with a real microphone)

### ✨ Premium / Customization (36–45)
36. ✅ Ball color/design (11 balls)
37. ✅ Jersey/kit theme (13 kits, plus your own colours)
38. ✅ Court theme (7 courts)
39. ✅ Net/pole + UI accent color (6)
40. ✅ Player Face/Look Editor (face, skin, hair, headband, height)
41. ✅ Custom jersey name/number
42. ✅ Victory fireworks/confetti (confetti; fireworks after dark)
43. ✅ Signature celebrations per player (15 celebrations, one per player)
44. ✅ Photo Mode (free camera, 5 looks, save and share)
45. ✅ Replay save/share + Replay Vault (up to 20 kept)

### 🏆 JK Pass — 100% Free (46–50)
46. ✅ XP from playing/winning + daily/weekly rewards
47. 🟡 Refer-a-Friend (dual unlock) + cross-game progress (Cricket/Ludo/Car/Volleyball) (refer-a-friend works; sharing progress with Cricket, Ludo and Car needs a change in those apps too)
48. 🟡 Tier Rank (Bronze→Diamond) + Streak bonus + Clan/Guild + Trophy Room (rank, streak and 18 trophies work; a clan is only your team name, logo and the friends you played with)
49. ✅ Season System: Season 1 (2027), 365-day, miss thaye to permanent gone (365 days from 1 January 2027, 50 steps, season items never come back)
50. 🟡 Legacy stats + Leaderboards + MVP highlight reel + Commentary voice (records, best moments and commentary work; the leaderboard is only among friends you have played with, a worldwide one needs a server)

### 🧩 Quality of Life (51–57)
51. ✅ Training/Practice Drills (serve accuracy, smash target) (serve, smash, receive, block)
52. ✅ Spectator Mode (in rooms, and computer vs computer)
53. ✅ Accessibility (button size, left/right joystick swap, colorblind mode) (colour-blind mode added)
54. ✅ Offline Support (practice vs computer works without internet)
55. ✅ First-time Tutorial (skippable) (8 lessons, can be skipped or repeated)
56. 🟡 Push Notifications (friend challenge, tournament reminder) (daily and season reminders are made on the phone; a message from a friend needs a server)
57. ✅ Quick Language Toggle (Gujarati ↔ Hindi) (in Settings)

### 🎬 More Extras (58–77)
58. ✅ Timeout — 1-2 per team per set (2 per set)
59. ✅ Substitution System (bring in bench players mid-match) (6 per set)
60. ✅ Coach Mode (tactical hints toggle) (tips from how you are really playing)
61. ✅ Home Screen Live Score Widget (last score, level, streak)
62. ✅ WhatsApp Invite Link (direct room-join) (a tap on the link opens the game and the room by itself; without the game, the page shows the code and what to do)
63. ✅ Floodlight Color Themes (night match) (6 colours)
64. ✅ Ball Trail Color Customization (8 trails)
65. ✅ Mini-map/Overhead Court View toggle
66. ✅ End-of-Set Huddle Animation
67. ✅ Real Surat Weather Sync (casual mode) (Open-Meteo, free)
68. ✅ Sound Pack Selection (crowd/commentary voice styles) (3 ground sounds, 3 commentary voices)
69. ✅ Match Recap Stat-Card (shareable scorecard image)
70. ✅ Friendly Wager (fake in-game currency, no real money) (game coins only)
71. ✅ Daily Login Calendar (streak visual)
72. ✅ Real-time Clock Sync (Surat local time in-game) (uses the phone's clock, not a server)
73. ✅ Quick Rematch Button
74. ✅ Bluetooth Controller Support (not yet tried with a real controller)
75. ✅ Cloud Save (progress restore on new phone) (a backup code, and Android's own backup)
76. ✅ Anti-cheat/Fair-play System (online) (the host's phone decides everything; impossible timing is marked)
77. ⬜ Match History Sync to JK Store Profile (match history is in the game; showing it in JK Store needs a change in JK Store)

### 🧑‍🏫 Head Coach Role (78–82)
78. ✅ Head Coach character (sideline figure)
79. ✅ Coach Timeout Boost (stamina/morale recovery)
80. ✅ Coach Voice Lines (motivational Gujarati shouts) (Gujarati, computer voice)
81. ✅ Choose Your Coach (multiple looks/personalities) (3 coaches)
82. ✅ Coach Substitution Suggestion

### 📺 DRS / Broadcast System (83–90)
83. ✅ DRS/Review System (in/out, net-touch, foot-fault review)
84. ✅ Multi-Camera Replay Angles (Hero-cam, Spider-cam, 360°, Line-cam) (corner, top, circling, line, player, net, back; can be changed during a replay)
85. ✅ Slow-motion Line-Call Replay (frame-by-frame zoom) (last 46 frames, one by one, down to the line)
86. ✅ Ball-Tracking Graphic (Hawk-Eye style, trajectory + landing marker)
87. ✅ Limited Reviews (per team, per set) (2 per set, kept if you were right)
88. ✅ "IN"/"OUT"/"Umpire's Call" Verdict Banner
89. ✅ Custom Camera Style (default replay cam in Settings) (in Settings)
90. ✅ Timeout Screen Display (huddle visual, countdown, coach tip, resume button)

### 🎁 Final Extras (91–100)
91. ✅ Emote Wheel (thumbs-up, clap, wave between rallies) (8 emotes)
92. ✅ Dynamic Difficulty Adjustment (bot self-balances to keep it fun) (choose "automatic" as the level)
93. ✅ Match of the Week (community highlight on JK Store) (shown when the owner fills `week.json` in this folder)
94. ✅ Custom Team Logo/Emblem Creator (4 shapes, 8 signs, on the flags, score and score card)
95. ✅ Wind Effect Toggle (outdoor realism) (the wind really moves the ball; can be turned off)
96. ✅ Post-Match Player Rating / MVP vote (rating out of 10 for all 12 players, match hero, your vote is saved)
97. ✅ Birthday Surprise (confetti on player's real birthday) (date in Settings; 500 coins)
98. ✅ In-app Feedback/Bug Report (WhatsApp or GitHub, with phone details)
99. ✅ Match Export as GIF
100. ✅ Practice Mode with Friend (no scoring, casual rally) (no points, in a room or alone)

---

## 📋 Pending Input From You

- [ ] Phone test of the new APK: speed, touch, sound, and a room with a second phone
- [ ] Real footage (video + photos) of Govind Park gate → road → plot
