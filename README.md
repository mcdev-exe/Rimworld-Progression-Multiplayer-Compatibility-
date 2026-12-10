PROGRESSION MULTIPLAYER - SIMPLE SETUP GUIDE
General1337 Multiplayer 0.55 | R25 first-session pack

QUICK ANSWER
You: double-click E:\Rimworld\Play Progression First Session R25.cmd.
Partner: run Setup.cmd ONCE, then use Play.cmd inside the pack folder.
Keep Steam running and signed in on both computers.

1. GET THE PACK TO YOUR PARTNER

You are already set up. You do not need to download or install this pack again.
Send your partner this ENTIRE folder (about 13.8 GB):
  E:\Rimworld\Progression First Session R25

Your partner downloads/copies it to a permanent local folder, for example:
  C:\Games\Progression First Session R25
If it arrives as a ZIP/archive, extract everything first. The extracted folder
should contain Setup.cmd, Play.cmd, Mods, Tools and Manifests. Keep it in that
location after setup.

All required mods and General1337 Multiplayer are included. No separate Workshop
mod downloads or manual load-order changes are needed for this pack.
Share only the pack folder; keep Progression Player R25 and its saves on your PC.

2. PARTNER: INSTALL THE GAME, THEN RUN SETUP ONCE

Your partner needs their own Windows RimWorld installation and all five DLC:
Royalty, Ideology, Biotech, Anomaly and Odyssey.
Required game build: 1.7.5028 rev893. Setup checks the exact files, not just "1.7".

a. Download/install RimWorld and the five DLC through their own Steam account.
b. Find the game folder: Steam Library -> right-click RimWorld -> Properties ->
   Installed Files -> Browse. Copy that folder's path from File Explorer.
c. Close RimWorld. Open the extracted pack folder and double-click Setup.cmd.
d. When asked, paste the GAME installation folder path and press Enter.
   Do not enter the modpack folder or a path to an individual .exe file.
e. Wait for the checks/copy to finish and the "Ready" message.

Setup creates a separate game copy and player data. Run it only once.
If it says "Game source differs", "missing file" or a different version, stop
and keep the exact error for Codex. A newer Steam download may not match this
pinned build; changing the pack files is not the fix.

3. BOTH: LAUNCH THE CORRECT GAME

YOU: E:\Rimworld\Play Progression First Session R25.cmd
PARTNER: Play.cmd inside their extracted pack folder.

Wait for the file checks, then the game menu. Cold loading took roughly 8-10
minutes on the test PC; other computers may take longer. Hosting/joining can
also spend several minutes loading. Keep the launcher window open while playing.
Use these launchers every time instead of Steam's Play button.

4. YOU: OPEN A NEW SHARED-COLONY LOBBY

a. Click Host multiplayer and enter your player name.
b. Keep Colonies = One shared colony, Max players = 2 and Visibility = Private.
c. Click Host Lobby. This is the normal option for your new playthrough.
d. Invite your partner with "Invite a Steam friend" if that button is available.
   Your partner accepts the invite, or finds you under Join multiplayer -> Friends.

OTHER CONNECTION OPTIONS
- Same home network: partner uses Join multiplayer -> Local network.
- Join code: you click Copy code in the lobby; partner pastes it under
  Join multiplayer -> Join code and clicks Join.
- Address: partner enters your reachable address and port 29544 separately.
  127.0.0.1 works only on YOUR computer, never from your partner's PC.

A direct-address join code needs a reachable host address; it does not itself
bypass your router. If Steam joining is unavailable and you are in different
homes, direct hosting may need TCP port 29544 forwarded to the host PC and
appropriate Windows network permission. Internet play has not been tested here.
If joining fails, keep the error; do not reinstall or update mods at random.

5. YOU: SET UP AND LAUNCH THE WORLD

a. In the lobby, click Set up game.
b. Choose your Progression starting scenario, storyteller and difficulty.
c. Generate the world and choose your starting site/map options. Complete the
   setup screens to return to the lobby.
d. Check your partner is listed as a player, not a spectator. Partner clicks Ready.
e. You click Start once setup is complete and your partner is ready.
f. Wait for generation/loading. When colonist preparation appears, each of you
   chooses their colonist(s) and uses Confirm colonists. The current preset is
   one starting colonist per player. Follow any remaining start prompts.
g. Once BOTH are on the same colony map, pause and make your first named save.

6. CONTINUE THAT COLONY NEXT TIME

You use your launcher -> Host multiplayer -> Host a saved game -> select your save.
Partner uses Play.cmd and rejoins you. Only the host loads the campaign save;
your partner does not create a separate world.

7. SAVE, EXIT AND KEEP THE REPORTS

Host saves normally. Partner leaves the multiplayer session, then both quit
RimWorld normally. Leave the launchers open until their session reports finish.
Reports are automatic and local; nothing is uploaded.

Your saves/reports:
  E:\Rimworld\Progression Player R25\Saves
  E:\Rimworld\Progression Player R25\SessionReports
Partner's saves/reports:
  %LOCALAPPDATA%\Progression First Session R25\Saves
  %LOCALAPPDATA%\Progression First Session R25\SessionReports

If the launcher was closed early, collect AFTER closing RimWorld:
You: E:\Rimworld\Collect Logs Progression First Session R25.cmd
Partner: Collect Logs.cmd inside their pack folder.
For a bug review, give Codex BOTH reports, the symptom and roughly when it happened.

KEEP THIS VERSION TOGETHER
Do not add/remove/reorder mods or accept mod updates for this playthrough.
If a check says "changed", "missing" or "unexpected", keep the error instead of
editing manifests or bypassing the check. Both players need the same full pack.

FIRST-SESSION LIMITS
Start with a short session and multiple named saves. Neural-stack data loss and
Guest forage storage/count problems remain unresolved; avoid neural-stack
features and use Host-side forage counts if the displays disagree. A full
campaign is not validated. More detail is in FIRST-SESSION-STATUS.md.
