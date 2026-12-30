# JK Volleyball: Roadmap & Feature List

Govind Park Society, Utran | Gujarati + Hindi

**Status, 31 Dec 2026:** test build 0.3.0, a native Android game (Godot 4.6, no WebView), about 90 MB. Full project: branch `jk-volleyball`.
Out of 100 features: **29 done, 5 partly done, 66 not started.** Only Step 1 is playable, and it is not finished.

| Step | What | Status |
|---|---|---|
| 1 | One phone vs computer | 🟡 Playable, items below still left |
| 2 | Same-WiFi room, 1 phone = 1 player | ⬜ Not started |
| 3 | Online rooms, ranks, voice chat | ⬜ Not started |

The earlier WebView version is dropped: it was 1 vs 1, in English, and its SMASH was aimed at the player's own court. This file used to call Step 1 "complete"; that was wrong. JK Store still lists that old APK until the new one is approved.

---

## 🔎 Checked so far

- Full matches by simulation: none got stuck; easy, normal and hard differ clearly
- Android 14 emulator: menu, gate, serve, receive, set, smash, point, Home and back
- **Not checked yet:** a real phone (speed, heat, touch feel, sound)

---

## 1️⃣ Finish Step 1 (next, in this order)

- [ ] Fixes from the owner's phone test
- [ ] Road outside the gate, and real buildings once photos or video come
- [ ] Stamina, timeout, substitution
- [ ] New APK in JK Store in place of the old one, with automatic patches kept separate from new versions

Done in 0.3.0: supporters' flags, triple block, roll shot, pancake and sprawl, custom points, joystick and control options, match-point camera, new replay angles, weather, tutorial, ratings and votes. Also fixed: fast balls often slipped past a dive because of a one-frame timing error.

## 2️⃣ Same-WiFi room

- [ ] 1 phone = 1 player, every person plays their own player, no computer play
- [ ] Govind Park 1 vs Govind Park 2
- [ ] Host decides who and how many play, by hand or at random

## 3️⃣ Online

- [ ] Rooms with invite link, day and night from an India-based server clock
- [ ] Ranks, seasons, voice chat, fair-play checks

## 4️⃣ After that

- [ ] JK Pass, customization, DRS, coach, extra modes and the rest of the list below

---

## 📋 100-Feature Master List

✅ done: 29 | 🟡 partly: 5 | ⬜ not started: 66 (checked against test build 0.3.0, 31 Dec 2026)

### 🎮 Core Game (1–25)
1. ✅ Gujarati + Hindi only (player names stay in English letters, as given)
2. ✅ 14-player roster, jersey numbers (JAY 26 main)
3. ✅ Player select before match
4. ✅ Random opponent team name
5. 🟡 Real Govind Park location (gate→road→plot) (gate and plot are there, no road; buildings are approximate until real photos come)
6. ✅ Single-device vs Computer (Step 1)
7. ⬜ Local Room multiplayer, 1 phone=1 player (Step 2)
8. ⬜ Full Online multiplayer with rooms (Step 3)
9. ⬜ Govind Park 1 vs Govind Park 2 mode
10. ⬜ Host controls who/how many play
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
22. ⬜ Stamina system
23. ✅ Point-stage: freeze→slow-mo replay→banner→score count-up
24. ✅ Multi-angle replay + cinematic match-point camera (7 replay angles, match-point close-up)
25. ✅ Match rules: 25pts/set (win by 2), Best of 3, custom override (any number of points from 3 to 50, 1/3/5 sets, win by 2)

### 🌐 Modes & Atmosphere (26–35)
26. ⬜ 2v2 Mini mode
27. ⬜ Mix Mode + Custom Mix Mode (save preset)
28. ⬜ Time Attack mode
29. ⬜ Daily Challenge Modifier
30. ⬜ Weekend Bonus XP
31. ⬜ Beat-Your-Best
32. ⬜ Society League/Tournament bracket
33. ✅ Crowd/bhid — shout, flags, random name-call (crowd shouts and calls players by name; both teams' supporters wave flags)
34. ✅ Day/night + weather variation + dynamic crowd scaling (day, evening, night; clear, cloud, rain, fog, wind; crowd grows during the match)
35. ⬜ Voice chat (mic) multiplayer

### ✨ Premium / Customization (36–45)
36. ⬜ Ball color/design
37. ⬜ Jersey/kit theme
38. ⬜ Court theme
39. ⬜ Net/pole + UI accent color
40. ⬜ Player Face/Look Editor
41. ⬜ Custom jersey name/number
42. ⬜ Victory fireworks/confetti
43. ⬜ Signature celebrations per player
44. ⬜ Photo Mode
45. ⬜ Replay save/share + Replay Vault

### 🏆 JK Pass — 100% Free (46–50)
46. ⬜ XP from playing/winning + daily/weekly rewards
47. ⬜ Refer-a-Friend (dual unlock) + cross-game progress (Cricket/Ludo/Car/Volleyball)
48. ⬜ Tier Rank (Bronze→Diamond) + Streak bonus + Clan/Guild + Trophy Room
49. ⬜ Season System: Season 1 (2027), 365-day, miss thaye to permanent gone
50. ⬜ Legacy stats + Leaderboards + MVP highlight reel + Commentary voice

### 🧩 Quality of Life (51–57)
51. ⬜ Training/Practice Drills (serve accuracy, smash target)
52. ⬜ Spectator Mode
53. 🟡 Accessibility (button size, left/right joystick swap, colorblind mode) (button size and joystick side; no colour-blind mode)
54. ✅ Offline Support (practice vs computer works without internet)
55. ✅ First-time Tutorial (skippable) (8 lessons, can be skipped or repeated)
56. ⬜ Push Notifications (friend challenge, tournament reminder)
57. ✅ Quick Language Toggle (Gujarati ↔ Hindi) (in Settings)

### 🎬 More Extras (58–77)
58. ⬜ Timeout — 1-2 per team per set
59. ⬜ Substitution System (bring in bench players mid-match)
60. ⬜ Coach Mode (tactical hints toggle)
61. ⬜ Home Screen Live Score Widget
62. ⬜ WhatsApp Invite Link (direct room-join)
63. ⬜ Floodlight Color Themes (night match)
64. ⬜ Ball Trail Color Customization
65. ⬜ Mini-map/Overhead Court View toggle
66. ⬜ End-of-Set Huddle Animation
67. ⬜ Real Surat Weather Sync (casual mode)
68. ⬜ Sound Pack Selection (crowd/commentary voice styles)
69. ⬜ Match Recap Stat-Card (shareable scorecard image)
70. ⬜ Friendly Wager (fake in-game currency, no real money)
71. ⬜ Daily Login Calendar (streak visual)
72. ✅ Real-time Clock Sync (Surat local time in-game) (uses the phone's clock, not a server)
73. ✅ Quick Rematch Button
74. ⬜ Bluetooth Controller Support
75. ⬜ Cloud Save (progress restore on new phone)
76. ⬜ Anti-cheat/Fair-play System (online)
77. ⬜ Match History Sync to JK Store Profile

### 🧑‍🏫 Head Coach Role (78–82)
78. ⬜ Head Coach character (sideline figure)
79. ⬜ Coach Timeout Boost (stamina/morale recovery)
80. ⬜ Coach Voice Lines (motivational Gujarati shouts)
81. ⬜ Choose Your Coach (multiple looks/personalities)
82. ⬜ Coach Substitution Suggestion

### 📺 DRS / Broadcast System (83–90)
83. ⬜ DRS/Review System (in/out, net-touch, foot-fault review)
84. ✅ Multi-Camera Replay Angles (Hero-cam, Spider-cam, 360°, Line-cam) (corner, top, circling, line, player, net, back; can be changed during a replay)
85. 🟡 Slow-motion Line-Call Replay (frame-by-frame zoom) (slow line camera on close balls; no frame-by-frame zoom)
86. ⬜ Ball-Tracking Graphic (Hawk-Eye style, trajectory + landing marker)
87. ⬜ Limited Reviews (per team, per set)
88. 🟡 "IN"/"OUT"/"Umpire's Call" Verdict Banner (IN/OUT shown in the line replay only)
89. ✅ Custom Camera Style (default replay cam in Settings) (in Settings)
90. ⬜ Timeout Screen Display (huddle visual, countdown, coach tip, resume button)

### 🎁 Final Extras (91–100)
91. ⬜ Emote Wheel (thumbs-up, clap, wave between rallies)
92. ⬜ Dynamic Difficulty Adjustment (bot self-balances to keep it fun)
93. ⬜ Match of the Week (community highlight on JK Store)
94. ⬜ Custom Team Logo/Emblem Creator
95. 🟡 Wind Effect Toggle (outdoor realism) (wind moves trees, flags and dust; it does not move the ball)
96. ✅ Post-Match Player Rating / MVP vote (rating out of 10 for all 12 players, match hero, your vote is saved)
97. ⬜ Birthday Surprise (confetti on player's real birthday)
98. ⬜ In-app Feedback/Bug Report
99. ⬜ Match Export as GIF
100. ⬜ Practice Mode with Friend (no scoring, casual rally)

---

## 📋 Pending Input From You

- [ ] Phone test of the new APK
- [ ] Real footage (video + photos) of Govind Park gate → road → plot
