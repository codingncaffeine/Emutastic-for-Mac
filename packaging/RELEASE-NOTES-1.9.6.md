Emutastic now supports everything the latest Dolphin core has to offer, including Triforce arcade games.

## What's New

- **Latest Dolphin core**: GameCube runs on the newest Dolphin core and its features. Dolphin's system data (per-game settings and fixes, the cheat code handler and its shaders) now installs with the core, so every GameCube game gets Dolphin's per-game fixes and Gecko cheat codes work.
- **Triforce arcade games**: Triforce discs run in the GameCube library. Import them like any GameCube disc (`.iso`, `.gcm`, `.ciso`, `.gcz`, or `.rvz`/`.wia` with "Triforce" in the file name); they are recognized by their contents, titled from their file names and matched to arcade artwork. Discs the core cannot play yet (touch-screen boards, firmware update discs) are turned away at import with the reason.
- **Triforce controls**: *Preferences → Controls → GameCube* has new **Coin**, **Test** and **Service** rows for each player, each set to one button or a combination of two. Defaults: Coin is the pad's Back button or the `5` key, Test is L3+Start or `F2`, Service is L3+R3 or `9`. A reference of the operator menu's controls sits beside them.
- **Game start errors**: When a game cannot start, a dialog now says why instead of nothing happening.

## What's Fixed

- **GameCube Z button**: Z now reaches the game with a custom controller layout (it was pressing a different button).
- **GameCube core options**: Options the Dolphin core does not have were removed from the game options, so every option listed now does something.
- **Newer Dolphin cores on macOS**: Games no longer quit at launch with Dolphin builds from September on.
- **Cloud sync**: Triforce operator settings and player cards are backed up; the large arcade data files stay on your computer.
- RetroAchievements is skipped for Triforce games, which have no achievement sets; the game's detail page says so.

## Requirements for Triforce

- **SegaBoot**, the Triforce board's firmware, which you supply. Add it in *Preferences → System Files → Nintendo → Triforce*; it is recognized by its contents under any file name. Triforce games need it to work properly: it opens the arcade's operator test menu.
- An up-to-date Dolphin core. An older one stops the launch with a request to update it in *Preferences → Cores*.
