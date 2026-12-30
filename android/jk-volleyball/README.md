# JK Volleyball (Godot 4.6, native Android)

- `game/` : game code, shaders, texts, screens. `src/core/sim.gd` is the rules + ball physics + AI (no graphics, so matches can be simulated).
- `pipeline/` : scripts that built the players, animations, ground, textures and sounds.
- Big files (textures, meshes, sounds) are in the release `jk-volleyball-test`, file `jkvb-project.zip`. Unzip over `game/` to open the full project in Godot 4.6.
- Checks: `godot --headless --path game -s tools/simtest.gd -- 4` (computer vs computer), `tools/humtest.gd -- 10 0.08 1` (person vs computer: matches, timing error, level).
- `.github/workflows/volleyball-emulator.yml` installs the test APK on an Android emulator and takes screenshots.
- No signing key is stored here.
