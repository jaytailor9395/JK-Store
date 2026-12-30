# JK Volleyball — Roadmap & Feature List

Govind Park Society, Utran | Gujarati + Hindi only
Status: Step 1 core gameplay is COMPLETE and live — real playable prototype, full control/match loop

---

## ✅ Done

- [x] Real location research (Govind Park gate/road/plot — Google Maps/OSM)
- [x] 14-player roster finalized (names + jersey numbers), JAY (26) as main character
- [x] Cinematic trailer (`JK_Volleyball_Trailer.mp4`)
- [x] Gameplay-idea video (`JK_Volleyball_vs_Computer.mp4`) — PBR realistic materials, glassy joystick/button HUD
- [x] Control layout finalized: Joystick + MOVE/SERVE + DIVE + ⚙ Settings
- [x] Full 100-feature list finalized (below)
- [x] Build order agreed: Step 1 (vs computer) → Step 2 (local room) → Step 3 (online)
- [x] Step 1 real playable prototype — live, interactive (not a video): real momentum-based joystick movement, hold-to-charge SERVE, context HIT button, real ball gravity physics, net-fault detection, point scoring/reset, basic computer bot opponent
- [x] Prototype visuals upgraded to full trailer-quality: real Govind Park court/buildings/net/floodlights/umpire stand, JAY's real textured jersey character and the computer squad, proper day lighting/sky/shadows (first pass used placeholder capsule characters — replaced after feedback)
- [x] MOVE button now real 3-touch volleyball sequence: BUMP → SET → SMASH (auto-advances per touch, resets on side change), both for JAY and the bot
- [x] Point-stage freeze (movement locked on point/net-fault), score pop animation, match rules — first to 15 wins the set, WINS banner + tap-to-restart flow

- [x] Slow-motion replay camera on point/net-fault — ball bounces in slow-mo with a close-up camera cut before score registers
- [x] AI difficulty levels — Easy/Normal/Hard, toggle via ⚙ Settings panel (changes bot reaction speed + reach)

- [x] DIVE button now functional: lunges JAY toward the ball (or joystick direction) with extended reach, can save balls just out of normal range; on cooldown between dives
- [x] Best of 3 sets — first to 15 wins a set, first to 2 sets wins the match; live "Sets X-Y" line under the scoreboard

- [x] Lobby screen on load (JK VOLLEYBALL title, match format, PLAY button) and a proper Result screen on match end (winner, final sets + set score, PLAY AGAIN button) — replaces the old inline-banner-only flow

- [x] Player select screen — choose any of the 14 roster players before PLAY; correct jersey color/number/name-tag reflects live in-game
- [x] Settings panel complete: AI difficulty (Easy/Normal/Hard), camera distance (Near/Normal/Far), joystick sensitivity slider, DIVE button on/off toggle
- [x] Random opponent team name each match (Amroli Warriors, Mota Varachha Kings, Utran Tigers, Surat Smashers, Rander Raiders, Katargam Champions) — shown in lobby, scoreboard, banners, result screen

**Step 1 core is now feature-complete**: Lobby → Player Select → Play (joystick, real BUMP/SET/SMASH, SERVE, DIVE, bot AI with difficulty, slow-mo replay, Best-of-3 match rules, Settings) → Result screen → Play Again.

- [x] Real installable Android APK — `android/jk-volleyball/` is a native WebView-wrapper project (fullscreen, landscape-locked, bundled game assets, no internet needed); `.github/workflows/android-volleyball.yml` auto-builds a debug APK and publishes it as a GitHub Release on every push to that folder (or manual run). First build delivered and installed for playtesting. Note: this wraps the same Three.js/WebGL Step 1 build used in the browser artifact — not yet a from-scratch native engine port.
- [x] Fixed fake/flat ball physics — was using arbitrary fixed vertical velocity per shot (ignored real distance/time), causing unrealistic near-straight-line ball movement. Rewrote as proper ballistic projectile math (velocity solved from start/target/flight-time under gravity) for SERVE, BUMP, SET and SMASH, each with its own realistic arc height + speed. Increased gravity for a snappier, more game-like arc. Added ball spin rotation and a motion trail (reusing existing glow-sprite trail asset) for visual readability.
- [x] Fixed "feels fake/dead" complaint — game had **zero sound** and a hidden animation bug: the idle pose was being re-applied every single frame, so action poses (wind-up, bump, set, smash, dive) got stomped almost instantly and barely showed. Added: synthesized sound effects (serve whistle, per-shot-type hit sounds, ball bounce, net buzz, point cheer, match-win fanfare, UI clicks — all generated with WebAudio, no asset files, keeps APK tiny) + a real pose-blending system so action poses hold and smoothly ease in/out instead of snapping.

## 🔄 In Progress

- [ ] Playtesting / feel polish on the current Step 1 build before moving to Step 2

## ⬜ Pending — Step 2 (Local Room) / Step 3 (Online)

- [ ] Same-WiFi multiplayer, 1 phone = 1 player
- [ ] Govind Park 1 vs Govind Park 2
- [ ] Online rooms, ranks/seasons, voice chat (mic)

## ⬜ Pending — Later Polish

- [ ] Real environment (replace approximate 3D once real footage is provided)
- [ ] JK Pass, Season System, customization, social features, DRS system (full list below)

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

- [ ] Real footage (video + photos) of Govind Park gate → road → plot
- [ ] Go-ahead to start Step 1 real build
