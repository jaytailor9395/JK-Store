# JK Volleyball (Godot 4.6, native Android)

- `game/`: open this folder in Godot 4.6. `src/core/sim.gd` is the rules, ball physics and AI (no graphics, so whole matches can be simulated).
- `pipeline/`: scripts that built the players, animations, ground, textures and sounds from their free sources.
- Checks: `godot --headless --path game -s tools/simtest.gd -- 4` (computer vs computer) and `tools/humtest.gd -- 10 0.08 1` (person vs computer: matches, timing error, level).
- Emulator test: Actions > JK Volleyball emulator test.
- Credits and licences: `game/res/credits.txt`. No signing key is stored here.
- Rooms: `src/room.gd` (who plays, what the host sends), `src/link.gd` (same WiFi, internet, or through a public broker), `src/mqtt.gd`, `src/voice.gd`. Try two copies: `godot --headless --path game -s tools/ci_room.gd -- host ABCDE rtc 60` and the same with `guest`.
- Android parts (share, widget, reminders, invite link) are small Java files in `pipeline/jk/src`. After Godot exports the APK, `pipeline/jk/post.py in.apk out.apk` adds them; then sign it. It needs `apktool.jar` in `pipeline/jk/dl`.
- Patches: `src/boot.gd` runs first and lays the newest signed patch under the game. `patches/README.md` says how to make one; `pipeline/patch.py` signs it. Try it on a computer: `tools/t_patch.gd`.
- Clan, friends, world list: `src/social.gd` (letters, locking, keys), `src/club.gd` (pages), `pipeline/jk/src/.../Mail.java` and `Post.java` (the check while the game is closed). Two copies: `tools/t_soc.gd -- a` and `-- b` with `MQ=ws://127.0.0.1:9001/mqtt` and `pipeline/broker.py`.
- Maintenance, compulsory update, installed from JK Store: `src/gate.gd`.
- The card for JK Store and the other JK games: `Social.card()` and `Card.java`; format in JK-Store `kit/game/README.md`.
