# RPG Combat Slice

A 16-bit style turn-based RPG with soulslike combat, built in Godot. Start at the title screen, explore a side-scrolling area, fight roaming Shades, and face **the Warden** behind the boss door. Art is placeholder.

Design: `docs/superpowers/specs/2026-11-25-core-game-design.md` (combat) and `docs/superpowers/specs/2026-11-30-title-and-field-design.md` (title and field)

## Play it

1. Download **Godot 4.7** (the standard version, not .NET) from https://godotengine.org/download/archive/4.7-stable/. Godot does not need installing; just unzip it and run it.
2. Download this repository (green "Code" button on GitHub, then "Download ZIP") and unzip it.
3. In Godot's Project Manager, click **Import**, select the `project.godot` file in the folder you unzipped, and open it.
4. Press **F5** (or the play button at the top right) to start.

## Controls

### Exploring

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | Left / Right | D-pad / stick |
| Jump (hold for higher) | Z or Space | A |
| Strike (first strike on enemies) | X | X |
| Use save point / enter boss door | Up | D-pad up |
| Switch which character walks (and makes first strikes) | C | Y |
| Equipment menu (the Swordsman's sword) | Enter | Start |
| Open a chest | Up | D-pad up |

### Battle

| Action | Keyboard | Gamepad |
|---|---|---|
| Confirm, timed attack, **parry** | Z or Space | A |
| **Dodge** (boss turn) | X | B |
| **Block** (boss turn, hold) | C or Shift | X |
| Back | X or Esc | B |
| Move in menus | Arrow keys | D-pad |
| Debug: set Warden loss count (0, 4, 11, 21) | F9 | |

## How exploring works

- **Enemies** roam the area and start a battle on contact.
  - **Strike it first** (X): **FIRST STRIKE!** The walking character's normal attack lands before the battle, and your party starts with half-full turn gauges. The opening hit never finishes the enemy.
  - **Get touched first** (including walking into it without striking): **AMBUSHED!** The enemy takes the first turn.
- **HP and SP carry over** between battles. Knocked-out characters stay down. SP is kept when you rest and only resets on a new game.
- **The save point** (the blue crystal, press Up) fully heals the party and refills items, but **every enemy comes back**.
- Losing to a Shade sends you back to the save point. Losing to the Warden offers the retry options below.
- Beat the Warden to clear the area and return to the title.

## Swords

The Swordsman starts with the **Longsword**. He can also fight unarmed (fists, -4 attack), but then his sword skills are greyed out. Change swords in the **Equipment menu** (Enter).

| Sword | Effect | Where |
|---|---|---|
| Longsword | +3 attack | Starting sword |
| Sabre | +1 attack, timing windows 50% wider | Chest near the start |
| Greatsword | +8 attack, timing windows 40% tighter | Chest on the raised section |
| Rapier | PERFECT hits deal x2 | Chest on the Shade's floating platform |
| Warden's Edge | +5 attack, perfect-parry counters deal double | Beat the Warden |

Opened chests stay open, even after resting.

## How combat works

- **Your turn:** choose Attack, Skill, Item or Swap. On attacks, a ring closes on the boss. Press when it closes for bonus damage. Missing still deals normal damage.
- **Swap:** one free swap per turn with a bench character. It doesn't use up your turn.
- **Boss turn:** the targeted character blinks red, then a square closes in on them. It lands exactly when the hit lands. Every character can defend three ways. The button you press decides which:
  - **Parry** (Z): tap exactly on the hit (±0.05 s). High risk, high reward. A perfect parry takes no damage, counterattacks and gives +1 SP. A missed parry is **BROKEN!** and takes 125% damage.
  - **Dodge** (X): tap on the hit (±0.15 s). The safe choice. No damage, no counter. A near miss (±0.25 s) is a graze for half damage.
  - **Block** (hold C): press just before the hit and hold. Easiest. You take a quarter of the damage, and the hold carries through multi-hit attacks.
  - Pressing too early locks you out of that hit, so mashing doesn't work.
  - On whole-party attacks, your one press applies to everyone. A perfect parry there is a **CHAIN PARRY**: every character who parried dashes in and hits the enemy with a normal attack, one after another.
- **Bench** characters slowly recover HP. You lose only when all six are down.
- **After losing**, more retry options unlock: instant retry after 3 losses, the boss keeps its damage after 10, and the boss starts at 1 HP after 20. Returning to the save point is always an option.

## Animation

The party breathes while idle and plays a short strike animation when attacking. The frames are cut from the PixelLab sprites by `tools/anim/cutout_anim.py` (run `python3 tools/anim/cutout_anim.py all` to rebuild them into `art/characters/anim/`). The Swordsman's swing comes from his equipped sword, so only his idle is pre-made. Enemies still use their still sprites.

## Tuning

All timing windows and damage multipliers are in `scripts/combat/tuning.gd`. Character and boss stats are generated by `tools/generate_content.gd`.

## Tests (for development)

```bash
./tools/get_godot.sh
```

```bash
./tools/run_tests.sh
```
