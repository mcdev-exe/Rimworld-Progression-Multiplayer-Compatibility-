# RimWorld Progression Multiplayer Compatibility

A community compatibility build of **The Progression Modpack** for **two players sharing one colony**, using **General1337's RimWorld Multiplayer**.

> **Experimental first-session build.** Some shared-colony workflows have been tested, but a complete campaign, every victory route, and play across two physical PCs over the Internet have not been validated. Read the known issues before starting a long campaign.

**[Download the R25 release](https://github.com/mcdev-exe/Rimworld-Progression-Multiplayer-Compatibility-/releases/tag/r25-first-session)** · **[Report an issue](https://github.com/mcdev-exe/Rimworld-Progression-Multiplayer-Compatibility-/issues)**

## Requirements

| Component | Required version |
|---|---|
| Operating system | Windows |
| RimWorld | **1.7.5028 rev893**, with matching game files |
| DLC | Royalty, Ideology, Biotech, Anomaly, and Odyssey |
| Multiplayer | **General1337 0.55**, included in the playable package |
| Play mode | One shared colony; preset for two players |

Each player needs their own game installation and DLC. Allow approximately **14 GB for the extracted modpack**, plus space for the download, a separate game copy, saves, and reports. The download helper temporarily keeps both the parts and the assembled archive, so allow about **40 GB of free space** during download and extraction, excluding your existing Steam installation.

The package retains **1,555 mod folders / 1,561 active entries**, including Core and the five DLC. Everyone in a session must use the same release.

## 1. Download the playable package

1. Open the **R25 release** linked above.
2. Download **`Download-R25.cmd`** and **`Download-R25.ps1`** into the same permanent folder.
3. Install [7-Zip](https://www.7-zip.org/) if it is not already installed.
4. Double-click **`Download-R25.cmd`**. It downloads the numbered archive parts, checks their SHA-256 hashes, joins them, and extracts the pack.
5. Wait for the completion message, then open the extracted **`Progression First Session R25`** folder. It should contain `Setup.cmd`, `Play.cmd`, `Mods`, `Tools`, and `Manifests`.

If a download is interrupted, run the helper again. It reuses verified completed parts and can resume an incomplete part when the download server supports it. Keep the extracted pack in the same location after setup.

If an older helper reports **`Join-Path` / "Path is an empty string"** at startup, replace only `Download-R25.ps1` with the current file from the R25 release, keeping that exact filename beside `Download-R25.cmd`, then rerun the `.cmd`. Keep any existing `R25-Download` folder. The corrected helper uses the same pack, archive parts, and build ID.

**GitHub's “Source code” ZIP/TAR downloads are repository snapshots, not the complete playable release.** The large mod files are distributed as Release assets.

## 2. Run setup once — both players

1. Install the required RimWorld build and all five DLC through your own Steam account.
2. Find your game folder through **Steam Library → right-click RimWorld → Properties → Installed Files → Browse**.
3. Close RimWorld and double-click **`Setup.cmd`** inside the extracted pack.
4. Paste the **game installation folder** when asked, then press Enter. Select the folder, not an individual executable or the modpack folder.
5. Wait for setup to report **Ready**.

Setup verifies the exact game files and creates a separate runtime and player-data folder. A newer Steam build is not automatically compatible. If setup reports **“Game source differs”** or a missing file, keep the error and resolve the version mismatch before playing; do not bypass the checks.

If the setup window closes before you can read it, download [Diagnose-R25-Setup.cmd](https://github.com/mcdev-exe/Rimworld-Progression-Multiplayer-Compatibility-/releases/download/r25-first-session/Diagnose-R25-Setup.cmd), put it beside `Setup.cmd` in the extracted pack, and run it. It runs the same setup, keeps the window open, and saves the output under `%LOCALAPPDATA%\Progression First Session R25\SetupReports`. Send the error details or the resulting log when asking for help. The initial file check can take several minutes before the game-folder prompt appears.

All required mods and the configured load order are included. Additional Workshop subscriptions or a separate multiplayer-mod installation are not needed for this package.

## 3. Launch — both players

Double-click **`Play.cmd`** inside the extracted pack every time you play. Keep Steam running and signed in, and leave the launcher window open until the game and report collection have finished.

The launcher verifies the pack, runtime, and load order before opening the game. Cold loading took roughly **8–10 minutes on the test PC**; other computers may take longer. Hosting and joining can also take several minutes.

## 4. Host and join a new colony

### Host

1. Choose **Host multiplayer** and enter your player name.
2. Keep **Colonies: One shared colony**, **Max players: 2**, and **Visibility: Private**.
3. Click **Host Lobby**.
4. Use **Invite a Steam friend** if available, or share the lobby's connection details with your partner.

### Joining player

Choose **Join multiplayer**, then use one of these options:

- **Friends / Steam invitation:** accept the host's invitation or find their game in Friends.
- **Local network:** find the host when both computers are on the same home network.
- **Join code:** paste the code copied from the host's lobby.
- **Address:** enter the host's reachable address and port **29544** separately.

`127.0.0.1` only refers to the computer you are using; it cannot reach your partner's PC. A direct-address join code does not provide router traversal. If Steam joining is unavailable, direct Internet hosting may require **TCP port 29544** forwarded to the host PC and appropriate Windows network permission. Cross-PC Internet play remains untested for this pack.

## 5. Create and launch the world

1. **Host:** click **Set up game** in the lobby.
2. Choose the Progression starting scenario, storyteller, difficulty, world, and starting site/map options. Complete setup to return to the lobby.
3. **Joining player:** make sure you are a player rather than a spectator, then click **Ready**.
4. **Host:** click **Start** once setup is complete and your partner is ready.
5. When colonist preparation appears, each player selects their colonist(s) and chooses **Confirm colonists**. The preset supplies one starting colonist per player.
6. Follow any remaining start prompts. Once both players are on the same map, pause and make your first named save.

## Save, exit, and resume

- **End a session:** the host saves normally; the joining player leaves; both players quit RimWorld normally. Leave the launchers open until the local session reports finish.
- **Continue later:** both launch with `Play.cmd`. The host chooses **Host multiplayer → Host a saved game** and selects the campaign save. The partner rejoins the host.
- **Keep backups:** use multiple named save slots and keep the autosaves. Test leaving/rejoining during a short first session before investing in a long campaign.

Default player data:

```text
%LOCALAPPDATA%\Progression First Session R25\
├── Saves
└── SessionReports
```

Reports are stored locally and are not uploaded automatically. If the launcher was closed early, close RimWorld and run **`Collect Logs.cmd`** from the pack folder.

## Known issues and testing limits

- **Neural-stack payload loss remains unresolved. Avoid neural-stack features for now.** No experimental neural guard is enabled.
- **Guest forage storage/count references can become stale after zone imports.** Use host-side counts if the displays disagree. The attempted R2 correction failed its active-session safety gate and is disabled.
- Guest combat-AI scan warnings and tribal gathering preview discrepancies remain unresolved.
- Later progression, advanced systems, larger sustained colonies, and all victory routes are not fully validated.

Bounded tests covered forage settings and Guest clipboard controls, basic harvesting/eating, assigned beds, a tribal research gathering, and recorded recovery cases. Loading all mods or passing these cases does not validate every mod feature.

## Updates and troubleshooting

- Keep every player on the same release. Do not add, remove, reorder, or update mods mid-campaign.
- Steam/Workshop updates do not replace the independent mod/runtime copies used by this launcher. File checks detect changes before launch.
- If a check reports **changed**, **missing**, or **unexpected** files, retain the exact error instead of editing manifests or bypassing verification.
- For a bug report, include the release/build ID, reproduction steps, host/guest roles, approximate time, and relevant logs from **both** players. Review reports for personal information before posting them publicly; do not upload game installations, account identities, or credentials.

## Credits and distribution

- [The Progression Modpack](https://steamcommunity.com/sharedfiles/filedetails/?id=3521297585) and its mod authors.
- [General1337's RimWorld Multiplayer](https://steamcommunity.com/sharedfiles/filedetails/?id=3825809806).
- [General1337's multiplayer compatibility project](https://github.com/General1337/RimworldMP-Compatibility).

This is an unofficial community build. Third-party mods and dependencies retain their own licenses and notices; this repository's license does not relicense them. RimWorld and its DLC must be supplied by each player. Publish third-party files only where their terms or author permission allow redistribution.

The repository keeps large archives out of Git history. GitHub blocks regular Git files over **100 MiB**, and each Release asset must be **under 2 GiB**, so the playable archive is split into smaller assets. See [GitHub file limits](https://docs.github.com/en/repositories/working-with-files/managing-large-files/about-large-files-on-github) and [Release asset limits](https://docs.github.com/en/repositories/releasing-projects-on-github/about-releases).
