# Asterigos Outfit Cheat Mod

![Outfit Cheat](GithubAssets/outfitcheat_gladiatrix.png)

A [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) Lua mod for **Asterigos: Curse of the Stars** that lets you wear any of Hilda’s 7 outfits from an in-game menu, plus optional Super player, kill/respawn, talent points, attribute points, and Star Dust — built for playing with any costume from the start.

**Download / Nexus:** [Outfit Cheat on Nexus Mods](https://www.nexusmods.com/asterigoscurseofthestars/mods/19)

Press **F6** to open the menu.

Outfits are a visual mesh swap. This does not unlock outfits in the official wardrobe, grant DLC / pre-order items, or unlock achievements.

Tested on **UE4SS latest-experimental** (Steam).

---

## Features

### Outfits — click to wear

| Outfit | Notes |
| --- | --- |
| Northwind Attire | |
| Battle Maiden Armor | |
| Northwind Tempest | Pre-order / Legion Gear look |
| Paragon Armor | |
| Arcanic Phantom Mantle | |
| Armor of the Blue Meteor | |
| Gladiatrix Battlegear | |

Visual mesh swap only — skips the official wardrobe gate. The last outfit you click is remembered for the session and re-applied after rest / reload. Nothing is forced on first spawn.

### Cheats (same menu)

| Control | What it does |
| --- | --- |
| **Super player** | Keeps HP, stamina, and astral topped up at your max every 2 seconds. Toggle off stops the refill. Persists through rest / respawn while left ON. |
| **Kill player** | Force a death / respawn. Handy if Super player leaves you stuck after a cliff fall. Super player resumes after respawn if it was on. |
| **Add 10 talent points** | Grants unspent talent points for the skill tree |
| **Add 10 attribute points** | Grants unspent attribute / state points |
| **Add 10000 Star Dust** | Grants currency |

---

## Requirements

| Dependency | Notes |
| --- | --- |
| [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS) | Latest experimental recommended — included in the Nexus full package |
| [ModMenu](https://github.com/mattdavida/ue4ss-ModMenu) | Shared runtime under `ue4ss/Mods/shared/ModMenu/` — included in the download |
| Asterigos: Curse of the Stars (Steam) | Load a save before using the menu |

---

## Installation

Two options — pick one.

### Option A — Full package (recommended if you do not have UE4SS yet)

Unzip into the game’s Win64 binaries folder so UE4SS lands next to the game executable:

```text
<Asterigos install>\Genesis\Binaries\Win64\
```

After extract you should see (among other UE4SS files):

```text
...\Genesis\Binaries\Win64\ue4ss\
...\Genesis\Binaries\Win64\ue4ss\Mods\OutfitCheatMod\
...\Genesis\Binaries\Win64\ue4ss\Mods\shared\ModMenu\
```

### Option B — You already have UE4SS

Unzip into your UE4SS Mods folder so you have:

```text
<Asterigos install>\Genesis\Binaries\Win64\ue4ss\Mods\OutfitCheatMod\
<Asterigos install>\Genesis\Binaries\Win64\ue4ss\Mods\shared\ModMenu\
```

Both `OutfitCheatMod` and `shared\ModMenu` are required. `OutfitCheatMod` includes an `enabled.txt` file so it activates automatically — no edits to `mods.txt` required.

Launch the game, load a save, press **F6**.

---

## Controls

| Key | Action |
| --- | --- |
| **F6** | Toggle the Outfit Cheat menu (dock left/right with the Dock button) |

---

## Notes

- Outfit pick and Super player last for the current play session. Restart the game (or reload mods) to clear them.
- This is a cheat / QoL mod — use at your own risk with saves and achievements.
- ModMenu is loaded with `require("ModMenu.ModMenu")` from `shared/`; it is not a separate enabled mod.

---

## Credits

- [RE-UE4SS](https://github.com/UE4SS-RE/RE-UE4SS)
- [ue4ss-ModMenu](https://github.com/mattdavida/ue4ss-ModMenu)

## Links

- Nexus: https://www.nexusmods.com/asterigoscurseofthestars/mods/19
- ModMenu: https://github.com/mattdavida/ue4ss-ModMenu
