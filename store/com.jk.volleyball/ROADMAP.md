# JK Volleyball: Roadmap & Feature List

Govind Park Society, Utran | Gujarati + Hindi
Status (31 Dec 2026): the game was rebuilt from zero as a native Android game (Godot 4.6, no WebView). Full project: branch `jk-volleyball`. Test APK 0.2.1 (`com.jk.volleyball.test`, about 90 MB), waiting for the owner's check on his phone.

The earlier WebView/Three.js version is dropped. It was 1 vs 1, in English, and its SMASH was aimed at the player's own court, so it could hardly be won. JK Store still lists that old APK until the new one is approved.

---

## ✅ In the new game

- [x] 6 vs 6 with real positions, rotation and match rules: three touches, net and out calls, win by 2; 1 set to 15, best of 3 to 15, or best of 5 to 25
- [x] Play against the computer: easy, normal, hard; 6 opponent teams (Amroli, Mota Varachha, Katargam, Adajan, Rander, Dabholi)
- [x] Timing controls: hold and release for the serve; tap when the ring closes for receive, set, smash and block; second button for dive, tip, dump and serve type; joystick to aim, choose the hitter and move
- [x] Control the whole team, or only one player
- [x] 14 Govind Park players, team picker, JAY 26 as captain
- [x] Realistic people with motion-captured movement; hands meet the ball
- [x] Govind Park plot: gate, buildings, trees, crowd, umpire; morning, noon, evening and floodlit night, or the current Surat time
- [x] Slow motion and replay cameras
- [x] Crowd, claps, dhol, whistle, ball sounds and Hindi umpire voice
- [x] Gujarati and Hindi, hints during play, pause menu, settings (graphics, camera, sound, replay, vibration)
- [x] Graphics chosen from the phone's graphics chip, and lowered by itself if the phone is slow

## 🔎 Checked

- Rules and computer play: full matches run by simulation, none got stuck
- Android 14 emulator: opens, menus, gate, serve, receive, set, smash, point, Home and back
- Not yet checked: a real phone (speed, heat, touch feel, sound level)

## ⬜ Next

- [ ] Fixes from the owner's phone test
- [ ] Put the new APK in JK Store in place of the old one
- [ ] Real photos or video of the plot, to match the buildings and gate exactly
- [ ] Same-WiFi room, 1 phone = 1 player, Govind Park 1 vs Govind Park 2
- [ ] Online rooms, ranks, voice chat
- [ ] The rest of the list below

---

## 📋 100-Feature Master List

### 🎮 Core Game (1–25)
1. Gujarati + Hindi only
2. 14-player roster, jersey numbers (JAY 26 main)
3. Player select before match
4. Random opponent team name
5. Real Govind Park location (gate→road→plot)
6. Single-device vs Computer (Step 1)
7. Local Room multiplayer, 1 phone=1 player (Step 2)
8. Full Online multiplayer with rooms (Step 3)
9. Govind Park 1 vs Govind Park 2 mode
10. Host controls who/how many play
11. Joystick — momentum-based movement
12. MOVE button — context Serve/Bump/Set/Smash
13. DIVE button — Dive/Pancake/Sprawl
14. Settings — control on/off, camera, sensitivity
15. Manual + Random position select
16. Serve hold-charge + release
17. Timing-based hit (Perfect/Good/Miss) + shot variants (Tip, Roll shot, Power spike, Wipe)
18. Real ball physics (gravity/arc, net collision)
19. Automatic footwork/positioning (split-step, shuffle, approach-run)
20. Automatic blocking (single/double/triple) + rotation rules
21. AI difficulty: Easy/Medium/Hard
22. Stamina system
23. Point-stage: freeze→slow-mo replay→banner→score count-up
24. Multi-angle replay + cinematic match-point camera
25. Match rules: 25pts/set (win by 2), Best of 3, custom override

### 🌐 Modes & Atmosphere (26–35)
26. 2v2 Mini mode
27. Mix Mode + Custom Mix Mode (save preset)
28. Time Attack mode
29. Daily Challenge Modifier
30. Weekend Bonus XP
31. Beat-Your-Best
32. Society League/Tournament bracket
33. Crowd/bhid — shout, flags, random name-call
34. Day/night + weather variation + dynamic crowd scaling
35. Voice chat (mic) multiplayer

### ✨ Premium / Customization (36–45)
36. Ball color/design
37. Jersey/kit theme
38. Court theme
39. Net/pole + UI accent color
40. Player Face/Look Editor
41. Custom jersey name/number
42. Victory fireworks/confetti
43. Signature celebrations per player
44. Photo Mode
45. Replay save/share + Replay Vault

### 🏆 JK Pass — 100% Free (46–50)
46. XP from playing/winning + daily/weekly rewards
47. Refer-a-Friend (dual unlock) + cross-game progress (Cricket/Ludo/Car/Volleyball)
48. Tier Rank (Bronze→Diamond) + Streak bonus + Clan/Guild + Trophy Room
49. Season System: Season 1 (2027), 365-day, miss thaye to permanent gone
50. Legacy stats + Leaderboards + MVP highlight reel + Commentary voice

### 🧩 Quality of Life (51–57)
51. Training/Practice Drills (serve accuracy, smash target)
52. Spectator Mode
53. Accessibility (button size, left/right joystick swap, colorblind mode)
54. Offline Support (practice vs computer works without internet)
55. First-time Tutorial (skippable)
56. Push Notifications (friend challenge, tournament reminder)
57. Quick Language Toggle (Gujarati ↔ Hindi)

### 🎬 More Extras (58–77)
58. Timeout — 1-2 per team per set
59. Substitution System (bring in bench players mid-match)
60. Coach Mode (tactical hints toggle)
61. Home Screen Live Score Widget
62. WhatsApp Invite Link (direct room-join)
63. Floodlight Color Themes (night match)
64. Ball Trail Color Customization
65. Mini-map/Overhead Court View toggle
66. End-of-Set Huddle Animation
67. Real Surat Weather Sync (casual mode)
68. Sound Pack Selection (crowd/commentary voice styles)
69. Match Recap Stat-Card (shareable scorecard image)
70. Friendly Wager (fake in-game currency, no real money)
71. Daily Login Calendar (streak visual)
72. Real-time Clock Sync (Surat local time in-game)
73. Quick Rematch Button
74. Bluetooth Controller Support
75. Cloud Save (progress restore on new phone)
76. Anti-cheat/Fair-play System (online)
77. Match History Sync to JK Store Profile

### 🧑‍🏫 Head Coach Role (78–82)
78. Head Coach character (sideline figure)
79. Coach Timeout Boost (stamina/morale recovery)
80. Coach Voice Lines (motivational Gujarati shouts)
81. Choose Your Coach (multiple looks/personalities)
82. Coach Substitution Suggestion

### 📺 DRS / Broadcast System (83–90)
83. DRS/Review System (in/out, net-touch, foot-fault review)
84. Multi-Camera Replay Angles (Hero-cam, Spider-cam, 360°, Line-cam)
85. Slow-motion Line-Call Replay (frame-by-frame zoom)
86. Ball-Tracking Graphic (Hawk-Eye style, trajectory + landing marker)
87. Limited Reviews (per team, per set)
88. "IN"/"OUT"/"Umpire's Call" Verdict Banner
89. Custom Camera Style (default replay cam in Settings)
90. Timeout Screen Display (huddle visual, countdown, coach tip, resume button)

### 🎁 Final Extras (91–100)
91. Emote Wheel (thumbs-up, clap, wave between rallies)
92. Dynamic Difficulty Adjustment (bot self-balances to keep it fun)
93. Match of the Week (community highlight on JK Store)
94. Custom Team Logo/Emblem Creator
95. Wind Effect Toggle (outdoor realism)
96. Post-Match Player Rating / MVP vote
97. Birthday Surprise (confetti on player's real birthday)
98. In-app Feedback/Bug Report
99. Match Export as GIF
100. Practice Mode with Friend (no scoring, casual rally)

---

## 📋 Pending Input From You

- [ ] Phone test of the new APK
- [ ] Real footage (video + photos) of Govind Park gate → road → plot
