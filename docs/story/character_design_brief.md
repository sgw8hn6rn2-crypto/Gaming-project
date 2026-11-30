# Character Design Brief: 16-bit Party Sprites

Hand this file to a character-design or game-graphics agent. It is self-contained.

## The game

- A 16-bit style turn-based RPG with soulslike timing combat (parry, dodge, block), built in Godot 4.7.
- Base resolution **480x270**, scaled up by whole numbers with nearest-neighbour filtering, so pixels stay crisp.
- Tone: grounded fantasy. **All characters are human. No magic.**
- Story, names and setting are not decided yet. Use the role names below.
- Current art is placeholder coloured rectangles. These designs will replace them.

## The six characters

All six are **adults**. Keep every design tasteful: no nudity or explicit content.

| # | Role | Gender | Look (creator's direction) | Party slot |
|---|---|---|---|---|
| 1 | **Swordsman** | Man | Long brown hair | Active |
| 2 | **Gunblade** | Woman | White hair | Active |
| 3 | **Shield and Lance** | Man | Short hair | Active |
| 4 | **Cook** | Woman | Chubby but charming | Active (healer) |
| 5 | **Musician** | Man | (open) | Bench (support) |
| 6 | **Gambler** | Woman | Alluring and confident, pale white skin, a thrill-seeker with a masochistic streak | Bench (risky damage) |

### Role notes (use these to inform silhouette, outfit and pose)

- **Swordsman:** a balanced fighter with fast combo strikes. Single sword. Practical travel or armoured clothing.
- **Gunblade:** a heavy blade with a firing trigger, giving burst damage with explosive shots. Her weapon should read clearly as a sword fused with a gun mechanism. Do not copy any existing game's gunblade design or character.
- **Shield and Lance:** a tank who protects the party. Large shield and long lance. A heavy, sturdy silhouette.
- **Cook:** the healer, through meals and food rather than magic. Apron, a ladle or pan as a weapon, a bag of ingredients. Warm, friendly and round-faced.
- **Musician:** support through songs. He carries an instrument you choose (lute, fiddle, horn, drum...). Theatrical or wandering-performer clothing.
- **Gambler:** huge damage that can backfire, so her team worries about her. Dice and cards as weapons. Casino or dealer fashion: corset vest, gloves, a playing-card motif. Her masochistic, risk-loving side shows in **personality and expression** (a grin when hurt, small bandages, a reckless stance), not in revealing or explicit design.

## Pixel art style

- **16-bit era look**, with a limited palette per character: about **12 to 16 colours**, including outline and shading.
- Clean 1-pixel dark outlines (not pure black; use a dark tone of the main colour). 2 to 3 shade steps per material.
- Each character needs a **distinct silhouette** and a **signature colour** so they read at a glance:

| Character | Suggested signature colour |
|---|---|
| Swordsman | Blue |
| Gunblade | Cyan or steel |
| Shield and Lance | Purple or bronze |
| Cook | Warm yellow or orange |
| Musician | Green |
| Gambler | Crimson red |

## Deliverables

Put every file in `art/drafts/` (create it if needed) and the design sheet in `docs/story/character_designs.md`.

1. **Battle sprite, one per character:** **32x48 px**, a standing idle pose **facing left**, because the party stands on the right and faces the enemy on the left. Transparent PNG.
   File: `art/drafts/<role>_battle.png`, using the roles `swordsman`, `gunblade`, `shield_lance`, `cook`, `musician` and `gambler`.
2. **Field sprite, one per character:** **16x24 px**, standing and facing right, for the side-scrolling map. Transparent PNG.
   File: `art/drafts/<role>_field.png`
3. **Preview images**, scaled 4x with nearest-neighbour so they're easy to view:
   - `art/drafts/<role>_battle_4x.png`
   - `art/drafts/lineup_4x.png`: all six battle sprites side by side on a dark background (`#1b1b26`), each with its role name under it.
4. **Palette file:** `art/drafts/palettes.md`, listing each character's hex colours and what each is used for (skin, hair, outline...).
5. **Design sheet:** `docs/story/character_designs.md`, with one section per character covering:
   - Silhouette and proportions
   - Outfit and materials
   - Weapon (and how it is held in the idle pose)
   - Hair, face and expression
   - Palette (the hex list)
   - Personality in one or two lines
   - Ideas for a battle pose and an attack pose (text only, no extra sprites needed)

## How to make the sprites

- If you have no image tool, draw the sprites **pixel by pixel in code**, for example Python with Pillow: define each sprite as a grid of palette indices and save it as PNG. Check every image by viewing it before you finish.
- Keep sprites readable at 1x. Small details that only show at 4x are a bonus, not the core of the design.
- Do not trace, copy or imitate any existing game's characters, sprites or official art.

## Do not

- Change any game code, scenes or data files. This is design only.
- Commit to git. Leave the files for review.

## When you finish

Reply with:
- the list of files created
- a short description of each character's design choices
- anything you were unsure about, as questions for the creator
