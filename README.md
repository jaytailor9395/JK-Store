<p align="center"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/head-project.svg" width="100%" alt="JK Volleyball: the whole game, code, models and sounds"></picture></p>

<p align="center"><a href="https://github.com/jaytailor9395/JK-Store#readme"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-store.svg" height="34" alt="JK Store"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/docs/GUIDE.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-guide.svg" height="34" alt="Guide"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/docs/SPONSOR.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-sponsor.svg" height="34" alt="Sponsor"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/docs/PATCH.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-patch.svg" height="34" alt="Patch"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/kit/README.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-kit.svg" height="34" alt="Kit"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/store/com.jk.volleyball/ROADMAP.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-road.svg" height="34" alt="Roadmap"></picture></a> <a href="https://github.com/jaytailor9395/JK-Store/blob/main/CHANGELOG.md"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-new.svg" height="34" alt="Kya naya hai"></picture></a> <a href="https://jaytailor9395.github.io/"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/n-web.svg" height="34" alt="Website"></picture></a></p>

Godot 4.6, native Android. Open the folder `game/` in Godot.

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-box.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Folders

| Folder | What is in it |
|---|---|
| `game/` | the game. `src/core/sim.gd` is the rules, ball physics and AI (no graphics, so whole matches can be simulated) |
| `pipeline/` | scripts that built the players, animations, ground, textures and sounds from their free sources |
| `pipeline/jk/` | Android parts in Java |
| `patches/` | one note for each [patch](patches/README.md) |

Credits and licences: `game/res/credits.txt`. No signing key is stored here.

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-check.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Checks

```sh
# computer vs computer
godot --headless --path game -s tools/simtest.gd -- 4
# person vs computer: matches, timing error, level
godot --headless --path game -s tools/humtest.gd -- 10 0.08 1
# a room with two copies: run it again with guest
godot --headless --path game -s tools/ci_room.gd -- host ABCDE rtc 60
```

| What | How |
|---|---|
| Android emulator | on JK-Store: Actions > **JK Volleyball emulator test** |
| A patch on a computer | `tools/t_patch.gd` |
| Clan and friends | `tools/t_soc.gd`, two copies: see below |
| Lost connection | `DROP=1` with `tools/t_room.gd` |
| Room security | `tools/t_safe.gd` |
| Sponsors on the 12 places | `tools/t_at.gd` |

Clan and friends with two copies, both with `MQ=ws://127.0.0.1:9001/mqtt`:

```sh
python3 pipeline/broker.py
godot --headless --path game -s tools/t_soc.gd -- a
godot --headless --path game -s tools/t_soc.gd -- b
```

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-code.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Where to find what

| Part | Files |
|---|---|
| Gate for maintenance, compulsory update, installed from JK Store | `src/gate.gd` |
| Patches | `src/boot.gd` runs first and lays the newest signed patch under the game; `pipeline/patch.py` signs it |
| Rooms | `src/room.gd` (who plays, what the host sends), `src/link.gd` (same WiFi, internet, or through a public broker), `src/mqtt.gd`, `src/voice.gd` |
| Room security | `src/safe.gd` (keys, locking, counters) and the handshake in `src/link.gd` |
| Reconnect, and the computer keeping a seat | `src/room.gd` (`keep_seats`, `drop`, `retry`); the screen for it in `main.gd` (`net_lost`, `alone`) |
| Clan, friends, world list | `src/social.gd` (letters, locking, keys), `src/club.gd` (pages); `Mail.java` and `Post.java` (the check while the game is closed) |
| Card for JK Store and the other JK games | `Social.card()` and `Card.java`; format in JK-Store `kit/game/README.md` |
| Voices | `src/say.gd` picks the line and the way of speaking; the clips are `snd/say/<style>/` |
| Films | `src/filmer.gd` films the whole match and draws replay films; `Rec.java` takes the picture from the graphics chip to the phone's encoder (HD to 4K). `media.gd` and `Vid.java` are the fallback. Trailer: `tools/t_rel.gd` |
| Sponsors | `src/ads.gd` (who is where), `src/adart.gd` (the design), `src/adtour.gd` (the walk). The list is `sponsors.json` in JK-Store; nothing in the game has to change for a new sponsor |
| Dust, footprints, sweat and pain | `src/feel.gd` |
| Water and snacks | `src/paani.gd` |
| Gate, parking and vehicles | `pipeline/veh/` (Blender as a Python module) and `src/street.gd` |
| Sounds and music | `pipeline/snd2.py` makes them all; a few lie on public-domain recordings (ESC-50) |
| English | `res/en.json`: Gujarati text to English text. A Gujarati text without an entry there shows in Gujarati |

`src`, `tools`, `snd` and `res` are inside `game/`; the `.java` files are in `pipeline/jk/src/com/jk/volleyball/`.

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-setup.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Android parts

Share, widget, reminders and invite link are small Java files in `pipeline/jk/src`. After Godot exports the APK:

```sh
pipeline/jk/post.py in.apk out.apk
```

It adds them; then sign the APK. It needs `apktool.jar` in `pipeline/jk/dl`.

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-mic.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;Changing a spoken line

`pipeline/say/lines.txt` has every line in six styles. Change a line there and run `pipeline/say/gen.py` (needs Kokoro-82M ONNX, `kokoro_onnx`, eSpeak NG).

> [!NOTE]
> In a room the host decides the rules, so a changed host phone can still cheat in its own room.

<p align="center"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/kolam.svg" width="360" alt=""></picture></p>
