<p align="center"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/head-notes.svg" width="100%" alt="Patch notes: what each small update changed"></picture></p>

One file per patch: `<version code>-<patch number>.json`, for example `50-1.json`:

```json
{"v": "0.5.0", "gu": ["..."], "hi": ["..."], "en": ["..."]}
```

Then on JK-Store: **Actions > JK Volleyball patch > Run workflow**. A patch holds everything that changed since that version was released.

> [!IMPORTANT]
> Not possible in a patch: Java parts, permissions, icon, `boot.gd`, the WebRTC library. Those need a new version.

## <picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/i-new.svg" width="30" height="30" align="absmiddle" alt=""></picture>&nbsp;A new version

1. Raise `code` and `version` in `game/project.godot` and `game/export_presets.cfg`.
2. Add the version to `game/res/history.json`.
3. On JK-Store: **Actions > JK Volleyball release > Run workflow**.

<p align="center"><picture><img src="https://raw.githubusercontent.com/jaytailor9395/JK-Store/main/docs/md/kolam.svg" width="360" alt=""></picture></p>
