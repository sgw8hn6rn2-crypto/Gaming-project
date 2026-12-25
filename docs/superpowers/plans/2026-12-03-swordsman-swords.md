# Swordsman Swords Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** The Swordsman equips one of several swords (or none). Each sword has its own shape and battle effect. Swords are found in chests or won from the Warden, and are chosen in a field Equipment menu.

**Architecture:**
- `WeaponData` resources describe each sword.
- `Battler.weapon` holds the equipped one, and `BattleController` reads its modifiers.
- `GameState` owns sword ownership, opened chests and the Warden reward.
- `SwordArt` draws each sword as cached pixel art in code, and battle and field overlay it at the Swordsman's right hand.
- Chests are a new map letter `C`.

**Tech Stack:** Godot 4.7, GDScript, `./tools/run_tests.sh` (unit tests plus e2e).

**Spec:** `docs/superpowers/specs/2026-12-03-swordsman-swords-design.md`

## Global Constraints

- **Swords** (attack bonus, attack-window multiplier, PERFECT multiplier):

| Sword | Attack bonus | Window multiplier | PERFECT multiplier |
|---|---|---|---|
| `longsword` | +3 | 1.0 | 1.5 |
| `sabre` | +1 | 1.5 | 1.5 |
| `greatsword` | +8 | 0.6 | 1.5 |
| `rapier` | 0 | 1.0 | 2.0 |
| `wardens_edge` | +5 | 1.0 | 1.5 (perfect-parry counters x2) |

- Unarmed: -4 attack. Skills with `requires_sword` are refused, and the menu shows "Needs a sword."
- Only characters with `BattlerData.uses_swords` (the Swordsman, id `ren`) can equip swords.
- He starts with the Longsword owned and equipped. `new_game()` resets ownership, chests and the equipped sword.
- Chests: map letter `C`. They hold `sabre`, `greatsword` and `rapier` in map reading order. Opened chests survive `rest()`.
- Warden victory grants `wardens_edge` once.
- Equipment menu: new action `menu` (Enter, joypad Start = button 6), field only.

## Review Focus

1. **Unequipping a sword while Twin Cut is mid-menu, and skills shown as enabled while unarmed.** The menu must grey out sword skills and the controller must refuse them. Pinned: Task 2 `test_unarmed_refuses_sword_skill`, Task 6 `test_menu_greys_sword_skill_when_unarmed`.
2. **Opening the same chest twice, or after resting.** No second copy, and the chest stays open. Pinned: Task 3 `test_open_chest_once`, `test_chests_stay_open_after_rest`.
3. **Beating the Warden twice.** Only one Warden's Edge. Pinned: Task 3 `test_wardens_edge_once`.
4. **Swordsman benched or knocked out while the Equipment menu opens.** The menu still edits his sword. Pinned: Task 5 `test_equip_menu_targets_swordsman_anywhere`.
5. **New game after collecting swords.** Back to the Longsword only. Pinned: Task 3 `test_new_game_resets_swords`.

---

### Task 1: Sword data

**Files:**
- Create: `scripts/combat/weapon_data.gd`
- Modify: `scripts/combat/content.gd`, `scripts/combat/battler.gd`, `scripts/combat/battler_data.gd`, `scripts/combat/skill_data.gd`, `tools/generate_content.gd` (`uses_swords` for `ren`, `requires_sword` for Twin Cut)
- Test: `tests/unit/test_weapons.gd`

**Interfaces:**
- `class_name WeaponData extends RefCounted` with `id: StringName`, `display_name`, `description`, `atk_bonus: int`, `window_mult: float`, `perfect_mult: float`, `counter_mult: float` (default 1.0) and `color: Color`.
- `Content.sword(id: StringName) -> WeaponData` (null for an unknown id) and `Content.SWORD_IDS` (in the order of the table above).
- `Battler.weapon: WeaponData` (null means unarmed) and `Battler.attack_power() -> int`. That is `data.atk + weapon.atk_bonus`, or `data.atk - 4` when unarmed for a `uses_swords` character, or plain `data.atk` otherwise.
- `BattlerData.uses_swords: bool` and `SkillData.requires_sword: bool`.

- [ ] **Step 1: Write the failing tests:**
  - `test_sword_table`: the values from Global Constraints.
  - `test_attack_power`: `ren` with the Longsword gives 22 + 3. Unarmed gives 22 - 4. A non-sword character gives plain attack.
  - `test_twin_cut_requires_sword`.
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement,** then regenerate content.
- [ ] **Step 4: Run the tests.** Expected: PASS.
- [ ] **Step 5: Commit:** `feat: sword data`

### Task 2: Swords in battle

**Files:**
- Modify: `scripts/combat/timing_judge.gd` (`judge_attack(delta, window_mult := 1.0)`), `scripts/combat/battle_controller.gd`
- Test: `tests/unit/test_battle_controller.gd`

**Interfaces:**
- The controller uses `actor.attack_power()` for player damage, the weapon's `window_mult` and `perfect_mult` for timed attacks, the defender's `counter_mult` for perfect-parry counters, and `attack_power()` for first strike and chain hits.
- `choose_skill` returns false when `skill.requires_sword` and `actor.weapon == null`.

- [ ] **Step 1: Write the failing tests:**
  - `test_sabre_widens_perfect_window`: delta 0.08 is PERFECT with the sabre and GOOD with the longsword.
  - `test_rapier_perfect_double`
  - `test_greatsword_tightens_window`: delta 0.05 is GOOD.
  - `test_unarmed_refuses_sword_skill`
  - `test_wardens_edge_counter_double`
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests.** Expected: PASS, including all existing tests.
- [ ] **Step 5: Commit:** `feat: swords change battle damage and timing`

### Task 3: Ownership, chests and the Warden reward

**Files:**
- Modify: `scripts/autoload/game_state.gd`
- Test: `tests/unit/test_game_state.gd`

**Interfaces:**
- `owned_swords: Array[StringName]` (starts as `[&"longsword"]`)
- `opened_chests: Dictionary`
- `swordsman() -> Battler`: the party member with `uses_swords`, active or bench.
- `equip_sword(id: StringName) -> bool`: an empty id means unarmed. It is refused if the sword isn't owned.
- `open_chest(chest_id: StringName, sword_id: StringName) -> bool`: false if already opened.
- `grant_sword(id) -> bool`: false if already owned.
- `new_game()` equips the Longsword.
- `finish_battle(true)` with a Warden encounter calls `grant_sword(&"wardens_edge")` and sets `last_reward: StringName`.

- [ ] **Step 1: Write the failing tests:**
  - `test_starts_with_longsword_equipped`
  - `test_open_chest_once`
  - `test_chests_stay_open_after_rest`
  - `test_wardens_edge_once`
  - `test_equip_only_owned`
  - `test_new_game_resets_swords`
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests.** Expected: PASS.
- [ ] **Step 5: Commit:** `feat: sword ownership, chests and Warden reward`

### Task 4: Sword art

**Files:**
- Create: `scripts/art/sword_art.gd`
- Modify: `scenes/battle/battle.gd`, `scenes/field/player.gd`, `scenes/field/field.gd`
- Test: `tests/unit/test_sword_art.gd`

**Interfaces:**
- `class_name SwordArt` with:
  - `static func texture(id: StringName, facing_left: bool) -> Texture2D`: a cached `ImageTexture` built pixel by pixel. The blade points down and forward. The shape is distinct per sword: length, width, curve (sabre), guard and colour.
  - `static func hand_offset(facing_left: bool) -> Vector2`: the right-hand grip, relative to the 48x48 sprite's top-left, measured from `swordsman_west.png` and `swordsman_east.png`.
- Battle and field draw the sword over the Swordsman sprite when `weapon != null`.

- [ ] **Step 1: Write the failing tests:**
  - `test_each_sword_texture_distinct`: all 5 textures are non-null, and no two have the same opaque-pixel count and size.
  - `test_facing_mirrors`
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement.** Warm the textures in scene setup (see the white-texture note in `Content.warm_sprites`).
- [ ] **Step 4: Run the tests,** then record frames to check the sword sits in his hand.
- [ ] **Step 5: Commit:** `feat: swords drawn in the swordsman's right hand`

### Task 5: Chests and the Equipment menu in the field

**Files:**
- Modify: `scripts/field/level_map.gd` (3 `C` tiles, one on a raised spot), `scenes/field/field.gd`, `project.godot` (the `menu` action)
- Create: `scenes/field/equip_menu.gd`
- Test: `tests/unit/test_field.gd`, `tests/unit/test_level_map.gd`

**Interfaces:**
- `LevelMap.chest_ids() -> Array[StringName]` (`c0`, `c1`, `c2`)
- `field.CHEST_SWORDS := [&"sabre", &"greatsword", &"rapier"]`
- `field.open_chest_at_player() -> bool`: Up next to a chest opens it and shows "Obtained <Sword>!"
- `field.open_equip_menu()`: the `menu` action toggles it. While it's open, the player can't move.
- `equip_menu.gd` (Control): lists "Unarmed" followed by the owned swords, shows the highlighted sword's description and stats, and equips on confirm.

- [ ] **Step 1: Write the failing tests:**
  - `test_three_chests`
  - `test_open_chest_gives_sword`: standing at chest c0 and calling `open_chest_at_player()` makes `sabre` owned.
  - `test_opened_chest_drawn_open`: in `field.opened` state.
  - `test_equip_menu_lists_owned`
  - `test_equip_menu_targets_swordsman_anywhere`: with the swordsman benched, equipping still changes his weapon.
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement.**
- [ ] **Step 4: Run the tests.** Expected: PASS.
- [ ] **Step 5: Commit:** `feat: chests and equipment menu`

### Task 6: Battle menu gating and reward message, docs, e2e

**Files:**
- Modify: `scenes/battle/ui/action_menu.gd`, `scenes/battle/battle.gd`, `README.md`, `tests/e2e/run_e2e.gd`
- Test: `tests/unit/test_screen_layout.gd`

- [ ] **Step 1: Write the failing tests:**
  - `test_menu_greys_sword_skill_when_unarmed`: the entry is disabled and its description is "Needs a sword."
  - e2e `chest_and_equip`: walk to chest c0, open it, open the menu, equip the sabre, then enter a Shade battle with the swordsman's weapon set to the sabre.
- [ ] **Step 2: Run the tests.** Expected: FAIL.
- [ ] **Step 3: Implement.** A Warden victory shows "Obtained Warden's Edge!" when `GameState.last_reward` is set. Update the README controls and the sword list.
- [ ] **Step 4: Run the full suite.** Expected: all pass.
- [ ] **Step 5: Commit and push.**
