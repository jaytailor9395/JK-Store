# Patch notes

One file per patch: `<version code>-<patch number>.json`, for example `50-1.json`:

    {"v": "0.5.0", "gu": ["..."], "hi": ["..."], "en": ["..."]}

Then on JK-Store: Actions > JK Volleyball patch > Run workflow. A patch holds everything that changed since that version was released.
Not possible in a patch: Java parts, permissions, icon, `boot.gd`, the WebRTC library. Those need a new version (raise `code` and `version` in `game/project.godot` and `game/export_presets.cfg`, add the version to `game/res/history.json`, then Actions > JK Volleyball release).
