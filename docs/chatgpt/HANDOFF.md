# ChatGPT art handoff

ChatGPT makes the artwork. Claude builds the game and decides the specs, and turns ChatGPT's images into game frames with `tools/art_import/import_sheet.py`.

## How to use this file

1. Open a new ChatGPT conversation, or a ChatGPT Project so it remembers everything.
2. Upload these images from `docs/chatgpt/reference/`:
   - `01_characters_current.png`
   - `02_battle_screen.png`
   - `03_field_screen.png`
   - `04_pixel_grid_example.png`
3. Paste **Message 1** below.
4. Then send the asset requests in order, one per message. Each request says which `ref_*.png` image to attach.
5. Save each finished image into `art/incoming/` with the exact file name given in the request.
6. If a frame looks wrong, ask ChatGPT to redo only that sheet. Use the fix phrases at the bottom of this file.
7. When a few sheets are done, commit and push them in GitHub Desktop, then tell Claude "art is in". Claude imports them, wires them into the game and checks them in motion.

---

## Message 1 (paste first, with the 4 reference images)

```
You are the pixel artist for my game. Another developer (Claude) builds the code and has fixed the specs below. Your job is only to draw the art exactly to these specs. Please don't change designs or add ideas unless I ask.

THE GAME
A 16-bit turn-based RPG in the style of SNES-era games. Battles use timing: players press buttons on time to attack harder, parry, dodge or block. The mood is a slightly dark fantasy city at night. The screen is 480 x 270 pixels. Image 02 is the battle screen and image 03 is the side-scrolling field.

THE CHARACTERS (image 01)
Party: Swordsman, Gunblade, Lancer (shield and lance), Cook (healer with a frying pan). Two more are coming: Musician and Gambler.
Enemies: the Shade (small shadow creature) and the Warden (armored boss).
These existing designs are final, except the Gunblade, who gets a redesign. New art must match them: same face, hair, colors, outfit, proportions and outline.

STYLE RULES (follow these for every image)
1. True pixel art. Every pixel is a crisp, hard-edged square. No anti-aliasing, blur, gradients, glow, soft shading or painterly texture.
2. Characters sit on a 48 x 48 pixel grid (the Warden is 64 x 64), and each grid pixel is drawn as a large square block. Image 04 shows the scale.
3. Limited palette, about 16 to 32 colors per character. Dark outline, 1 pixel thick, like the reference.
4. Three-quarter view. Party members face LEFT, toward the enemy, as in image 01. Enemies face RIGHT, toward the party.
5. Background: solid flat magenta #FF00FF filling the whole image. No floor, shadow, text, labels, numbers, borders or grid lines.
6. Animation sheets: all frames in ONE horizontal row, evenly spaced, with clear magenta space between frames so no two frames touch. The character is the same size in every frame and the feet stand on the same height in every frame. Landscape image, 1536 x 1024.
7. Keep the design identical in every frame. Only the pose changes.

I will send requests one at a time. Each request names the reference to follow. Reply "ready" if this is clear.
```

---

## Asset requests (send in this order)

Each request below: attach the named reference image, paste the text, and save the result to `art/incoming/<file name>`.

### Part A. New and redesigned characters (single image, 1 frame)

**A1. Musician.** Attach `ref_swordsman.png` for style and size. Save as `musician_base.png`.
```
New party member: the Musician. Same style, size, outline and three-quarter left-facing view as the attached Swordsman. One single character, centered, standing in an idle pose.
Adult man in his mid 20s, slender, relaxed charming smile, half-lidded easygoing eyes, wavy chestnut hair to the chin, green cap with a feather. Short green cape over a cream shirt, dark green vest with gold buttons, brown trousers, soft brown boots. Holds a wooden lute across his chest, one hand on the strings. Signature color: green.
Follow all style rules from Message 1. Square image, 1024 x 1024, magenta background.
```

**A2. Gambler.** Attach `ref_cook.png` for style and size. Save as `gambler_base.png`.
```
New party member: the Gambler. Same style, size, outline and three-quarter left-facing view as the attached Cook. One single character, centered, in a confident, slightly leaning idle pose.
Adult woman in her mid 20s, slender, very pale skin, long wavy black hair with a crimson streak, sharp eyes and a reckless grin. Casino dealer outfit: fitted crimson vest with black card-suit trim over a white long-sleeve blouse, black fingerless gloves, black trousers, black heeled boots. Small bandages on one cheek and one arm. A fan of playing cards in one hand, two red dice in the other. Tasteful, fully clothed. Signature color: crimson.
Follow all style rules from Message 1. Square image, 1024 x 1024, magenta background.
```

**A3. Gunblade redesign.** Attach `ref_gunblade.png`. Save as `gunblade_base.png`.
```
Redesign the weapon of this character, the Gunblade. Keep her exactly the same: white shoulder-length hair, cyan and steel-grey jacket, black gloves, grey trousers, black boots, same face and pose direction (three-quarter, facing left).
The new weapon must clearly read as BOTH a gun and a sword at 48 x 48: a heavy single-edged blade with a revolver cylinder and trigger guard built into the hilt, and a short dark gun barrel running along the back of the blade with a visible muzzle near the tip. She holds it in both hands, angled across her body, blade pointing forward and down. One single character, centered.
Follow all style rules from Message 1. Square image, 1024 x 1024, magenta background.
```

### Part B. Party animations

Make these for each party member in this order: **Lancer, Cook, Gunblade, Swordsman, Musician, Gambler.** Use the new `*_base.png` as the reference for Gunblade, Musician and Gambler, and `ref_<name>.png` for the others.

Replace `<NAME>` with the character name and `<file>` with: `shield_lance`, `cook`, `gunblade`, `swordsman`, `musician`, `gambler`.

**Swordsman note:** the game draws his sword itself, so his idle, walk, hurt and KO frames must show him **empty-handed**, right hand closed as if holding a grip. Skip B2 (attack) for him.

**B1. Idle (4 frames).** Save as `<file>_idle.png`.
```
Idle animation for the attached character, <NAME>. 4 frames in one row: a slow breathing loop. Frame 1 neutral, frame 2 chest rises 1 pixel, frame 3 shoulders and head up 1 pixel, frame 4 settling back. Tiny movements only. Feet stay planted. The weapon moves with the body.
Follow all style rules from Message 1: same design, facing left, magenta background, 1536 x 1024, frames evenly spaced and not touching.
```

**B2. Attack (4 frames).** Save as `<file>_strike.png`. Use the attack line for this character:
- Lancer: "draws the lance back, then thrusts it straight forward (left) at full reach, shield held close"
- Cook: "swings the frying pan back over her shoulder, then smashes it forward and down"
- Gunblade: "raises the gunblade back, then slashes forward and down, with a small muzzle flash from the barrel on the impact frame"
- Musician: "swings the lute back, then strikes a loud chord with a burst of 2 or 3 small pixel music notes flying forward"
- Gambler: "pulls back, then flicks 3 playing cards forward like throwing knives"
```
Attack animation for the attached character, <NAME>, who <attack line>. 4 frames in one row: 1 wind-up, 2 strike, 3 full reach (the impact, the most extended pose), 4 recover back toward idle. Feet stay roughly in place. Lean into the attack.
Follow all style rules from Message 1: same design, facing left, magenta background, 1536 x 1024, frames evenly spaced with plenty of magenta between them so the weapon never touches the next frame.
```

**B3. Hurt and KO (2 frames).** Save as `<file>_hurt.png`.
```
Two poses for the attached character, <NAME>, in one row. Frame 1, HURT: recoiling from a hit, body bent back away from the left, eyes shut in pain. Frame 2, KNOCKED OUT: kneeling on one knee, head down, weapon resting on the ground.
Follow all style rules from Message 1: same design, facing left, magenta background, 1536 x 1024, frames evenly spaced.
```

**B4. Walk (4 frames).** Save as `<file>_walk.png`.
```
Walk cycle for the attached character, <NAME>, for a side-scrolling field. 4 frames in one row: 1 contact (left foot forward), 2 passing, 3 contact (right foot forward), 4 passing. Arms swing slightly, and the body bobs 1 pixel on the passing frames. Walking toward the left, three-quarter view.
Follow all style rules from Message 1: same design, magenta background, 1536 x 1024, frames evenly spaced.
```

### Part C. Enemy animations (enemies face RIGHT)

**C1. Shade idle.** Attach `ref_shade.png`. Save as `shade_idle.png`.
```
Idle animation for the attached enemy, the Shade, facing right. 4 frames in one row: it floats, bobbing 2 pixels up and down, with the smoky tendrils at the bottom drifting and the red eye flickering on frame 3.
Follow all style rules from Message 1: same design, magenta background, 1536 x 1024, frames evenly spaced.
```

**C2. Shade attack.** Attach `ref_shade.png`. Save as `shade_strike.png`.
```
Attack animation for the attached enemy, the Shade, facing right. 4 frames in one row: 1 pulls back and claws rise, 2 lunges right, 3 full claw swipe to the right (impact), 4 drifts back.
Follow all style rules from Message 1: same design, magenta background, 1536 x 1024, frames evenly spaced.
```

**C3. Warden idle.** Attach `ref_warden.png`. Save as `warden_idle.png`.
```
Idle animation for the attached boss, the Warden, on a 64 x 64 grid, facing right. 4 frames in one row: heavy slow breathing, shoulders rise 1 pixel, and the red cracks in the armor pulse brighter on frame 3.
Follow all style rules from Message 1: same design, magenta background, 1536 x 1024, frames evenly spaced.
```

**C4. Warden attack.** Attach `ref_warden.png`. Save as `warden_strike.png`.
```
Attack animation for the attached boss, the Warden, on a 64 x 64 grid, facing right. He holds a huge two-handed war hammer. 4 frames in one row: 1 lifts the hammer high overhead, 2 starts the swing, 3 slams the hammer down to the ground in front of him to the right (impact, with a few pixel debris chunks), 4 straightens up.
Follow all style rules from Message 1: same design, magenta background, 1536 x 1024, frames evenly spaced with plenty of space so the hammer never touches the next frame.
```

### Part D. Backgrounds (last)

**D1. Battle backdrop.** Attach `02_battle_screen.png`. Save as `battle_bg.png`.
```
A battle background for the attached battle screen. A ruined stone plaza in a fantasy city at night: cracked flagstones in the lower third where the characters stand, broken pillars and dark buildings behind, a large pale moon, deep blue and violet sky. Keep the center of the lower third calm and fairly dark so the characters stay readable. No characters, no UI, no text.
Pixel art at 480 x 270 resolution, each pixel drawn as a crisp square, limited palette of about 32 colors, no blur or gradients. Landscape image, 1536 x 1024. (Claude crops it to the screen.)
```

**D2. Title screen.** Save as `title_bg.png`.
```
A title screen illustration for the same game: the four party members (Swordsman, Gunblade, Lancer, Cook, as in image 01) seen from behind, standing on a rooftop looking at a moonlit fantasy city at night. Leave the upper third empty sky for the game title, which Claude adds. No text.
Pixel art at 480 x 270 resolution, each pixel drawn as a crisp square, limited palette, no blur or gradients. Landscape image, 1536 x 1024.
```

---

## Fix phrases (when ChatGPT drifts)

- Blurry or painterly: "Redo it as true pixel art: hard square pixels, no anti-aliasing, no gradients, flat colors only."
- Design changed: "Keep the design identical to the attached reference. Only the pose should change."
- Frames touching or uneven: "Redo with the frames evenly spaced in one row and wide magenta gaps between them."
- Wrong direction: "The character must face left, toward the enemy, in three-quarter view." (Enemies: "face right".)
- Too detailed: "Simplify to read clearly at 48 x 48 pixels, as in image 04."
- Extra frames or text: "Exactly 4 frames, no text, no labels, no numbers."

## For Claude (importing)

For each sheet in `art/incoming/`:

```bash
python3 -I tools/art_import/import_sheet.py art/incoming/cook_idle.png cook idle --frames 4 --palette art/characters/cook_south-west.png --preview /tmp/pv.png
```

- Party: the defaults (`--height 46 --canvas 64x48`).
- Warden: `--height 62 --canvas 80x64`.
- Enemies face right: pass `--face right`. Enemy frames are not wired into battle yet.
- Hurt, KO and walk frames are not wired yet either.
- Base images for new characters: import with `--frames 1 --canvas 48x48`, then build the `*_south-west.png` view (and its mirror for `south-east`).
