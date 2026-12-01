# Character Designs: Party Sprites (draft)

Design sheet for the six party members described in `docs/story/character_design_brief.md`.
Sprites live in `art/drafts/`. Full palettes with usage notes are in `art/drafts/palettes.md`.
Everything here is a **draft for review**. Names are still role names.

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
| Proportions | About 4 heads tall in battle and about 3 heads tall in field. Heads are slightly large so faces read at 1x |
| Transparency | Fully opaque or fully transparent pixels only (no partial alpha) |

Godot 4 import notes: in the Import dock, check that Compress > Mode is Lossless and mipmaps are off. Draw with the **Nearest** texture filter, either per node or through the project's default canvas texture filter. When a sprite has to face the other way, use `flip_h` rather than a second file.

Color counts (unique opaque colors, checked by script):

| Character | Battle | Field |
|---|---|---|
| Swordsman | 16 | 16 |
| Gunblade | 13 | 13 |
| Shield and Lance | 13 | 13 |
| Cook | 13 | 12 |
| Musician | 13 | 13 |
| Gambler | 12 | 12 |

---

## 1. Swordsman

![Swordsman](../../art/drafts/swordsman_battle_4x.png)

**Silhouette and proportions.** The "standard" body the others are measured against. Medium build, upright, shoulders square. His readable shapes are a single steel pauldron on the front shoulder, a long ponytail falling down his back, and a thin diagonal blade pointing down toward the enemy.

**Outfit and materials.** Knee-length blue travel coat (wool) with a lighter trim line down the front opening, a brown leather belt with a small steel buckle, slate trousers, and brown leather boots. One steel pauldron on the sword-arm side only, so he stays light and quick.

**Weapon.** A plain, straight single-handed sword with a simple crossguard. Idle: held in the front hand at hip height, blade angled down and forward in a relaxed low guard, ready to snap up into a combo. Field: sheathed on the hip, hilt forward.

**Hair, face and expression.** Long brown hair, gathered low at the nape with a leather tie, with loose strands over the forehead. Heavy brows and a straight mouth: calm, focused, a little stern.

**Palette.** `#141A3A` outline, `#2F5FB8` coat, `#1F3C80` coat shade, `#5D92E6` coat highlight, `#F2C9A0` skin, `#C9926A` skin shade, `#7A4A28` hair, `#4E2C18` hair shade, `#A8703E` hair highlight, `#CFD6E2` steel, `#7F8A9E` steel shade, `#FFFFFF` glint, `#6B4528` leather, `#3E2616` leather shade, `#3D4560` trousers, `#272C40` trouser shade.

**Personality.** Steady and dependable, the one who keeps the group moving. Says little, practices a lot.

**Battle pose idea.** Weight shifts to the front foot, blade raised to a middle guard pointing at the enemy, ponytail swinging back.

**Attack pose idea.** A three-beat combo: rising diagonal cut (blade smear from low left to high right), horizontal return slash, then a lunging thrust on the third timed press with the coat flaring behind him.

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

**Silhouette and proportions.** The heaviest silhouette: broad shoulders, thick legs, a tall shield covering the front half of his body, and an upright lance that rises above his head, the tallest point in the party. His head is a little smaller relative to his body so he reads as big.

**Outfit and materials.** Bronze plate (pauldrons, gauntlets, belt, tassets and greaves) over a purple tabard, with dark purple padded trousers between the knee plates and the tabard. Bronze has 3 steps (highlight, base, shade) so it reads as polished metal rather than cloth.

**Weapon.** A tall kite-shaped tower shield with a bronze rim and a purple face with a bronze diamond boss, held in the front arm and covering him from shoulder to shin. The lance has a leaf-shaped steel head, a bronze shaft and a cone-shaped bronze hand guard. Idle: lance held upright in the back hand with the butt resting on the ground, like a sentry. Field: same, at small scale.

**Hair, face and expression.** Short dark brown hair, sun-tanned skin, square jaw, firm brows. Calm and watchful.

**Palette.** `#24132F` outline, `#6B3B98` purple, `#442361` purple shade, `#9C6CCB` purple highlight, `#BF8A3E` bronze, `#7C5424` bronze shade, `#EEC67C` bronze highlight, `#E0AA80` skin, `#AE7450` skin shade, `#4A3426` hair, `#2C1D15` hair shade, `#D4D8E0` lance steel, `#858D9E` steel shade.

**Personality.** Quiet older-brother energy. Steps in front of everyone without being asked.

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

**Personality.** The party's mom-friend and morale officer. Feeds everyone first, then herself. Will absolutely hit a monster with the pan.

**Battle pose idea.** Pan held up and ready like a shield, the other hand dipping into the ingredient bag.

**Attack pose idea.** A big overhead pan swing with a "bonk" star on impact. Heal pose: tosses the contents of the pan up into the air, and a small steaming dish arcs over to an ally. For the "prep" dish, she sets down a covered pot that steams for a turn.

---

## 5. Musician

![Musician](../../art/drafts/musician_battle_4x.png)

**Silhouette and proportions.** Medium build. His shape comes from the instrument and the hat: a wide-brimmed hat with a long cream feather sweeping back, a lute whose neck points diagonally up and forward, and a short cape draped over the back shoulder.

**Outfit and materials.** Green doublet with a column of gold buttons, a cream ruff collar (theatrical touch), a dark green cape, a brown belt, plum-grey hose and tall tan boots with cream cuffs. Wide plum-grey hat with a green band.

**Instrument (creator's choice was open).** A **lute**: a pear-shaped wooden body with a round sound hole and a pale bridge, held in playing position, with the fretting hand on the neck and the strumming hand at the body. I chose a lute because its shape reads instantly at 1x and it sets up a clear pose difference between playing (support) and swinging it (emergency attack). Field: lute slung on his back.

**Hair, face and expression.** Shoulder-length near-black wavy hair under the hat. Relaxed, easy half-smile, the face of a performer who is always on stage.

**Palette.** `#10301B` outline, `#3C9A4C` green, `#22622F` green shade, `#88D46C` green highlight, `#E8C255` gold, `#F2E6BC` feather and ruff, `#C8B67E` feather shade, `#E8B48C` skin, `#B87B57` skin shade, `#2C2333` hair and hat shade, `#B56D34` lute wood and boots, `#6D3A19` wood shade and belt, `#4A3D57` hat and hose.

**Personality.** A charming wanderer who turns every campfire into a show. Hides how much he cares behind jokes and songs.

**Battle pose idea.** Strumming with his head tilted back, feather bobbing, small music-note particles drifting toward allies.

**Attack pose idea.** Song buff: a wide strum with a ring of notes expanding across the party. Rare emergency attack: swings the lute by the neck like a club, wincing at the sound it makes.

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

1. **Which cast is this?** `docs/story/world.md` describes a modern Thai city with a high-school hero (Kieth, Ju, Tori, Kate) and a hidden nightly "reflection". This brief asks for six adults in a grounded-fantasy look. I followed the brief. Are these six a separate cast, older versions, or meant to replace the school group? The answer changes the costumes a lot, for example school uniforms versus travel gear.
2. **Gambler's look.** OK with black hair, crimson eyes and a jaw bandage? Should the "grin when hurt" be a dedicated hurt frame (I recommend it)?
3. **Musician's instrument.** A lute is used here. Prefer a fiddle (a sharper, more theatrical pose) or a drum (stronger rhythm-game tie-in for the timing system)?
4. **Cook's weapon.** A frying pan with an egg in it reads clearly. Do you also want a ladle as a second weapon or an upgrade?
5. **Gunblade details.** Is the hip-held "rifle" carry right for her, or would you prefer the blade resting on her shoulder? Should the chamber glow change color per ammo type?
6. **Swordsman's hair.** Tied low at the nape (current) or loose? Loose hair is harder to keep readable while animating.
7. **Shield and Lance.** No helmet, so his face shows. Should he have a helmet for a "full armor" variant?
8. **Ages.** All six are drawn as adults in their twenties to early thirties, with the Shield and Lance man slightly older. Any specific ages?
9. **Animation scope.** These are single idle frames. Before production we need frame counts. Suggested starting point: battle idle 4, attack 6 to 8, hurt 2, KO 3; field walk 4 to 6 per direction.
