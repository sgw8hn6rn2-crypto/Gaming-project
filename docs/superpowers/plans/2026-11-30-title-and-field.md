# Title Screen and Field Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A title screen leading into a side-scrolling 16-bit area with light platforming and roaming enemies that start turn-based battles, ending at the Warden's door.

**Architecture:**
- Battles become data-driven through an `Encounter` resource.
- The autoload `GameState` owns everything that outlives a scene: the persistent party, items, defeated enemies, the player's field position and the pending encounter. Its rules are plain methods, so they can be unit-tested.
- The field level is built from an ASCII map in code: tiles, collision, spawns.
- Player and enemies are `CharacterBody2D` nodes drawn as placeholder shapes.

**Tech Stack:** Godot 4.6.1, GDScript, the project's own headless test runner (`./tools/run_tests.sh`).

**Spec:** `docs/superpowers/specs/2026-11-30-title-and-field-design.md`

## Global Constraints

- 320x180 base resolution, integer scaling, nearest filtering (unchanged).
- Story is set aside. All names and art are placeholders.
- Field controls:
  - Move: Left/Right (`ui_left`/`ui_right`).
  - Jump: `action` (Z, Space, A). Holding gives a higher jump.
  - Strike: new action `strike` (X key, joypad button 2).
  - Interact: `ui_up`.
- No falling deaths. The bottom row of the level is solid across its full width.
- First strike: every party member's turn gauge starts at 50 (half of `Tuning.GAUGE_FULL`).
- Shade stats: HP 140, ATK 18, DEF 6, SPD 10. Attacks:
  - Lunge: power 1.2, hit at `[0.9]`, weight 3.
  - Twin Slash: power 0.7, hits at `[0.7, 1.0]`, weight 2.
- HP carries over between battles. SP and turn gauges reset at the start of each battle.
- Items carry over, starting at `{ "potion": 3, "revive": 2 }`.
- Resting at the save point fully heals the party, refills items and respawns every enemy. Losing and choosing "Return to save point" counts as resting.
- Tiered loss assist applies to bosses only. Losing to a regular enemy offers only `SAVE_POINT`.
- All existing tests keep passing.

## Review Focus

1. **Returning to the field after a battle.**
   - The player reappears where the fight started, not at the level start.
   - The defeated enemy is gone, and other enemies are not.
   - Pinned in Task 2 (`test_victory_marks_enemy_defeated`, `test_player_position_kept`).
2. **Instant retry after losing to the Warden.** It must still be a Warden fight with the right starting HP, not a Shade fight left over from earlier. Pinned in Task 2 (`test_retry_keeps_boss_encounter`).
3. **A party with knocked-out members after a won battle.** They stay knocked out in the field and the next battle until the party rests. They never come back at full HP by accident. Pinned in Task 2 (`test_ko_persists_until_rest`).
4. **Touching an enemy twice in the same frame,** for example a strike and a touch together. Exactly one battle starts. Pinned in Task 5 (`test_only_one_encounter_starts`).
5. **Holding jump from the title screen into the field.** Pressing Start must not also make the player jump, or skip anything. Covered by the existing input grace pattern in Task 3 (`test_title_ignores_input_right_after_opening`).

---

## File Structure

```
scripts/combat/encounter.gd        Resource: enemy data, attacks, boss flag, id
scripts/combat/content.gd          + shade(), shade_attacks(), encounter(id)
scripts/combat/party.gd            + reset_for_battle()
scripts/combat/battle_controller.gd + first_strike and shared items
scripts/autoload/game_state.gd     Party/items/defeated/position/encounter rules
scripts/field/level_map.gd         ASCII map and its parser
scenes/title/title.tscn + .gd      Title screen
scenes/field/field.tscn + .gd      Builds level, camera, background, spawns
scenes/field/player.gd             CharacterBody2D: walk, jump, strike
scenes/field/field_enemy.gd        CharacterBody2D: patrol, chase, touch/strike
scenes/battle/battle.gd            Reads encounter, returns to field
scenes/defeat/defeat.gd            Boss-only assist options; save point -> rest
scenes/save_point/                 Removed (replaced by the field)
data/bosses/shade.tres, data/bosses/shade_attacks/*.tres
```

---

### Task 1: Encounters, Shade content, first strike and shared items

**Files:** Create `scripts/combat/encounter.gd`. Modify `content.gd`, `party.gd`, `battle_controller.gd`, `tools/generate_content.gd`. Test `tests/unit/test_encounter.gd`, plus additions to `test_battle_controller.gd` and `test_party.gd`.

**Interfaces:**
- Produces: `class_name Encounter extends RefCounted` with:
  - `id: StringName`, `enemy: BattlerData`, `attacks: Array[BossAttack]`, `is_boss: bool`
  - `static func make(id: StringName, enemy: BattlerData, attacks: Array[BossAttack], is_boss: bool) -> Encounter`
- Produces in `Content`:
  - `shade() -> BattlerData`
  - `shade_attacks() -> Array[BossAttack]`
  - `encounter(id: StringName) -> Encounter`. `&"warden"` is a boss and `&"shade"` is not.
- Produces `Party.reset_for_battle()`: SP 0 and gauge 0 for all 6 members, with HP untouched.
- Changes `BattleController._init(party, boss, attacks, seed, boss_start_hp := -1, first_strike := false, items := {})`:
  - An empty `items` uses the default `{ "potion": 3, "revive": 2 }`. Otherwise the controller uses the passed dictionary by reference, so spending persists.
  - `first_strike` sets every active member's gauge to 50 before the timeline is built.

- [ ] **Step 1:** Write the tests:
  - `test_encounter.gd`:
    - `test_shade_loads`: HP 140, 2 attacks, every first hit time at least 0.5.
    - `test_encounter_ids`: `encounter(&"warden").is_boss == true` and `encounter(&"shade").is_boss == false`.
  - `test_party.gd`:
    - `test_reset_for_battle_keeps_hp`: damage a member, set SP 3 and gauge 40. After reset, HP is unchanged, SP 0, gauge 0.
  - `test_battle_controller.gd`:
    - `test_first_strike_party_acts_first`: party speeds 10, boss speed 12. Without first strike the first actor is the boss. With it, the first actor is a party member.
    - `test_shared_items_persist`: pass `items := {"potion": 1, "revive": 0}` and use a potion. The caller's dictionary now shows `potion == 0`.
- [ ] **Step 2:** Run `./tools/run_tests.sh`. Expected: the new tests fail.
- [ ] **Step 3:** Implement. Add `_attack("shade_lunge", ...)` and `_attack("shade_twin_slash", ...)` to the generator under `res://data/bosses/shade_attacks/`, add `shade.tres` with the Global Constraints stats, and regenerate.
- [ ] **Step 4:** Run tests. Expected: all pass.
- [ ] **Step 5:** Commit: `feat: encounters, Shade enemy, first strike and shared items`

### Task 2: GameState field rules

**Files:** Modify `scripts/autoload/game_state.gd`. Test `tests/unit/test_game_state.gd`, which uses `load("res://scripts/autoload/game_state.gd").new()` for a fresh instance.

**Interfaces:**
- Produces on `GameState`:
  - `party: Party`, built lazily by `get_party() -> Party` from `Content.build_party()`
  - `items: Dictionary`
  - `defeated: Dictionary`, keyed by enemy instance id (`StringName`)
  - `player_position: Vector2` (`Vector2.INF` means the save point)
  - `encounter: Encounter`, `encounter_enemy_id: StringName`, `first_strike: bool`
- Methods:
  - `start_encounter(enc: Encounter, enemy_id: StringName, first_strike: bool, at: Vector2) -> void`
  - `finish_battle(victory: bool) -> void`. On victory with a non-boss encounter it marks `defeated[enemy_id]`. On victory it clears `encounter`. On defeat it keeps `encounter` for retries.
  - `rest() -> void`: `party.full_restore_all()`, items refilled, `defeated` cleared, `player_position = Vector2.INF`, `encounter = null`.
  - `is_defeated(enemy_id: StringName) -> bool`
- Keeps `loss_assist` and `pending_boss_start_hp`.

- [ ] **Step 1:** Write the tests:
  - `test_victory_marks_enemy_defeated`: start the shade encounter `&"e1"` and win. `is_defeated(&"e1")` is true, `is_defeated(&"e2")` is false, and `encounter == null`.
  - `test_player_position_kept`: start at `Vector2(300, 100)` and win. `player_position == Vector2(300, 100)`.
  - `test_retry_keeps_boss_encounter`: start the warden encounter and lose. `encounter.id == &"warden"`.
  - `test_ko_persists_until_rest`: KO a party member and win a battle. The member is still KO. After `rest()` the member is at full HP.
  - `test_rest_refills_and_respawns`: spend a potion and mark an enemy defeated. After `rest()`, items equal the defaults, `defeated` is empty and `player_position == Vector2.INF`.
- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: pass.
- [ ] **Step 5:** Commit: `feat: GameState keeps party, items, defeated enemies and field position`

### Task 3: Title screen

**Files:** Create `scenes/title/title.tscn` and `scenes/title/title.gd`. Modify `project.godot`: set the main scene to the title and add the `strike` action (X key physical code 88, joypad button 2). Test `tests/unit/test_title.gd`.

**Interfaces:**
- Produces: `title.gd` with `options := ["Start", "Quit"]`, `accepts_input() -> bool` (0.5 s grace, same as `defeat.gd`), and `start_game()`.
  - `start_game()` calls `GameState.rest()` and changes to `res://scenes/field/field.tscn`.
  - Draws a placeholder title "UNTITLED RPG" and a scrolling star field.

- [ ] **Step 1:** Write the tests:
  - `test_title_instantiates`
  - `test_main_scene_is_title`
  - `test_title_ignores_input_right_after_opening`
  - Edit `test_flow_scenes_load.gd`: drop the save point tests, because Task 6 deletes that scene.
- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: pass.
- [ ] **Step 5:** Commit: `feat: title screen`

### Task 4: Level map

**Files:** Create `scripts/field/level_map.gd`. Test `tests/unit/test_level_map.gd`.

**Interfaces:**
- Produces: `class_name LevelMap extends RefCounted` with:
  - `const TILE := 16`, `const ROWS: PackedStringArray` (the level, 11 rows by about 120 columns)
  - `func _init(rows := ROWS)`
  - `is_solid(cx: int, cy: int) -> bool`
  - `width_px() -> int`
  - `spawns(ch: String) -> Array[Vector2]`, with feet positions in pixels for each char
  - `solid_runs() -> Array[Rect2]`, merged horizontal runs for collision
- Map characters:
  - `#` solid
  - `.` empty
  - `P` player start
  - `S` save point
  - `E` enemy
  - `B` boss door
- Enemy ids are `StringName("e%d" % index)` in map reading order.
- Layout: save point near the start, 3 `E`, ledges at 1 to 3 tiles high (jump height covers 3 tiles), `B` in the last screen. The bottom row is all `#`.

- [ ] **Step 1:** Write the tests:
  - `test_counts`: one `P`, one `S`, one `B`, three `E`.
  - `test_bottom_row_solid`: every column of the last row is solid.
  - `test_runs_cover_solids`: the summed width of `solid_runs()` equals the solid tile count times 16.
  - `test_reachable_heights`: no column's top surface is more than 3 tiles above its left neighbor's, so there are no impossible climbs.
- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: pass.
- [ ] **Step 5:** Commit: `feat: ASCII level map for the field`

### Task 5: Field scene, player and enemies

**Files:** Create `scenes/field/field.tscn`, `field.gd`, `player.gd` and `field_enemy.gd`. Test `tests/unit/test_field.gd`.

**Interfaces:**
- Consumes: `LevelMap`, `GameState` (Task 2), `Content.encounter` (Task 1).
- Produces:
  - `field.gd`, with:
    - `map: LevelMap`, `player`, `enemies: Dictionary` (id to node)
    - `begin_encounter(enemy_id: StringName, first_strike: bool) -> void`. It is guarded by `_encounter_started`, so only the first call acts. It calls `GameState.start_encounter(Content.encounter(&"shade"), enemy_id, first_strike, player.position)` and changes to the battle scene.
    - `enter_boss_door() -> void`: the same flow with `Content.encounter(&"warden")`, id `&"warden"` and no first strike.
    - `use_save_point() -> void`: calls `GameState.rest()`, respawns enemies by reloading the scene, and shows "Rested".
  - Field setup:
    - Builds a `StaticBody2D` with one `CollisionShape2D` per `solid_runs()` rect.
    - Spawns the player at `GameState.player_position`, or at `S` when it is INF.
    - Spawns an enemy per `E` unless it is `is_defeated`.
    - Adds a `Camera2D` with limits `0..width_px()` and `0..180`.
    - Draws the tiles and a 2-layer parallax night skyline (0.2x and 0.5x camera).
  - `player.gd` (`CharacterBody2D`, 12x22 box):
    - Walk 90 px/s, gravity 700, jump velocity -260, release-to-cut 0.5.
    - Strike shows a 16x14 hitbox in front for 0.15 s, with a 0.35 s cooldown.
    - Exposes `strike_rect() -> Rect2` (empty when not striking) and `facing: int`.
  - `field_enemy.gd` (`CharacterBody2D`, 14x18):
    - Patrols ±40 px at 30 px/s and chases at 55 px/s when the player is within 90 px horizontally and 24 px vertically.
    - `enemy_id: StringName`.
    - Each physics frame: if `player.strike_rect()` overlaps it, call `field.begin_encounter(enemy_id, true)`. Otherwise, if its body overlaps the player's, call `field.begin_encounter(enemy_id, false)`.
  - Interact: `ui_up` within 16 px of `S` calls `use_save_point()`, and within 16 px of `B` calls `enter_boss_door()`. A small "↑" prompt shows when in range.

- [ ] **Step 1:** Write the tests (each adds the field to the root and frees it after):
  - `test_spawns_three_enemies`: with nothing defeated there are 3 enemies.
  - `test_defeated_enemy_not_spawned`: with `GameState.defeated[&"e1"] = true` there are 2 enemies and none has id `e1`.
  - `test_player_starts_at_saved_position`: with `GameState.player_position = Vector2(200, 100)`, the player is at that spot.
  - `test_only_one_encounter_starts`: stub the scene change with a `change_scene_enabled := false` flag on `field.gd`. Call `begin_encounter(&"e0", true)` and then `begin_encounter(&"e1", false)`. `GameState.encounter_enemy_id == &"e0"` and `GameState.first_strike == true`.
  - `test_boss_door_sets_warden`: `enter_boss_door()` with scene change disabled gives `GameState.encounter.id == &"warden"`.
  - Every test resets with `GameState.rest()` first.
- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run tests and a headless smoke run (`.godot-bin/godot --headless --path . --quit-after 300`). Expected: pass, with no errors.
- [ ] **Step 5:** Commit: `feat: side-scrolling field with player, enemies, save point and boss door`

### Task 6: Battle and defeat wired to encounters

**Files:** Modify `scenes/battle/battle.gd` and `scenes/defeat/defeat.gd`. Delete `scenes/save_point/`. Test with additions to `test_battle_scene_loads.gd` and `test_flow_scenes_load.gd`.

**Interfaces:**
- `battle.gd` setup:
  - Reads `GameState.encounter`, falling back to `Content.encounter(&"warden")` when null so the existing tests keep working.
  - Uses `GameState.get_party()` (calling `reset_for_battle()` first), `GameState.items` and `GameState.first_strike`.
  - Boss start HP comes from `pending_boss_start_hp`, and only when `is_boss`.
- On end:
  - Victory: calls `GameState.finish_battle(true)`. A boss victory shows "Area cleared! Press action" and goes to the title. A regular victory shows "Victory! Press action" and goes to the field.
  - Defeat: calls `GameState.finish_battle(false)` and records a loss with `loss_assist` only if `is_boss`, then goes to the defeat screen.
- `defeat.gd`:
  - `options` is `loss_assist.options(id)` for a boss encounter and `[SAVE_POINT]` otherwise.
  - Retry options load the battle scene, and the encounter is kept.
  - `SAVE_POINT` calls `GameState.rest()` and loads the field.
  - The party is fully restored on retry. A retry calls `party.full_restore_all()` and refills items, as the original spec says ("Party is fully healed on any retry").

- [ ] **Step 1:** Write the tests:
  - `test_battle_uses_pending_encounter`: with the shade encounter set in GameState, the battle's `boss.data.id == &"shade"`.
  - `test_battle_uses_persistent_party_hp`: damage the GameState party member 0 by 30. In battle, that battler's HP is `max - 30`.
  - `test_defeat_regular_enemy_only_save_point`: with the shade encounter, losses at 21 give `options == [SAVE_POINT]`.
  - Keep the existing defeat assist test passing with the warden encounter.
- [ ] **Step 2:** Run. Expected: fail.
- [ ] **Step 3:** Implement, and delete the save point scene and its test references.
- [ ] **Step 4:** Run tests and a headless smoke run. Expected: pass, with no errors.
- [ ] **Step 5:** Commit: `feat: battles run from field encounters; defeat returns to save point`

### Task 7: Playtest handoff

- [ ] **Step 1:** Update the README controls and flow, covering the title, field controls, first strike, resting and HP carry-over.
- [ ] **Step 2:** Record a short headless clip of the title and field to check rendering.
- [ ] **Step 3:** Run the full suite. Expected: all pass.
- [ ] **Step 4:** Commit and push.
