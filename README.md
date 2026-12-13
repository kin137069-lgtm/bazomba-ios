<p align="center"><img src="icon.png" width="160" alt="BO1 app icon"></p>

# bazomba — Black Ops on iPhone

bazomba is a native iOS port that runs **Campaign and Zombies** on iPhone
(iPhone 11 and newer, iOS 17 or newer), with touch controls made for the phone.

> [!IMPORTANT]
> # 📋 SEND YOUR LOGS — THIS IS HOW THE GAME GETS BETTER
>
> **If you want this IPA to be more optimised, you need to send your logs.**
>
> Every iPhone is different, and every crash, black screen, lag spike, and
> memory problem leaves its cause in the log files. Without your logs, the
> problem on your phone cannot be seen, cannot be proven, and cannot be
> fixed.
>
> **If nobody sends logs, this port will never reach its perfect form.**
>
> So whenever something goes wrong — or even when the game just runs badly —
> open an issue here and attach your three log files from the same launch:
> `ios-diag.log`, `kisakblack.log`, and `crash-report.log`, plus your iPhone
> model, iOS version, installer, and build number. A photo helps if the
> problem is something you can see.
>
> Your logs are what turn a broken build into a fixed one. Send them.

## Important: no game data is included

This repository and its releases contain **only the app and this guide**.
There is no game data here, and there never will be.

You must bring the game files from **your own legally purchased copy of the
game on Steam**. If you do not own the game, buy it on Steam first.
Do not download game files from anywhere else, and do not ask for them here —
issues asking for game data will be closed.

bazomba is an unofficial fan project. It is not affiliated with, endorsed by,
or connected to Activision, Treyarch, or Valve. All game names and trademarks
belong to their owners.

## What you need

- An iPhone 11 or newer on iOS 17 or newer
- Your own copy of Call of Duty: Black Ops on Steam, installed on a PC
  (DLC maps need the DLC owned on the same Steam account)
- SideStore (or another way you normally sideload apps) to install the IPA
- Enough free space on the phone for your game files (about 14 GB)
- A PC with msys2 (Windows) or a Linux machine, for the preparation step

**Raw Steam files do not work on the phone as they are.** The phone needs
the zones converted to `.kbz` and the textures transcoded to ASTC. That is
what the preparation script in this repo does, on your PC, from your own
Steam installation. Skipping it means the game will not start.

## Guide: prepare your Steam game files

### 1. Install the game on Steam

Install Call of Duty: Black Ops (and any DLC you own) on Steam, then find
the installation folder: right-click the game in Steam →
**Manage → Browse local files**. It is usually
`Steam\steamapps\common\Call of Duty Black Ops`.

### 2. Get the tools (Windows: msys2)

Download this repo (Code → Download ZIP, or `git clone`) and unzip it.

On Windows, install [msys2](https://www.msys2.org/), open the
**MSYS2 UCRT64** shell, and install the build tools once:

```
pacman -S mingw-w64-ucrt-x86_64-gcc mingw-w64-ucrt-x86_64-zlib mingw-w64-ucrt-x86_64-cmake mingw-w64-ucrt-x86_64-ninja mingw-w64-ucrt-x86_64-python git
```

On Linux you need `g++`, the zlib headers, `cmake`, `python3`, and `git`
from your package manager.

### 3. Run the preparation script

From the UCRT64 shell (or a Linux terminal), inside the unzipped repo:

```
./prepare.sh "/path/to/Steam/steamapps/common/Call of Duty Black Ops"
```

Use your real Steam path. The script, in order:

1. Builds the preparation tools in `tools/ffconv/`
   (`convert`, `kbzdump`, `iwi_to_astc`). On first run it also clones and
   builds the ARM astc-encoder (Apache-2.0) into `tools/astc-encoder/`.
2. Converts the Campaign + Zombies zones listed in `tools/zones-sp.txt`
   from `.ff` to `.kbz` into `BO1/kbz/`, and validates every `.kbz` with
   `kbzdump`. The 26 `en_mp_*` entries are multiplayer-only and are
   skipped, so 120 listed zones become **94 `.kbz`** with all DLC.
   Zones for DLC you do not own are reported as `MISSING` and skipped —
   the script does not stop for them.
3. Transcodes every texture in `main/*.iwd` from BC to ASTC (the iPhone
   GPU cannot use the PC textures) into `BO1/main/`. This is the slow
   part. It is resumable: run the script again and finished files are
   skipped.
4. Copies `localization.txt`, `main/fileSysCheck.cfg`, and
   `zone/Common` + `zone/English` from your Steam install, then prints a
   final file-count check.

The finished folder looks like this:

```
BO1/
  localization.txt
  main/            57 .iwd (ASTC textures) + fileSysCheck.cfg
  zone/
    Common/        .ff files
    English/       .ff files
  kbz/             94 .kbz files
```

### 4. Check the counts

Read the final check the script prints. With all DLC you should see
57 `.iwd` in `main/` and 94 `.kbz` in `kbz/`. Fewer `.kbz` is normal if
you do not own every DLC, as long as the script reported those zones as
`MISSING` and nothing as `FAIL`. If anything says `FAIL`, do not copy the
folder to the phone yet — open an issue with the log the script names.

### 5. Install the app

Download the latest IPA from the
[Releases](../../releases) page and install it with SideStore.

### 6. Put the BO1 folder on the phone

Copy the whole prepared `BO1` folder into the app's Documents, so it
sits at:

```
On My iPhone / BO1 / BO1
```

The folder must be exactly there — not nested inside another folder.
If you use LiveContainer, put `BO1` in the app's Documents inside
LiveContainer instead.

### 7. First launch: let it build

Open the app and let the first-launch building finish. It may look stuck
but it is not. Keep the app open until the menu appears. Later launches
are fast.

## Controls

- Left stick: move. Drag on the right side of the screen: look.
- FIRE: shoot (works while moving and aiming).
- AIM: one tap toggles aim, another tap (or RUN, or reload) untoggles it.
  Hold AIM to aim only while held. Double-tap AIM turns it red for
  auto-aim while shooting; double-tap again to exit red.
- RUN: sprint (running breaks crouch/prone).
- CROUCH: tap to crouch, hold for prone. JUMP: jump.
- WEAPON SWAP: tap to swap weapon, hold to throw the second grenade.
- GRENADE: throw grenade.
- The small D-pad at the top: move it like a stick to pick a direction,
  and hold a direction for the long press.
- Using a physical controller? Hide the touch controls in
  Settings → Controls. The gear button stays visible.

## Known issues

These are known and being worked on. Please do not re-report them:

- Some installs still hit a black screen on first launch. The latest build
  rebuilds a broken cache by itself; if yours still stays black, send logs
  (see below) instead of deleting files.
- White strings can appear beside cars, headlights, lamps, and TVs.
- Campaign frame rate can drop in busy scenes. Zombies runs smoother.
- The death-screen quote is missing in some places.
- The mystery box blue light can flicker.
- Online play does not work yet.

## Sending logs

If the game crashes or stays on a black screen, open an issue and attach
the log files from the app's Documents from that same launch:

- `ios-diag.log`
- `kisakblack.log`
- `crash-report.log`

Also say which iPhone you have, which build you installed, and whether you
used SideStore or LiveContainer. Never attach game files to an issue.

## Credits and license

bazomba is based on
[OpenBLOPS-NX](https://github.com/HDErick/OpenBLOPS-NX) by HDErick and
NaGaa95, and is licensed under the GNU General Public License v3.0
(see [LICENSE](LICENSE)). The preparation tools use the
[ARM astc-encoder](https://github.com/ARM-software/astc-encoder)
(Apache-2.0), which the script clones and builds on your PC; it is not
included in this repo.
