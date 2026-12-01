# Anime Poster Prompts (image generators)

Ready-to-paste prompts for one **anime-style character poster** per party member. These are full illustrations in a bold 2000s shonen TV-anime look, **not** pixel art. They are for tools such as ChatGPT image generation, Google Gemini, Midjourney or a local Stable Diffusion anime model.

The source of truth for every design is `docs/story/character_designs.md` and the approved sprites in `art/drafts/`. If a design changes there, update the matching prompt here.

## How to use

1. **Paste one prompt per image.** Never put two characters' prompts in the same request.
2. **Use a 2:3 portrait ratio.**
   - ChatGPT and Gemini: add "portrait, 2:3" to your request, or pick a portrait size if the tool offers one.
   - Midjourney: add `--ar 2:3` to the end of the prompt.
   - Stable Diffusion (SDXL-class models): a size such as 832x1216.
3. **Generate 3 to 4 variations** and pick the best one.
4. **Negative prompt:** if the tool has a negative-prompt field (Stable Diffusion, some web tools), paste the provided negative line there. In Midjourney you can append it as `--no ...`. If the tool has no such field (ChatGPT, Gemini), skip it; the main prompt already says "a single character, solo" and "no text, no title, no logo".
5. **Re-roll if a key trait is wrong.** Check the result against the "Must have" list under each prompt. If any item is wrong, generate again; do not keep fixing it with edits.

**Why these prompts look the way they do.** An earlier test produced three people, the wrong hair, and an invented title with Japanese text. Every prompt therefore:
- says "a single character, solo, one person only";
- spells out hair, eyes, outfit, weapon and signature color exactly;
- ends with "No text, no title, no logo, no letters, no watermark";
- names no real anime, manga, studio or artist. Many generators refuse those, and we must not imitate a specific work.

**Thai translations** are included under each prompt for the creator's reference. Most generators follow English prompts more reliably, so paste the English version.

Each English prompt is under 900 characters, so it fits every tool listed above.

## Shared style block

Every prompt starts with this block. Only the two parts in braces change per character.

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric {signature color} background, {full body | three-quarter body}.
```

Shared negative prompt (each character adds a few extra terms to it):

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render
```

## 1. Swordsman

English prompt (890 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric deep blue background, full body. A single character, solo, one person only: an adult young man about 20 years old, clearly male, calm and stern sharp face, narrow dark blue eyes, long loose brown hair past his shoulders, not tied. Modern open blue long jacket with a raised collar, dark fitted shirt and pants, brown leather belt and boots, steel chains across his chest and hanging from the belt, no armor. One sleek straight sword held in a low guard pointing forward, jacket and hair swept by wind. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, short hair, ponytail, tied hair, armor, pauldron, cape, two swords, female, beard
```

**Must have (re-roll if missing):** one man; long LOOSE brown hair (no ponytail); open blue long jacket with a raised collar; chains on the chest and belt; one straight sword; no armor; no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีน้ำเงินเข้ม เต็มตัว ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: ชายหนุ่มวัยผู้ใหญ่อายุประมาณ 20 ปี ดูเป็นผู้ชายชัดเจน ใบหน้าคมนิ่งและเคร่งขรึม ดวงตาเรียวสีน้ำเงินเข้ม ผมสีน้ำตาลยาวปล่อยสยายเลยไหล่ ไม่มัด สวมแจ็กเก็ตยาวสีน้ำเงินแบบเปิดหน้าสไตล์โมเดิร์น คอปกตั้ง เสื้อและกางเกงเข้ารูปสีเข้ม เข็มขัดหนังและรองเท้าบูตสีน้ำตาล มีโซ่เหล็กพาดหน้าอกและห้อยจากเข็มขัด ไม่สวมเกราะ ถือดาบตรงเรียวเล่มเดียวในท่าตั้งการ์ดต่ำชี้ไปข้างหน้า เสื้อและผมปลิวตามลม ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## 2. Gunblade

English prompt (889 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric cyan and steel background, full body. A single character, solo, one person only: an adult young woman about 20 years old, cool composed expression, teal eyes, white chin-length bob haircut. High-collared fitted cyan long coat flaring at the knees, dark grey bodysuit, gunmetal knee boots. She aims a heavy original gunblade at hip level: a broad single-edged steel blade with a gun barrel along its spine, a boxy dark receiver with a glowing orange chamber light, a pistol grip, no revolver cylinder. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, revolver cylinder, long hair, dark hair, twin weapons, plain sword, rifle without blade, male
```

**Must have (re-roll if missing):** one woman; WHITE chin-length bob; high-collared cyan coat; blade with a gun barrel on its spine, an orange chamber light and a pistol grip; NO revolver cylinder; no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีฟ้าเขียว (ไซแอน) และสีเหล็ก เต็มตัว ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: หญิงสาววัยผู้ใหญ่อายุประมาณ 20 ปี สีหน้าเยือกเย็นสงบนิ่ง ดวงตาสีฟ้าอมเขียว ผมสีขาวทรงบ็อบยาวระดับคาง สวมโค้ตยาวสีไซแอนเข้ารูปคอตั้งสูง ชายบานที่ระดับเข่า ชุดบอดี้สูทสีเทาเข้ม รองเท้าบูตยาวถึงเข่าสีเหล็กรมดำ เล็งกันเบลดหนักดีไซน์ออริจินัลไว้ที่ระดับสะโพก: ใบดาบเหล็กคมด้านเดียวกว้าง มีลำกล้องปืนวิ่งตามสันดาบ ตัวรับกระสุนทรงกล่องสีเข้มพร้อมไฟห้องกระสุนสีส้มเรืองแสง และด้ามจับแบบปืนพก ไม่มีลูกโม่ ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## 3. Shield and Lance

English prompt (868 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric purple background, full body. A single character, solo, one person only: an adult young man about 20 years old, short blond hair, no helmet, calm determined face, dark eyes, broad heavy sturdy build. Black plate armor with white trim over a purple tabard. A tall purple kite shield with a white rim and a white diamond emblem in one arm, and a long cone-shaped jousting lance with white and purple spiral stripes and a round white hand guard in the other. Braced, shield forward. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, helmet, dark hair, bronze armor, gold armor, spear with blade head, sword, old man, beard, thin build
```

**Must have (re-roll if missing):** one young man; short BLOND hair, NO helmet; black armor with white trim; purple tabard; purple kite shield with a white rim; CONE-shaped striped lance with a round hand guard; no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีม่วง เต็มตัว ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: ชายหนุ่มวัยผู้ใหญ่อายุประมาณ 20 ปี ผมสั้นสีบลอนด์ ไม่สวมหมวกเกราะ ใบหน้าสงบและมุ่งมั่น ดวงตาสีเข้ม รูปร่างกำยำหนักแน่น สวมเกราะเพลตสีดำขลิบขาวทับเสื้อคลุมทาบาร์ดสีม่วง แขนหนึ่งถือโล่ทรงว่าวสูงสีม่วงขอบขาวมีตราเพชรสีขาว อีกมือถือหอกประลองทรงกรวยยาวลายเกลียวขาวสลับม่วง มีที่กันมือทรงกลมสีขาว ตั้งท่ามั่นคง ยื่นโล่ไปข้างหน้า ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## 4. Cook

English prompt (888 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric warm orange background, full body. A single character, solo, one person only: an adult young woman about 22 years old, chubby and charming, round friendly face, warm brown eyes, rosy cheeks, big smile, auburn hair under a tall white chef's hat. White double-breasted chef jacket with two rows of buttons, orange neckerchief, orange apron, checked chef pants, orange clogs, a brown satchel with a leek poking out. She swings a copper frying pan with a fried egg flipping out, warm steam and sparkles. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, thin, skinny, kerchief, headscarf, sexualized, knife, sword, frown, child
```

**Must have (re-roll if missing):** one chubby, smiling woman; tall white chef's hat; white double-breasted jacket; orange neckerchief and apron; checked pants; copper frying pan; satchel; no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีส้มอบอุ่น เต็มตัว ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: หญิงสาววัยผู้ใหญ่อายุประมาณ 22 ปี ท้วมและมีเสน่ห์ ใบหน้ากลมเป็นมิตร ดวงตาสีน้ำตาลอบอุ่น แก้มแดงระเรื่อ ยิ้มกว้าง ผมสีน้ำตาลแดงอยู่ใต้หมวกเชฟทรงสูงสีขาว สวมเสื้อเชฟสีขาวแบบกระดุมสองแถว ผ้าพันคอสีส้ม ผ้ากันเปื้อนสีส้ม กางเกงเชฟลายตาราง รองเท้าคล็อกสีส้ม สะพายกระเป๋าหนังสีน้ำตาลที่มีต้นหอมโผล่ออกมา เหวี่ยงกระทะทองแดงที่มีไข่ดาวลอยพลิกออกมา มีไอร้อนและประกายแสงอบอุ่น ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## 5. Musician

English prompt (866 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric green background, full body. A single character, solo, one person only: an adult young man about 20 years old, cheerful confident showman grin, dark green eyes, messy black hair under a green peaked bandsman cap with a brass badge. Green bandsman jacket with cream braid across the chest and brass buttons, short dark green cape, plum-grey trousers, black boots. He blasts a shining brass trumpet with the bell pointed forward, glowing music notes and sound rings bursting out. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, lute, guitar, violin, saxophone, feathered hat, wide-brimmed hat, elf ears, armor, female
```

**Must have (re-roll if missing):** one young man; green peaked cap; green bandsman jacket with cream braid and brass buttons; brass TRUMPET (not a lute or guitar); no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีเขียว เต็มตัว ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: ชายหนุ่มวัยผู้ใหญ่อายุประมาณ 20 ปี ยิ้มกว้างอย่างมั่นใจแบบนักแสดง ดวงตาสีเขียวเข้ม ผมดำยุ่งใต้หมวกแก๊ปวงดุริยางค์สีเขียวติดตราทองเหลือง สวมแจ็กเก็ตวงดุริยางค์สีเขียวมีแถบถักสีครีมพาดหน้าอกและกระดุมทองเหลือง ผ้าคลุมไหล่สั้นสีเขียวเข้ม กางเกงสีเทาอมม่วง รองเท้าบูตสีดำ กำลังเป่าทรัมเป็ตทองเหลืองเงาวับ ปากลำโพงชี้ไปข้างหน้า มีโน้ตดนตรีเรืองแสงและวงคลื่นเสียงพุ่งออกมา ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## 6. Gambler

English prompt (889 characters):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime face with expressive narrow eyes, dramatic dynamic pose, strong silhouette, high-contrast lighting with rim light, speed lines and energy streaks, simple atmospheric crimson background, three-quarter body. A single character, solo, one person only: an adult young woman about 22 years old, very pale skin, crimson eyes, long loose near-black hair, confident reckless grin, small bandage on her jaw. Fully clothed: white long-sleeved shirt, crimson corset vest over the shirt, black gloves, knee-length red tartan skirt, dark tights, tall crimson boots. She fans playing cards in one hand and flicks dice into the air with the other, leaning forward boldly. Tasteful. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
multiple people, two people, three people, group, crowd, duplicate character, extra person, text, title, logo, letters, Japanese text, kanji, katakana, caption, speech bubble, watermark, signature, child, chibi, extra limbs, extra fingers, deformed hands, blurry, photorealistic, 3D render, revealing clothing, cleavage, lingerie, bare legs, short skirt, suggestive pose, sexualized framing, trousers, blonde hair, blue eyes, cigarette, blood
```

**Must have (re-roll if missing):** one woman, fully clothed; long near-black hair; very pale skin; CRIMSON eyes; jaw bandage; crimson corset vest over a white shirt; red TARTAN knee-length skirt; tall crimson boots; cards and dice; grin; no text.

Thai translation (for reference; the English version usually gives better results):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีแบบเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิกเร้าใจ ซิลูเอตชัดเจน แสงคอนทราสต์สูงพร้อมแสงขอบ (ริมไลต์) เส้นความเร็วและริ้วพลังงาน ฉากหลังเรียบมีบรรยากาศโทนสีแดงเข้ม (คริมสัน) ครึ่งตัวค่อนลงมาถึงเข่า (สามในสี่) ตัวละครเดียว เดี่ยว มีเพียงคนเดียว: หญิงสาววัยผู้ใหญ่อายุประมาณ 22 ปี ผิวขาวซีดมาก ดวงตาสีแดงเข้ม ผมยาวสีเกือบดำปล่อยสยาย ยิ้มกริ่มอย่างมั่นใจและบ้าบิ่น มีพลาสเตอร์แผ่นเล็กที่กราม แต่งกายมิดชิด: เสื้อเชิ้ตแขนยาวสีขาว สวมเสื้อกั๊กคอร์เซ็ตสีแดงเข้มทับเสื้อเชิ้ต ถุงมือสีดำ กระโปรงลายสก็อตสีแดงยาวระดับเข่า ถุงน่องสีเข้ม รองเท้าบูตสูงสีแดงเข้ม มือหนึ่งถือไพ่กางเป็นรูปพัด อีกมือดีดลูกเต๋าขึ้นกลางอากาศ โน้มตัวไปข้างหน้าอย่างกล้าหาญ ดูมีรสนิยม ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```

## Optional: group key visual (all six, for later)

Use this only after the solo posters look right. Six characters in one image is hard for every generator: expect swapped outfits, merged people or a wrong head count, and plan on many re-rolls. Use a **wide** ratio (16:9, or `--ar 16:9` in Midjourney). A more reliable route is to generate the six solo posters and have an artist compose them into one key visual.

English prompt (1189 characters; longer than the solo prompts, so trim the style part if a tool rejects it):

```text
2000s shonen TV-anime key visual poster, bold clean ink line art with varied line weight, flat cel shading with 2 to 3 tones and hard-edged shadows, sharp angular anime faces with expressive narrow eyes, dynamic poses, high-contrast rim lighting, speed lines, simple misty background, wide landscape composition. Exactly six adult characters aged 18 to 25, each appearing once, standing side by side in a heroic lineup: 1) young man, long loose brown hair, open blue long jacket, chains, one straight sword; 2) young woman, white chin-length bob, high-collared cyan coat, heavy blade with a gun barrel on its spine and an orange light; 3) broad young man, short blond hair, no helmet, black armor with white trim, purple tabard, purple kite shield, cone-shaped striped jousting lance; 4) chubby smiling young woman, tall white chef's hat, white chef jacket, orange apron, copper frying pan; 5) young man, green peaked cap, green bandsman jacket with cream braid, brass trumpet; 6) young woman, long near-black hair, pale skin, crimson eyes, crimson corset vest, white shirt, red tartan knee-length skirt, cards and dice, fully clothed. No text, no title, no logo, no letters, no watermark.
```

Negative prompt:

```text
text, title, logo, letters, Japanese text, kanji, watermark, signature, more than six people, fewer than six people, duplicate character, merged characters, extra limbs, extra fingers, deformed hands, child, chibi, revealing clothing, suggestive pose, blurry, photorealistic
```

Thai translation (for reference):

```text
โปสเตอร์คีย์วิชวลสไตล์อนิเมะทีวีแนวโชเน็นยุค 2000 ลายเส้นหมึกคมชัดหนาบางหลากหลาย ลงสีเซลเชดดิ้งแบน 2 ถึง 3 โทนพร้อมเงาขอบคม ใบหน้าอนิเมะเหลี่ยมคม ดวงตาเรียวแสดงอารมณ์ ท่าทางไดนามิก แสงขอบคอนทราสต์สูง เส้นความเร็ว ฉากหลังเรียบมีหมอก องค์ประกอบแนวนอนกว้าง ตัวละครวัยผู้ใหญ่อายุ 18 ถึง 25 ปี จำนวนหกคนพอดี แต่ละคนปรากฏเพียงครั้งเดียว ยืนเรียงกันอย่างองอาจ: 1) ชายหนุ่ม ผมสีน้ำตาลยาวปล่อยสยาย แจ็กเก็ตยาวสีน้ำเงินเปิดหน้า มีโซ่ ถือดาบตรงหนึ่งเล่ม 2) หญิงสาว ผมขาวทรงบ็อบยาวระดับคาง โค้ตสีไซแอนคอตั้ง ถือดาบหนักที่มีลำกล้องปืนตามสันและไฟสีส้ม 3) ชายหนุ่มร่างกำยำ ผมสั้นสีบลอนด์ ไม่สวมหมวกเกราะ เกราะสีดำขลิบขาว ทาบาร์ดสีม่วง โล่ทรงว่าวสีม่วง หอกประลองทรงกรวยลายเกลียว 4) หญิงสาวท้วมยิ้มแย้ม หมวกเชฟทรงสูงสีขาว เสื้อเชฟสีขาว ผ้ากันเปื้อนสีส้ม ถือกระทะทองแดง 5) ชายหนุ่ม หมวกแก๊ปสีเขียว แจ็กเก็ตวงดุริยางค์สีเขียวมีแถบถักสีครีม ถือทรัมเป็ตทองเหลือง 6) หญิงสาว ผมยาวสีเกือบดำ ผิวขาวซีด ดวงตาสีแดงเข้ม เสื้อกั๊กคอร์เซ็ตสีแดงเข้ม เสื้อเชิ้ตสีขาว กระโปรงลายสก็อตสีแดงยาวระดับเข่า ถือไพ่และลูกเต๋า แต่งกายมิดชิด ไม่มีตัวหนังสือ ไม่มีชื่อเรื่อง ไม่มีโลโก้ ไม่มีตัวอักษร ไม่มีลายน้ำ
```
