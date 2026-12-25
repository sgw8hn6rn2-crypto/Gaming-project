# Title Screen and Side-Scrolling Field: Design

Date: 2026-11-30
Status: Draft for review
Builds on: `2026-11-25-core-game-design.md` (combat is done and approved)

Items marked **[builder's call]** were filled in by Claude and can be changed.

## 1. Intent

Turn the combat slice into something that feels like a game from the first second: a title screen, then a 16-bit side-scrolling area you explore, where enemies roam and touching one starts the turn-based battle. The story is set aside for now, so all names and art stay placeholder.

## 2. Goals, non-goals, anti-goals

**Goals**
- A title screen that starts the game.
- A side-scrolling area with walking, jumping, ledges and a few simple obstacles (the creator's choice, option 2 of 3).
- Visible roaming enemies. Touching one starts a battle, and striking one first gives the party a head start.
- The existing Warden fight sits at the end of the area, behind the boss door.

**Non-goals (for now)**
- Story, dialogue and cutscenes.
- Saving to disk, a Continue option or settings menus.
- Final art and music.
- Multiple areas.

**Anti-goals**
- Platforming that is fiddly or punishing. This is light platforming: no instant-death pits and no precision jumps.
- Exploration that becomes a second game competing with the battles.

## 3. Approaches considered

| Option | Trade-offs | Outcome |
|---|---|---|
| Walk and explore only | Simplest, but the field feels static | Rejected |
| **Light platforming with visible enemies** | Walking feels alive and ties into combat through first strikes, with modest extra work | **Chosen by creator** |
| Full action platformer | Most exciting, but almost a second game to build and tune | Rejected |

## 4. Flow

```
Title screen -> Field (start at save point) -> walk, jump, meet enemies
   touch enemy -> Battle -> win -> back to the field, enemy gone
                          -> lose -> Defeat screen
   boss door -> Warden battle -> win -> "Area cleared" -> back to title
```

## 5. Title screen

- Placeholder game title, a scrolling 16-bit night-sky background, and a menu with **Start** and **Quit** **[builder's call]**.
- The same input grace as other menus, so mashing can't skip it.

## 6. Field

- **View:** side view at 320x180, with the camera following the player and a scrolling parallax background **[builder's call]**.
- **Level:** one area about 6 screens wide: a save point at the start, ledges and platforms, 3 roaming enemies and the boss door at the far end **[builder's call]**. Placeholder tiles are drawn as simple shapes, in the style of the battle screen.
- **Player:** the party leader as a single sprite (the first active character).
- **Controls [builder's call]:**

| Action | Keyboard | Gamepad |
|---|---|---|
| Move | Left / Right | D-pad / stick |
| Jump (hold for higher) | Z or Space | A |
| Strike (first strike on enemies) | X | X |
| Use save point / enter boss door | Up | D-pad up |

- **No falling deaths.** Gaps are small, and anything you can fall into has a way back up **[builder's call]**.

## 7. Enemies on the field

- Enemies patrol back and forth on their platform. When the player is near, they move toward them **[builder's call]**.
- **Touching** an enemy starts a battle against it.
- **First strike:** hitting an enemy with Strike before it touches you starts the battle with every party member's turn gauge half full, so the party almost always acts first **[builder's call]**.
- A defeated enemy is gone. **All enemies come back when you rest at the save point or after a loss**, in the soulslike style **[builder's call]**.
- **New regular enemy, the Shade:** HP 140, weaker than the Warden, with 2 attacks: a single-hit lunge and a 2-hit slash **[builder's call]**.

## 8. Party between fights

- **HP carries over between battles.** Only the save point fully heals the party, which gives the field real tension **[builder's call]**.
- Turn gauges reset at the start of every battle. **SP carries over** between battles, rests and retries, and resets only on a new game (changed 2026-11-30 after playtesting).
- Items carry over (3 Potions and 2 Revive Tonics for the whole area), and the save point refills them **[builder's call]**.

## 9. Losing

- **Losing to the Warden:** unchanged. The defeat screen with the tiered retry options.
- **Losing to a regular enemy:** a defeat screen with only "Return to save point". The tiered retry help is for bosses **[builder's call]**.
- Returning to the save point heals the party, refills items and respawns all enemies.

## 10. Battle changes needed

- The battle screen currently always loads the Warden. It will take an **encounter**: which enemy, its attacks, whether it is a boss, and whether the party got a first strike.
- After a battle the game returns to the field at the same spot. The defeated enemy is removed.

## 11. Done means

- The creator starts from the title screen, walks and jumps through the area, fights at least one Shade (with and without a first strike), rests at the save point, and beats or loses to the Warden. Everything flows without dead ends.
- All existing combat tests still pass, with new tests for the encounter flow, first strike, HP carry-over and respawns.

## 12. Left to the builder

- Physics values (walk speed, jump height, gravity), tuned for feel.
- Level layout details and placeholder art.
- Code structure.
