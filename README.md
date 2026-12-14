# reniOS

A native Ren’Py library and player for iPhone and iPad. Requires iOS or iPadOS 26 or later.

## Builds

Open **Actions → iOS builds** for one unsigned ARM64 IPA for iOS and iPadOS 26 or later. The app builds on Xcode 27. The default engine is the Ren’Py 8.6.0 prerelease (SDL3). The IPA also bundles pinned upstream Ren’Py runtimes for these releases.

| Python | Ren’Py |
| --- | --- |
| 2.7 | 7.4.11, 7.5.3, 7.6.3, 7.7.3, 7.8.4, 7.8.7 |
| 3.9 | 8.0.3, 8.1.3, 8.2.3, 8.3.4, 8.3.7 |
| 3.12 | 8.4.1, 8.5.0, 8.5.2, 8.5.3, 8.6.0 prerelease |
 The IPA requires signing before installation.

Each run also builds and tests an app on the iOS 27 simulator. The test job publishes keyboard screenshots and viewport measurements. GitHub-hosted Macs run every build, and CI checks the official SDK and Renios archives against pinned checksums.

## Library

Import a ZIP, a Ren’Py Android APK, or an extracted game folder. Imports use the portable game files. A game that depends on custom native modules, an unsupported archive layout, desktop APIs, or a different Python version may fail to run. The library follows device rotation. Each game can use automatic, portrait, or landscape orientation. The bundled sample includes a text prompt for testing touch input.

The importer checks the packaged Ren’Py version in game folders, ZIPs, and APKs, including version files in Android’s packaged private data. Automatic selection prefers the same major and minor series. When metadata is absent, the player uses its bundled default. Each game can select an installed engine manually. The bundled default is Ren’Py 8.6.0.

Games and per-game saves are exposed in **Files → On My iPhone/iPad → reniOS**. Open a game’s details to export its save folder as a ZIP or restore it to that game. On restore you can keep existing saves or replace matching files. Removing a game preserves saves under that game's ID. Close a game to return to the library and launch another.

## Library and playback shortcuts

Use the separate **+** button beside the bottom navigation to import a game. Hold a game or open its Options menu to **Pin to Top** or **Add to Favorites** independently. Games previously marked Pin Favorite retain both marks. Every theme supports All, Pinned, Favorites and Unplayed.

Search accepts combinations of title, developer, game version and engine version. The game overview shows file sizes separately for the installation and for saves including backups. Import percentages refer to the current stage, measured by extracted bytes or files processed.

Select **Settings → Appearance → Custom Themes → Afterglow** for a visual novel title screen. Choose a game to display its dialogue panel, then tap Play or Options. The choices move beside the panel in landscape. Afterglow replaces Box Office automatically for anyone who used that theme.

Under **Settings → In-Game Controls**, opt into keeping the screen awake or hiding controls after five seconds. Tap the ellipsis to bring them back. Drag controls separately in portrait and landscape. Reset Control Positions clears both layouts.

**Battery Saver** in Ren’Py settings requests fewer screen updates and caps rendering at 30 fps on supported engines without raising lower limits. Override it for a single game under Patches. Changes apply on the next launch.

When Restore would overwrite a save or persistent data, the Backups tab gains a **Before Restore** archive of the previous files. If the backup fails, the original files stay in place. Keep Existing Saves skips matches without creating a backup.

## Keyboard regression

The host keeps a Python interpreter for each engine it uses and clears the game state when playback ends. The iOS 27 simulator probe closes two distinct games launched with the same engine and switches between the newest and oldest bundled engines in one process. It checks the save directory, Close confirmation, and rotation on the default and 7.4.11 engines.

## Upstream components

[Ren’Py](https://www.renpy.org/doc/html/license.html), [Renios and its native runtime dependencies](https://github.com/renpy/renpy-build), and [ZIPFoundation](https://github.com/weichsel/ZIPFoundation).
