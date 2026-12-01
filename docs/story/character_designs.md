# Character Designs: Party Sprites (draft)

Design sheet for the six party members described in `docs/story/character_design_brief.md`.
Sprites live in `art/drafts/`. Full palettes with usage notes are in `art/drafts/palettes.md`.
Everything here is a **draft for review**. Names are still role names.

These six are the game's main cast. They replace the earlier high-school cast idea in `docs/story/world.md`, which is out of date on this point.

![Lineup](../../art/drafts/lineup_4x.png)

## Shared style rules (art bible)

**Chosen art direction: the first-draft style.** That means 32x48 battle sprites and 16x24 field sprites, a standing idle pose, 12 to 16 colors per character, crisp 1 px dark outlines, and the sources and rules in `art/drafts/tools/` (`make_sprites.py`). Two alternative style tests were reviewed and **rejected** by the creator. Their files are kept for reference only and are not the direction: `art/drafts/style_test/` (soft selective-outline neo-retro, 29 colors) and `art/drafts/style_test_v2/` (64x64 anime action stance). The only idea carried over from them is the Swordsman's modern jacket-and-chains outfit.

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
| Eyes (shared style) | Modeled on the Swordsman. **Battle:** each eye is 1 px wide and 2 px tall, the far eye 4 px in front of the near eye. A 2 px brow sits directly above each eye, starting over the eye and extending 1 px toward the back of the head, in the character's hair shade. There are no whites or glints. **Field:** single 1 px eyes 3 px apart, no brows. Each character keeps their own eye color: the dark tone of their signature color, or crimson for the Gambler. Personality changes only the brows and mouth: softer, lighter brows plus blush and an open smile for the Cook, and a lopsided grin for the Gambler |
| Transparency | Fully opaque or fully transparent pixels only (no partial alpha) |

Godot 4 import notes: in the Import dock, check that Compress > Mode is Lossless and mipmaps are off. Draw with the **Nearest** texture filter, either per node or through the project's default canvas texture filter. When a sprite has to face the other way, use `flip_h` rather than a second file.

Color counts (unique opaque colors, checked by script):

| Character | Battle | Field |
|---|---|---|
| Swordsman | 16 | 16 |
| Gunblade | 13 | 13 |
| Shield and Lance | 14 | 13 |
| Cook | 13 | 12 |
| Musician | 13 | 13 |
| Gambler | 12 | 12 |

---

## 1. Swordsman

![Swordsman](../../art/drafts/swordsman_battle_4x.png)

**Silhouette and proportions.** The "standard" body the others are measured against: a lean young man standing upright with square shoulders. His readable shapes are:
- an open blue jacket with a raised collar and tails that flare out behind him to the knees;
- a bright steel chain slanting across his chest;
- long loose hair spilling down his back in ragged tips;
- a thin diagonal blade pointing down toward the enemy.

**Outfit and materials.** Modern and cool, with no armor.
- A blue long jacket worn open, with a raised collar and light-blue lapels running down the front edges.
- A dark fitted shirt and dark fitted trousers.
- A brown leather belt with a small bright buckle, and brown leather boots.
- **Steel chains** that share the sword's steel colors: one runs diagonally across the chest from the collar to the opposite hip (the main read at 1x), and a short loop hangs from the belt over the front of the trousers.

**Weapon.** A plain, straight single-handed sword with a simple crossguard. Idle: held in the front hand at hip height, blade angled down and forward in a relaxed low guard, ready to snap up into a combo. Field: held at his side, hilt at the hip.

**Hair, face and expression.** Long brown hair worn **loose** (not tied), falling past his shoulders down his back, with strands over the forehead. Young male face (18 to 25) with straight brows and a small, set mouth: calm, focused, a little stern. Animation note: give the hair, jacket tails and chains 1 to 2 frames of follow-through in the idle and attack cycles.

**Palette (16 colors).** `#141A3A` outline and eyes, `#2F5FB8` jacket, `#1F3C80` jacket shade, `#5D92E6` jacket highlight, collar and lapels, `#F2C9A0` skin, `#C9926A` skin shade, `#7A4A28` hair, `#4E2C18` hair shade, `#A8703E` hair highlight, `#CFD6E2` steel (blade, chains), `#7F8A9E` steel shade, `#FFFFFF` glint and buckle, `#6B4528` leather, `#3E2616` leather shade, `#3D4560` shirt and trousers, `#272C40` trouser shade.

**Personality.** Steady and dependable, the one who keeps the group moving. Cool and quiet on the surface; says little, practices a lot.

**Battle pose idea.** Weight shifts to the front foot, blade raised to a middle guard pointing at the enemy, hair and jacket tails swinging back, and the chest chain catching the light.

**Attack pose idea.** A three-beat combo:
1. A rising diagonal cut, with a blade smear from low left to high right.
2. A horizontal return slash that whips the jacket tails and belt chain around.
3. On the third timed press, a lunging thrust with the jacket flaring behind him.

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

**Silhouette and proportions.** The heaviest silhouette: broad shoulders, thick legs, a tall shield covering the front half of his body, and an upright jousting lance whose cone rises above his head, the tallest point in the party. His head is a little smaller relative to his body so he reads as big, but he is a young man (18 to 25) who simply grew up broad, not a veteran.

**Outfit and materials.** **Black plate with white trim**:
- black pauldrons, gauntlets, tassets and greaves;
- white edges on the pauldrons, the tasset hems, the front edge of each greave, the knee cops and the belt buckle.

Purple stays as his secondary signature accent: a purple tabard over the plate, the purple shield face and the purple stripes on the lance. I chose black plate with white trim, rather than alternating black and white pieces, because the white edges outline each plate on a dark background while the purple keeps him distinct in the lineup.

**Head.** No helmet. Short, uncovered **blond** hair with a light fringe.

**Weapon.** A tall kite-shaped tower shield with a white rim and a purple face with a white-and-black diamond boss, held in the front arm and covering him from shoulder to shin.

The **jousting lance** is a long cone that tapers from a wide base to a sharp steel point, painted in white and purple spiral stripes so it reads as a cone at 1x. A round white **vamplate** (hand guard) caps the base, his black gauntlet grips just below it, and a short dark grip ends in a white butt cap.

Idle: held upright in the back hand like a sentry. Field: same, at small scale.

**Hair, face and expression.** Short blond hair, warm skin, young face with the shared eye style (see the shared style rules) and straight blond brows. Calm and watchful.

**Palette (14 colors).** `#160C1E` outline, `#6B3B98` purple, `#442361` purple shade, `#9C6CCB` purple highlight, `#3C3C4C` black plate, `#25252F` plate shade and grip, `#F0F1F5` white trim, rim and lance stripes, `#A6AABB` white shade, `#E8B890` skin, `#B77C58` skin shade, `#ECC85E` blond hair, `#AE8630` hair shade and brows, `#D4D8E0` lance point steel, `#858D9E` steel shade.

**Personality.** Earnest and protective, and a little shy outside a fight. Steps in front of everyone without being asked.

**Battle pose idea.** Shield planted forward, body crouched behind it, the lance lowered to rest on the top of the shield with the cone pointing at the enemy.

**Attack pose idea.** A short charge with the shield leading, then the lance couched under the arm for a straight, heavy thrust, with a long speed line along the cone. Block pose: shield raised high, with a white spark on contact.

---

## 4. Cook

![Cook](../../art/drafts/cook_battle_4x.png)

**Silhouette and proportions.** Round and soft: the widest body in the party, a round face, short legs and a full apron. A tall puffy chef's toque gives her a distinctive rounded-top silhouette. Nothing in her outline is sharp.

**Outfit and materials (chef uniform).**
- A white **double-breasted chef jacket** with two rows of dark-orange buttons.
- A tall white **toque** with soft pleats.
- An orange **neckerchief** knotted at the throat.
- A big orange **apron** from waist to knee, with a dark-orange waistband and pocket.
- Dark brown **checked chef pants** and orange clogs.

The white reads against dark backgrounds thanks to the dark umber outline and a cool grey-beige shade. Her orange identity comes from the neckerchief, apron, buttons, clogs and the copper pan. Her ingredient bag is now a brown leather satchel on the back hip, with a green leek poking out.

**Weapon.** A copper frying pan with a tinned interior and a wooden handle, with a fried egg in it, held out in front of her like she is serving the party. The egg makes the pan read as cooking gear at 1x. Field: pan in hand, bag on the hip.

**Hair, face and expression.** Auburn hair under the toque, showing at the sides and back. Round face with the shared eye style, softened for warmth: her brows use the lighter hair color instead of the dark shade, and she has rosy cheeks under the eyes and a small open smile.

**Palette (13 colors).** `#3D1F0E` outline, eyes and pant checks, `#E8892A` orange, `#A9561A` orange shade, buttons and clogs, `#FFC35E` orange highlight and pan rim, `#FBF8F0` chef white, `#CBBFAE` white shade, `#F3C39A` skin, `#CF8E66` skin shade, `#EA7A6C` blush, `#8C3D22` hair, brows and bag, `#58230F` hair shade, handle and checks, `#C9CFD6` pan interior, `#7FB446` leek.

**Personality.** The party's big-sister type and morale officer. Feeds everyone first, then herself. Will absolutely hit a monster with the pan.

**Battle pose idea.** Pan held up and ready like a shield, the other hand dipping into the ingredient bag, toque bobbing.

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

**Silhouette and proportions.** Slim and angular, with a deliberately **reckless stance**: legs wide apart below the skirt, front boot thrust forward, hip cocked, the back hand on her hip with the elbow out, and the front hand holding up two cards. A die hangs in the air beside her, mid-toss. The A-line skirt flares wider toward the hem, so her lower half reads as a bold red triangle.

**Outfit and materials (fully covered, dealer fashion).**
- White long-sleeved shirt with puffed shoulders and a **crimson corset vest** with a highlight seam.
- A dark belt with gold studs separating the vest from the skirt.
- A knee-length **red tartan skirt**: a crimson base with dark-crimson lines every 4 pixels both ways, lighter crimson lines every 8, deep-shade squares where the dark lines cross and small gold thread points where the light lines cross.
- Dark tights showing between the hem and the tall crimson boots, and black gloves.

The playing-card motif comes from the cards themselves (crimson patterned card backs) and the dice. Nothing about the outfit is revealing. Her allure comes from confidence and color, not skin.

**Weapon.** Cards and dice. Idle: two cards fanned between gloved fingers at chest height, facing the enemy, and a white die floating beside her hip as if she just flicked it up. Field: a card held out in front.

**Hair, face and expression.** Long near-black hair with violet sheen, worn loose down her back. Very pale skin. Crimson eyes in the shared eye style, with dark brows. Her personality comes through in a lopsided grin and a small **adhesive bandage on her jaw**. That bandage and the grin carry the "enjoys the risk, maybe a bit too much" side, which belongs in **expression and animation** (grinning when hit), not in the costume.

**Palette (12 colors).** `#2E0A15` outline, `#C3203C` crimson and tartan base, `#7C1026` crimson shade, tartan dark lines and eyes, `#F05A6C` crimson highlight and tartan light lines, `#FCEFE8` pale skin, `#DCBFBA` skin shade, `#382C42` hair, brows, gloves, belt and tights, `#6F5C80` sheen, `#211A29` deep shade and tartan crossings, `#F4F3F8` shirt, cards and dice, `#B9B6C9` white shade, `#E3B94F` gold studs, earring and tartan thread.

**Personality.** A thrill-seeker who bets big because losing feels almost as alive as winning. Her teammates worry. She grins.

**Battle pose idea.** Shuffling cards from hand to hand in an arc, the die bouncing on the back of her glove, the skirt swinging as she shifts her weight, her smile widening when she is low on HP.

**Attack pose idea.** Roll the Dice: tosses two dice high, and they land on the enemy as glowing faces showing the multiplier. Card Draw: flicks a single card that spins toward the target and flips to reveal the effect. Backfire: the card flips the wrong way, she staggers, and her hurt frame shows a grin instead of a wince.

---

## Open questions for the creator

1. **Musician's trumpet pose.** Idle is drawn with the trumpet at his lips. Do you prefer that, or a calmer idle with it at his side (and raised only for songs)? The at-the-lips version reads more clearly at 1x.
2. **Cook's weapon.** A frying pan with an egg in it reads clearly. Do you also want a ladle as a second weapon or an upgrade?
3. **Gunblade details.** Is the hip-held "rifle" carry right for her, or would you prefer the blade resting on her shoulder? Should the chamber glow change color per ammo type?
4. **Exact ages.** Everyone is drawn as 18 to 25. Do you want specific ages per character (for example, who is the youngest)?
5. **Animation scope.** These are single idle frames. Before production we need frame counts. Suggested starting point: battle idle 4, attack 6 to 8, hurt 2 (the Gambler's hurt frame grins), KO 3; field walk 4 to 6 per direction.
