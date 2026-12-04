# Swordsman Swords: Design

Date: 2026-12-03
Status: Draft for review

Items marked **[builder's call]** were filled in by Claude and can be changed.

## Intent

The Swordsman can fight with a sword or empty-handed. Every sword has its own shape and its own feel, and finding new swords rewards exploring and beating the boss.

## Creator's decisions

- He **starts with the Longsword**.
- The sword is drawn in his **right hand**, in battle and in the field.
- He can fight **empty-handed**, but then **cannot use sword skills**.
- **New swords come from chests in the area, and the Warden gives a special sword** when defeated.

## Swords [builder's call]

| Sword | Shape | Effect | Where |
|---|---|---|---|
| **Longsword** | Straight, classic | +3 attack | Starting sword |
| **Sabre** | Curved, slim | +1 attack. Attack timing windows 50% wider (easier PERFECT) | Chest |
| **Greatsword** | Huge, broad | +8 attack. Attack timing windows 40% tighter | Chest |
| **Rapier** | Thin, needle-like | No attack bonus. PERFECT hits deal x2.0 instead of x1.5 | Chest |
| **Warden's Edge** | Dark heavy blade with a red glow | +5 attack. His perfect-parry counters deal double | Defeating the Warden |

- **Empty-handed:** -4 attack (fists). Sword skills (Twin Cut for now) are greyed out with "Needs a sword." Parry, dodge and block work the same either way.
- **Only the Swordsman uses swords.** The other characters keep their own built-in weapons.

## Equipment menu [builder's call]

- Opened in the field with **Enter** (gamepad **Start**).
- Lists "Unarmed" and every sword he owns. Moving the cursor shows the sword's shape, stats and effect.
- Picking one equips it immediately. Not available in battle for now.

## Chests [builder's call]

- Three chests in the area (map letter `C`): the Sabre near the start, the Greatsword on the raised section, and the Rapier on the Shade's floating platform, which needs a jump.
- Press **Up** next to a chest to open it. An opened chest stays open for the rest of the game, including after resting. Only a new game closes them again.

## Warden's reward

- Beating the Warden adds the Warden's Edge, with a message: "Obtained Warden's Edge!"
- Beating him again does not give a second one.

## Art [builder's call]

- Swords are drawn as small pixel-art shapes in code, overlaid in his right hand. This costs no PixelLab generations.
- Each sword has a distinct length, width, curve and color, so you can tell them apart.
- They can be replaced with PixelLab art later.

## Not included (yet)

- Changing swords during battle.
- Selling, upgrading or a shop.
- Weapons for the other characters.
