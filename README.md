![PengVIn Packs: free setup for Steam Deck and Ubuntu. Unofficial, fan-made.](images/banner.png)

# PengVIn Ubuntu Pack (TEST VERSION)

Sets up [PengVIn](#credits) on an Ubuntu PC in one go: the build tools it needs, the program, its graphics driver, starting settings and the shaders.

> **This is a test.** It was made from the [Deck Pack](https://github.com/Discodave-Glitch/pengvin-deck-pack). Nobody has played the game with it on Ubuntu yet, so expect problems, and please report how it goes.

> **Unofficial fan-made pack. No game files are included.** You need your own legally obtained copy of the game. See [No affiliation](#no-affiliation).

## What you need

- **Ubuntu 24.04 or newer**, 64-bit
- **An AMD RX 6000 series card or newer.** NVIDIA is only an early preview in PengVIn and can freeze the whole PC, so this pack doesn't set it up
- **A processor with AVX2**, which most from the last 10 years have
- **40 GB free** in your home folder, plus room for the game
- **Your Ubuntu password**, to install the build tools

## Install

1. Open the [latest release](https://github.com/Discodave-Glitch/pengvin-ubuntu-pack/releases/latest) and download **Source code (zip)**, under Assets.
2. Right-click the zip and choose **Extract**. Don't run it from inside the zip.
3. Open the folder, right-click **START-HERE.sh** and choose **Run as a Program**.
4. Pick your game folder. It's the one with `game_scarlett_master.exe` directly inside it.
5. Type your Ubuntu password when it asks. Nothing shows while you type.
6. If it asks for a Radicle passphrase, make one up and keep it private. Radicle is what downloads PengVIn.
7. Leave the window open. Allow 30 minutes or more, because PengVIn and its driver are built on your PC.

It's finished when it says **All done**. PengVIn then opens, and after that it's in your app menu as **PengVIn Launcher**.

**No "Run as a Program" in the menu?** Right-click an empty part of the folder, choose **Open in Terminal**, then type `bash START-HERE.sh` and press Enter.

## Presets

Pick one in **PengVIn Launcher**. These are starting points and haven't been tuned yet.

| Preset | What it does |
|---|---|
| `performance` | Series S graphics. Picked for you on cards with less than 10 GB |
| `balanced` | Series X graphics. Picked for you on cards with 10 GB or more |
| `quality` | Series X graphics with a sharper picture, for the fastest cards |

The pack installs PengVIn's newest nightly (test build). You can update later from inside PengVIn Launcher, which keeps your own settings. Or close PengVIn and run START-HERE again, which also puts the pack's settings back after saving a copy of yours.

## If something goes wrong

- **It says STOPPED:** read the message above it, fix that, then run START-HERE again. Finished steps are skipped or safely repeated.
- **There's a line starting `problem`:** that's the reason PengVIn gave. It's often a missing or damaged game file.
- **Still stuck?** Open an issue here with a photo of the message, your graphics card and your Ubuntu version. Check the photo doesn't show anything private.

## What it changes on your PC

- Installs build tools from Ubuntu's own software sources
- Installs Rust, Radicle and the newest PengVIn nightly in your home folder
- Builds PengVIn's own copy of the AMD graphics driver, used only by PengVIn
- Writes PengVIn's settings, after saving a copy of any you already have
- Adds two Steam shortcuts if Steam came from steampowered.com or apt, after backing up your shortcut list

Radicle is peer-to-peer, so while it's running your PC may share PengVIn's public source code with others.

## What has been tested

On Ubuntu 24.04, on computers with no graphics card:

- The build tools install, and PengVIn builds and starts
- The AMD graphics driver builds
- PengVIn accepts all three presets
- The Steam shortcuts are added

**Not tested:** the whole Radicle download, preparing the shaders, starting it from Ubuntu's desktop, and the game itself. Those need a real Ubuntu PC with an AMD card.

## No affiliation

This is an unofficial, fan-made project. It is not affiliated with, endorsed by, sponsored by or supported by Rockstar Games, Take-Two Interactive, Valve, Microsoft, AMD, NVIDIA, Canonical, the PengVIn developers, Radicle or anyone else named here. All names and trademarks belong to their owners and are used only to say what the pack works with.

**No game content:** this repository has no game files, keys or downloads of the game, and no links to any. Please don't ask for them or share them here. Use only a copy you legally own, and check that using it this way is allowed where you live.

**No warranty:** the pack is provided as it is, and you use it at your own risk. It installs third-party software and test builds that can crash or stop working. Back up anything important first. The author isn't responsible for lost data, damage, account problems or anything else that comes from using it.

**Support:** please don't contact the companies or projects above about problems with this pack.

## Credits

PengVIn, Radicle, Rust and Mesa are the work of their own developers, under their own licences. This pack only downloads them and sets them up.
