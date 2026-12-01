# Neo-Retro Style Guide (style test, Swordsman)

This is the proposed look for redoing all six party sprites. It takes **style traits** from modern neo-retro and classic 2D JRPG pixel art: chibi-leaning proportions, selective outlines, rich hue-shifted ramps and clustered shading. It does not copy any specific game's characters, sprites, poses or art. Our approved designs (outfits, weapons, colors, poses) stay exactly as they are; only the rendering changes.

Files in this folder:

| File | Size | Notes |
|---|---|---|
| `swordsman_A_battle.png` | 32x48 | Option A, current battle size, faces left |
| `swordsman_B_battle.png` | 48x64 | Option B, larger battle size, faces left |
| `swordsman_B_field.png` | 24x32 | Option B field sprite, faces right |
| `*_4x.png` | 4x | Nearest-neighbor previews |
| `compare_4x.png` | | Current vs A vs B at 4x on `#1B1B26` |

Source: `art/drafts/tools/c_swordsman_style.py` (part maps, ramps, overrides) and `art/drafts/tools/style_lib.py` (shading engine). Rebuild with `python3 art/drafts/tools/c_swordsman_style.py`. The approved sprites and `make_sprites.py` are untouched.

## 1. Proportions

| Sprite | Canvas | Head height | Body (neck to sole) | Heads tall | Ground row |
|---|---|---|---|---|---|
| A battle | 32x48 | 14 px | 32 px | about 3.3 | feet end on row 46, outline on 47 |
| B battle | 48x64 | 20 px | 42 px | about 3.1 | feet end on row 62, outline on 63 |
| B field | 24x32 | 9 px | 19 px | about 3.1 | feet end on row 30, outline on 31 |

- Expressive head, but young adult (18 to 25), not a child. To keep it adult: normal-length legs (not stubby), a defined chin and jaw corner, and shoulders as wide as the head.
- Eyes: 3 rows tall (A and B battle), 2 rows (field). The top row is a dark lash line, the middle row holds a 1 px warm-white glint on the **front** side, and the bottom row is lighter iris. The near eye is 1 px wider than the far eye (3/4 view).
- Pivot: bottom center of the feet.

## 2. Light

- **One key light, from the upper front of the character.** "Front" is the side facing the enemy (and slightly toward the viewer). Battle sprites face left, so the key light comes from the **upper-left** of the battle sprite. Field sprites face right, so it comes from the **upper-right** of the field sprite, which matches "upper front-right". In the source every sprite is drawn facing left and field sprites are mirrored, so the light rule is the same in every map.
- **Rim light:** a 1 px cool, light rim on the **back** edge (screen right in battle) of hair and torso only, above the belt. Use step 3 of the material.
- **Cast shadows** from above: under the bangs, under the chin, under the pauldron, under the belt. Use one step darker than the surface would be.

## 3. Ramps and hue shifting

Every material has **5 steps**: 0 = darkest (shadow-side outline and deep creases), 1 = shadow, 2 = base, 3 = lit, 4 = highlight. Trousers use 4 steps. As a ramp goes darker it moves **toward blue/purple and gets more saturated**. As it goes lighter it moves **toward yellow/warm and gets slightly less saturated**.

| Material | 0 deep | 1 shadow | 2 base | 3 lit | 4 highlight | Hue shift |
|---|---|---|---|---|---|---|
| Hair (brown) | `#2B1530` | `#5A2C2E` | `#8A4A30` | `#B8743C` | `#E6AE62` | plum shadow to golden highlight |
| Skin | `#6B2F3F` | `#B65D55` | `#E08F6E` | `#F7C294` | `#FFF0CF` | rose-plum shadow to cream highlight |
| Coat (signature blue) | `#1C1C4F` | `#263F96` | `#3462C8` | `#4F93E6` | `#92D0F2` | violet-navy shadow to sky/cyan highlight |
| Steel | `#26264D` | `#56658F` | `#9AA9C6` | `#D6E0EC` | `#FFFBE6` | indigo shadow to warm-white glint |
| Leather | `#2B1622` | `#5C2F27` | `#8C5033` | `#BB7D47` | `#E8B26A` | wine shadow to honey highlight |
| Trousers | `#1B1A35` | `#2F3560` | `#4A5384` | `#6C7AAC` | | navy-slate, cool throughout |

Fixed details reuse ramp steps instead of adding colors: lash/pupil = coat 0, iris = coat 3, eye glint = steel 4, mouth = skin 1, brows = hair 1, buckle = leather 4.

**Budget:** 20 to 32 colors per character. The test uses **29** in every sprite: 5 materials x 5 steps + 4 trouser steps, all used. Other characters should follow the same structure: skin and hair ramps, the signature-color ramp, one ramp per major secondary material, and one accent.

## 4. Outlines (sel-out)

- No black outlines and **no single outline color**. Each outline pixel takes a color from the material it touches:
  - On the **shadow side** (back and bottom edges): step **0** of that material.
  - On the **lit side** (front and top edges): step **1**. This makes it lighter and lets the form glow into the background.
- Outlines are 1 px and 4-connected (no diagonal corner pixels). That rounds corners and acts as anti-aliasing on curves.
- **Interior lines are avoided.** Shapes separate by value: the front sleeve's shadow side sits against the torso's lit edge; the cast shadow under the belt separates belt and skirt. The only interior dark marks are the eyes, brows, mouth and hair-lock seams.

## 5. Shading rules (clusters, no pillow shading)

- Treat limbs, torso and hair locks as **cylinders lit from the front**:
  - a 1 px lit edge (step 3) on the front side;
  - base (step 2) in the middle;
  - a shadow band (step 1) on the back side, about **35%** of the shape's width.
  
  Do this per shape, not per outline. That is what keeps it from becoming pillow shading.
- Faces get a narrower shadow band (about **18%**) and sit one step lighter (base = step 3), so the face reads at 1x.
- Top surfaces open to the sky gain one step; surfaces under an overhang lose one step.
- **Highlights (step 4) are hand-placed clusters**, never single noisy pixels scattered over a surface:
  - hair: a shine arc of 4 to 6 px on the upper front of the head;
  - metal: a 2 to 3 px glint on the pauldron and a glint every 3 to 4 rows down the blade's front edge;
  - leather: 1 to 2 px on the boot toe;
  - skin: 1 px on the nose tip;
  - coat: 2 px on the lit collar trim and the shoulder top.
- **Hair locks:** each lock edge is a step-1 seam with a step-3 strand directly in front of it (lit side). Locks curve down the back and end in ragged 1 to 2 px tips that break the silhouette.
- No dithering, no noise, no gradients, no partial alpha. Clusters should be at least 2 px wherever possible.

## 6. Checklist for the other five characters

1. Draw a part map (one letter per form: hair, face, neck, torso, sleeve, skirt, legs, boots, prop). Give separate forms separate letters even when they share a material.
2. Build 5-step ramps with hue shift (shadows cool, highlights warm), keeping the approved signature color as step 2.
3. Run the engine, then hand-place highlight clusters, hair seams and glints.
4. Check at 1x on `#1B1B26`: the silhouette, the weapon and the face must read. Then check at 4x for stray single pixels.
5. Check programmatically: canvas size, 20 to 32 opaque colors, zero partial-alpha pixels, ground row.
