# Character Designs: Party Sprites (draft)

Design sheet for the six party members described in `docs/story/character_design_brief.md`.
Sprites live in `art/drafts/`. Full palettes with usage notes are in `art/drafts/palettes.md`.
Everything here is a **draft for review**. Names are still role names.

These six are the game's main cast. They replace the earlier high-school cast idea in `docs/story/world.md`, which is out of date on this point.

![Lineup](../../art/drafts/lineup_4x.png)

## Shared style rules (art bible)

| Rule | Value |
|---|---|
| Base resolution | 480x270, whole-number scaling, nearest-neighbor |
| Battle sprite | 32x48 px, idle, **faces left** (party stands on the right) |
| Field sprite | 16x24 px, standing, **faces right** |
| Ground line | Feet end on row 46 (battle) and row 22 (field); the outline sits on the last row. Pivot = bottom center (16, 47) battle, (8, 23) field |
| Palette | 12 to 16 colors per character, shared by battle and field sprites |
| Outline | 1 px, a dark tone of the signature color (never pure black). Separate props (weapons, shields, cards) get their own outline so they read against the body |
| Shading | 2 to 3 steps per material, light from the upper left |
| Ages | Everyone is about **18 to 25**. Faces are drawn young: large eyes, small noses and mouths, soft jaws, no stubble or lines |
| Proportions | About 4 heads tall in battle and about 3 heads tall in field. Heads are slightly large so faces read at 1x |
| Transparency | Fully opaque or fully transparent pixels only (no partial alpha) |

Godot 4 import notes: in the Import dock, check that Compress > Mode is Lossless and mipmaps are off. Draw with the **Nearest** texture filter, either per node or through the project's default canvas texture filter. When a sprite has to face the other way, use `flip_h` rather than a second file.

Color counts (unique opaque colors, checked by script):

| Character | Battle | Field |
|---|---|---|
| Swordsman (first draft) | 16 | 16 |
| Swordsman v2 (style test, 64x64 / 24x32) | 27 | 26 |
| Gunblade | 13 | 13 |
| Shield and Lance | 13 | 12 |
| Cook | 13 | 12 |
| Musician | 13 | 13 |
| Gambler | 12 | 12 |

---

## 1. Swordsman (redesign, v2 style test)

![Swordsman v2](../../art/drafts/style_test_v2/swordsman_battle_4x.png)

> Creator redesign: modern and cool, not medieval. The v2 sprite is a **style and scale test** in `art/drafts/style_test_v2/` (64x64 battle canvas, 24x32 field). The first-draft sprite `art/drafts/swordsman_battle.png` is kept for comparison until the new style and size are approved for the whole party.

**Silhouette and proportions.** About 3 heads tall, with a large head and anime proportions; a lean, clearly male young adult. His idle is a **dynamic battle stance**, not a standing pose:
- a wide, low stance with the front knee bent and the back leg stretched behind;
- weight forward;
- a long sword held two-handed at the hip, its blade a big diagonal pointing up toward the enemy.

The long jacket tails sweep out behind him and spiky locks of hair stream back, so the outline reads as motion even when he is still.

**Outfit and materials.** No armor. A blue long jacket (signature color) worn open, with a popped collar and long split tails, over a dark fitted shirt. Dark fitted trousers, a brown leather belt with a steel buckle, and brown boots. **Chains** are part of the look:
- one runs diagonally across the chest;
- one hangs in a loop from the belt;
- one is wrapped around the sword's pommel and dangles below the grip.

**Weapon.** A single sleek, slightly oversized straight sword. It has a 5 px wide blade with specular pops along the lit edge, a short angled crossguard, a dark leather grip and a steel pommel with the chain wrapped around it. Battle idle: two-handed grip at the front hip, blade raised diagonally toward the enemy. Field: held loosely in one hand at his side, tip down and forward.

**Hair, face and expression.** Long loose brown hair in big spiky clumps: bangs pointing down over the forehead, layered spikes sweeping back, and long locks down his back ending in sharp tips. Clumps are separated by dark seams with a lit strand above each and a warm specular band on the crown. Sharp, cool face: half-lidded narrow eyes, brows angled down toward the nose, a straight mouth and a V-shaped jaw. Age 18 to 25.

**Palette (v2, 27 colors in battle, 26 in field).** Each ramp runs outline, shade, base, light, specular:
- hair `#22100C` `#5C2C1A` `#8E4E2A` `#C98544` `#FFD08A`
- skin `#4A1C1C` `#C46E55` `#F0AD85` `#FFDAB5`
- jacket blue `#0B1240` `#1D36A0` `#2C62E0` `#5AA2FF` `#C4ECFF`
- trousers and shirt `#0A0A16` `#262A44` `#3B4166` `#5E6898`
- leather `#1C0E0A` `#4A2A1A` `#74462A` `#A8703E`
- steel and chains `#121628` `#5E6A88` `#AAB8D0` `#E4EEFF` `#FFFFFF`

The outline is solid and uses the darkest step of whichever material it touches (never pure black).

**Personality.** Cool and quiet on the surface, all focus in a fight. Says little, practices a lot, and never lets the others see him sweat.

**Battle pose idea.** Already the idle: low stance with the sword raised. For "ready", the coat tails and hair sway on a 4-frame loop, and the chains swing slightly behind the motion.

**Attack pose idea.** A three-beat combo:
1. A rising diagonal slash with a long blue-white smear.
2. A spinning horizontal cut that whips the jacket tails and chains around.
3. On the third timed press, a lunging thrust with a speed-line burst. The chain on the pommel snaps straight behind the sword.

---

## 2. Gunblade

![Gunblade](../../art/drafts/gunblade_battle_4x.png)

**Silhouette and proportions.** Slim, upright frame made wide by the weapon: a heavy slab held level across her body, like hip-firing a rifle. The long coat flares out behind her at knee height, which gives her a triangular lower half that no one else in the party has.

**Outfit and materials.** Fitted cyan long coat with a high collar and a lighter front seam, a gunmetal belt, a dark steel-grey bodysuit underneath, and knee-high gunmetal boots with steel soles. Clean, practical, slightly military.

**Weapon (original design).** A broad single-edged blade fused with a long gun:
- A steel barrel runs along the **spine** of the blade, with the muzzle near the tip.
- A boxy gunmetal **receiver** sits where a sword's guard would be, with a small **orange firing-chamber light** that can glow when a shot is loaded.
- A **pistol grip** drops from the back of the receiver.
- A darker groove (fuller) runs down the flat of the blade, and the bottom edge carries a bright edge line.

There is no revolver cylinder, no ornate guard, and no chain charms, so it stays clear of well-known gunblade looks. Idle: gripped at the back hip with the blade level and pointing at the enemy, the off hand under the blade to take its weight. Field: carried on her back with the receiver and glow light peeking over the shoulder.

**Hair, face and expression.** White hair in a rounded, chin-length bob with a long side lock framing the face, shaded in cool grey-blue. Neutral, cool expression: she reads the fight before she pulls the trigger.

**Palette.** `#0E2B35` outline, `#2AA3BF` coat, `#186578` coat shade, `#80DCEA` coat highlight, `#F4F5FA` hair and edge glint, `#B9C1D4` hair shade, `#F6D3B8` skin, `#D29E80` skin shade, `#C3CDD8` blade steel, `#76828F` steel shade and barrel, `#3A4352` gunmetal, `#26303C` bodysuit, `#FF9440` chamber glow.

**Personality.** Precise and dry-humored. Waits for the perfect moment, then commits completely.

**Battle pose idea.** Blade raised to shoulder height, muzzle aimed at the enemy, chamber light glowing orange, back foot braced for recoil.

**Attack pose idea.** Heavy downward cleave. On a well-timed press the barrel fires at impact: a muzzle flash at the tip, a recoil kick that lifts the blade, and a bright orange burst on the enemy.

---

## 3. Shield and Lance

![Shield and Lance](../../art/drafts/shield_lance_battle_4x.png)

**Silhouette and proportions.** The heaviest silhouette: broad shoulders, thick legs, a tall shield covering the front half of his body, and an upright lance that rises above his head, the tallest point in the party. His head is a little smaller relative to his body so he reads as big, but he is a young man (late teens to early twenties) who simply grew up broad, not a veteran.

**Outfit and materials.** Bronze plate (pauldrons, gauntlets, belt, tassets and greaves) over a purple tabard, with dark purple padded trousers between the knee plates and the tabard. Bronze has 3 steps (highlight, base, shade) so it reads as polished metal rather than cloth.

**Head armor.** An open-face bronze **half-helm**: a rounded skullcap with a bright brow guard and a dark rim right above the eyebrows. It leaves the whole face visible and shows short hair at the nape. It also gives him a hard, rounded top to his silhouette that matches the shield rim.

**Weapon.** A tall kite-shaped tower shield with a bronze rim and a purple face with a bronze diamond boss, held in the front arm and covering him from shoulder to shin. The lance has a leaf-shaped steel head, a bronze shaft and a cone-shaped bronze hand guard. Idle: lance held upright in the back hand with the butt resting on the ground, like a sentry. Field: same, at small scale.

**Hair, face and expression.** Short dark brown hair, mostly under the helm, and sun-tanned skin. Young face with a soft jaw, large eyes and a small mouth. Calm and watchful.

**Palette.** `#24132F` outline, `#6B3B98` purple, `#442361` purple shade, `#9C6CCB` purple highlight, `#BF8A3E` bronze armor and helm, `#7C5424` bronze shade, `#EEC67C` bronze highlight and brow guard, `#E0AA80` skin, `#AE7450` skin shade, `#4A3426` hair, `#2C1D15` hair shade, `#D4D8E0` lance steel, `#858D9E` steel shade.

**Personality.** Earnest and protective, and a little shy outside a fight. Steps in front of everyone without being asked.

**Battle pose idea.** Shield planted forward, body crouched behind it, lance lowered to rest on the top of the shield and point at the enemy.

**Attack pose idea.** Short charge with the shield leading, then a straight, slow, powerful lance thrust from behind the shield, with a long speed line along the lance. Block pose: shield raised high, with a bronze spark on contact.

---

## 4. Cook

![Cook](../../art/drafts/cook_battle_4x.png)

**Silhouette and proportions.** Round and soft: the widest body in the party, a round face, short stubby legs and a full skirt. A round bun at the back and the kerchief knot on top make a friendly "rounded" head shape. Nothing in her outline is sharp.

**Outfit and materials.** Orange blouse with short puffed sleeves, a long orange skirt, a big cream apron with a pocket, an orange kerchief over her hair, and brown shoes. A burlap ingredient bag on the back hip with a green leek poking out.

**Weapon.** A copper frying pan with a tinned interior and a wooden handle, with a fried egg in it, held out in front of her like she is serving the party. The egg makes the pan read as cooking gear at 1x. Field: pan in hand, bag on the hip.

**Hair, face and expression.** Auburn hair, mostly under the kerchief, with a bun. Round face with rosy cheeks, big dark eyes and a small open smile. Warm and welcoming.

**Palette.** `#3D1F0E` outline, `#E8892A` orange, `#A9561A` orange shade, `#FFC35E` orange highlight and pan rim, `#F7ECD3` apron, `#CDB48E` apron shade and burlap, `#F3C39A` skin, `#CF8E66` skin shade, `#EA7A6C` blush, `#8C3D22` hair, `#58230F` hair shade, handle and shoes, `#C9CFD6` pan interior, `#7FB446` leek.

**Personality.** The party's big-sister type and morale officer. Feeds everyone first, then herself. Will absolutely hit a monster with the pan.

**Battle pose idea.** Pan held up and ready like a shield, the other hand dipping into the ingredient bag.

**Attack pose idea.** A big overhead pan swing with a "bonk" star on impact. Heal pose: tosses the contents of the pan up into the air, and a small steaming dish arcs over to an ally. For the "prep" dish, she sets down a covered pot that steams for a turn.

---

## 5. Musician (trumpeter)

![Musician](../../art/drafts/musician_battle_4x.png)

**Silhouette and proportions.** Medium build, a young man. His shape comes from the **trumpet raised to his lips with the bell pointing at the enemy**: a bright brass flare at head height on the left side of the sprite, which no one else in the party has. A peaked bandsman's cap and a short cape over the back shoulder complete the outline.

**Outfit and materials (performer / bugler).** Green bandsman jacket with **cream braid (frogging)** across the chest and brass buttons at the end of each braid, a cream high collar, a dark belt with a brass buckle, and a short dark-green cape. Plum-grey trousers with a green side stripe and tall black boots. A green peaked cap with a black peak and a brass badge. The look says "parade musician" rather than "wandering minstrel".

**Instrument (original design).** A compact brass trumpet: a wide flared bell, one straight main tube to the mouthpiece, three valve caps on top with a short lower loop under them, and a **green cord with a tassel** hanging from the lower loop as his signature-color accent. Idle: raised to his lips with one hand around the valves, bell toward the enemy. Field: carried level in one hand at his side, bell forward.

**Hair, face and expression.** Messy near-black hair poking out under the cap at the back. Young face, eyes looking down the trumpet, cheeks set to blow. Confident showman.

**Palette.** `#10301B` outline, `#3C9A4C` green, `#22622F` green shade, `#88D46C` green highlight, `#F2E6BC` cream braid, `#C8B67E` braid shade, `#FBE58E` brass highlight, `#E0A532` brass, `#8F5E18` brass shade, `#ECBB93` skin, `#BB7F5B` skin shade, `#2C2333` hair, cap peak and boots, `#4A3D57` trousers.

**Personality.** Loud, cheerful and a bit of a show-off, the one who plays the party's "charge" call. Under the noise he watches everyone's stamina closely.

**Battle pose idea.** Trumpet lowered to chest height, swinging gently in rhythm, cap tipped back, foot tapping the beat for the timing window.

**Attack pose idea.** Song buff: he leans back, points the bell up and blasts a fanfare. Brass-yellow note shapes and a ring of sound lines expand over the party. Offensive variant: a short sharp blast straight at the enemy, with a cone of sound lines from the bell and a small recoil step back. Heal over time: a soft muted melody with small green notes drifting down onto allies.

---

## 6. Gambler

![Gambler](../../art/drafts/gambler_battle_4x.png)

**Silhouette and proportions.** Slim and angular, with a deliberately **reckless stance**: legs wide apart, front leg thrust forward, hip cocked, the back hand on her hip with the elbow out, and the front hand holding up two cards. A die hangs in the air beside her, mid-toss. Crimson coat-tails flick out behind her. Every shape leans forward or out, never closed.

**Outfit and materials (fully covered, dealer fashion).** White long-sleeved shirt with puffed shoulders, a **crimson corset vest** over the shirt with a highlight seam, a dark belt with gold studs, crimson coat-tails at the back, fitted dark trousers, black gloves, and tall crimson boots. The playing-card motif comes from the cards themselves (crimson patterned card backs) and the dice. Nothing about the outfit is revealing. Her allure comes from confidence and color, not skin.

**Weapon.** Cards and dice. Idle: two cards fanned between gloved fingers at chest height, facing the enemy, and a white die floating beside her hip as if she just flicked it up. Field: a card held out in front.

**Hair, face and expression.** Long near-black hair with violet sheen, worn loose down her back. Very pale skin. Half-lidded eyes with crimson irises, a lopsided grin, and a small **adhesive bandage on her jaw**. That bandage and the grin carry the "enjoys the risk, maybe a bit too much" side, which belongs in **expression and animation** (grinning when hit), not in the costume.

**Palette.** `#2E0A15` outline, `#C3203C` crimson, `#7C1026` crimson shade and eyes, `#F05A6C` crimson highlight, `#FCEFE8` pale skin, `#DCBFBA` skin shade, `#382C42` hair, gloves and trousers, `#6F5C80` sheen, `#211A29` deep shade, `#F4F3F8` shirt, cards and dice, `#B9B6C9` white shade, `#E3B94F` gold studs and earring.

**Personality.** A thrill-seeker who bets big because losing feels almost as alive as winning. Her teammates worry. She grins.

**Battle pose idea.** Shuffling cards from hand to hand in an arc, the die bouncing on the back of her glove, her smile widening when she is low on HP.

**Attack pose idea.** Roll the Dice: tosses two dice high, and they land on the enemy as glowing faces showing the multiplier. Card Draw: flicks a single card that spins toward the target and flips to reveal the effect. Backfire: the card flips the wrong way, she staggers, and her hurt frame shows a grin instead of a wince.

---

## Open questions for the creator

1. **Musician's trumpet pose.** Idle is drawn with the trumpet at his lips. Do you prefer that, or a calmer idle with it at his side (and raised only for songs)? The at-the-lips version reads more clearly at 1x.
2. **Cook's weapon.** A frying pan with an egg in it reads clearly. Do you also want a ladle as a second weapon or an upgrade?
3. **Gunblade details.** Is the hip-held "rifle" carry right for her, or would you prefer the blade resting on her shoulder? Should the chamber glow change color per ammo type?
4. **Exact ages.** Everyone is drawn as 18 to 25. Do you want specific ages per character (for example, who is the youngest)?
5. **Animation scope.** These are single idle frames. Before production we need frame counts. Suggested starting point: battle idle 4, attack 6 to 8, hurt 2 (the Gambler's hurt frame grins), KO 3; field walk 4 to 6 per direction.
