# JK Volleyball (Godot 4.6, native Android)

- `game/`: open this folder in Godot 4.6. `src/core/sim.gd` is the rules, ball physics and AI (no graphics, so whole matches can be simulated).
- `pipeline/`: scripts that built the players, animations, ground, textures and sounds from their free sources.
- Checks: `godot --headless --path game -s tools/simtest.gd -- 4` (computer vs computer) and `tools/humtest.gd -- 10 0.08 1` (person vs computer: matches, timing error, level).
- Emulator test: Actions > JK Volleyball emulator test.
- Credits and licences: `game/res/credits.txt`. No signing key is stored here.
- Rooms: `src/room.gd` (who plays, what the host sends), `src/link.gd` (same WiFi, internet, or through a public broker), `src/mqtt.gd`, `src/voice.gd`. Try two copies: `godot --headless --path game -s tools/ci_room.gd -- host ABCDE rtc 60` and the same with `guest`.
- Android parts (share, widget, reminders, invite link) are small Java files in `pipeline/jk/src`. After Godot exports the APK, `pipeline/jk/post.py in.apk out.apk` adds them; then sign it. It needs `apktool.jar` in `pipeline/jk/dl`.
