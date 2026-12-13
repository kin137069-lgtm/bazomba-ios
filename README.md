# bazomba — Black Ops on iPhone

bazomba is a native iOS port that runs **Campaign and Zombies** on iPhone
(iPhone 11 and newer, iOS 17 or newer), with touch controls made for the phone.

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
- Enough free space on the phone for your game files

## Guide: use your Steam game files

### 1. Find your game files on the PC

In Steam, right-click the game → **Manage → Browse local files**.
That opens your installation folder (usually
`Steam\steamapps\common\Call of Duty Black Ops`).

### 2. Prepare the BO1 folder

Make a new folder called `BO1` and copy these from your Steam installation
into it, keeping the same structure:

```
BO1/
  localization.txt
  main/
  zone/
```

Copy them from your own installation only. Do not rename anything inside.

### 3. Install the app

Download the latest IPA from the
[Releases](../../releases) page and install it with SideStore.

### 4. Put the BO1 folder on the phone

Copy the whole `BO1` folder into the app's Documents, so it sits at:

```
On My iPhone / BO1 / BO1
```

The folder must be exactly there — not nested inside another folder.
If you use LiveContainer, put `BO1` in the app's Documents inside
LiveContainer instead.

### 5. First launch: let it build

Open the app and let the first-launch building finish. It may look stuck
but it is not. The app builds what it needs from your files by itself —
you do not need to delete or rebuild anything by hand.
Keep the app open until the menu appears. Later launches are fast.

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
(see [LICENSE](LICENSE)).
