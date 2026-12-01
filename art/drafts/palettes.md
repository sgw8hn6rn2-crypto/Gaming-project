# Party Sprite Palettes (draft)

Hex colors for every draft sprite in `art/drafts/`. Each character uses one palette for both the battle sprite (32x48) and the field sprite (16x24).
The outline color is always a dark tone of that character's signature color, never pure black. All sprites are fully opaque or fully transparent (no partial alpha).

Source of truth: the `PAL` dict in `art/drafts/tools/c_<role>.py`. Rebuild with `python3 art/drafts/tools/make_sprites.py`.

Key = the character used for that color in the ASCII sprite grid.

## Swordsman (`swordsman`)

Signature color: Blue. Colors used: battle 16, field 16. Outfit: open blue jacket, dark fitted shirt and trousers, steel chains (they share the sword's steel ramp).

| Key | Hex | Used for |
|---|---|---|
| `o` | `#141A3A` | outline / eyes (deep navy) |
| `A` | `#2F5FB8` | jacket, main blue |
| `a` | `#1F3C80` | jacket shade |
| `Z` | `#5D92E6` | jacket highlight, collar and lapels |
| `S` | `#F2C9A0` | skin |
| `s` | `#C9926A` | skin shade / mouth |
| `H` | `#7A4A28` | hair |
| `h` | `#4E2C18` | hair shade |
| `I` | `#A8703E` | hair highlight |
| `M` | `#CFD6E2` | steel (blade, chains) |
| `m` | `#7F8A9E` | steel shade (blade, chain links) |
| `W` | `#FFFFFF` | blade glint, buckle |
| `G` | `#6B4528` | leather (belt, boots) |
| `g` | `#3E2616` | leather shade / soles |
| `P` | `#3D4560` | fitted shirt and trousers |
| `p` | `#272C40` | trouser shade (back leg) |

## Gunblade (`gunblade`)

Signature color: Cyan / steel. Colors used: battle 13, field 13.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#0E2B35` | outline / eyes (deep teal) |
| `A` | `#2AA3BF` | coat, main cyan |
| `a` | `#186578` | coat shade |
| `Z` | `#80DCEA` | coat highlight / collar |
| `W` | `#F4F5FA` | hair, blade edge glint |
| `w` | `#B9C1D4` | hair shade, brows |
| `S` | `#F6D3B8` | skin |
| `s` | `#D29E80` | skin shade / mouth |
| `M` | `#C3CDD8` | blade steel |
| `m` | `#76828F` | blade steel shade, barrel, boot soles |
| `n` | `#3A4352` | gunmetal (receiver, grip, belt, boots) |
| `P` | `#26303C` | bodysuit / leggings |
| `X` | `#FF9440` | firing-chamber glow (accent) |

## Shield and Lance (`shield_lance`)

Signature color: Black and white plate with a purple accent (tabard, shield face, lance stripes). Colors used: battle 14, field 13. Blond hair, no helmet. Jousting lance: striped white and purple cone with a steel point.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#160C1E` | outline / eyes (near-black plum) |
| `V` | `#6B3B98` | tabard, shield face, lance stripes: purple accent |
| `v` | `#442361` | purple shade |
| `U` | `#9C6CCB` | purple highlight |
| `K` | `#3C3C4C` | black plate armor |
| `k` | `#25252F` | black plate shade, lance grip |
| `W` | `#F0F1F5` | white trim, shield rim, lance stripes |
| `w` | `#A6AABB` | white trim shade |
| `S` | `#E8B890` | skin |
| `s` | `#B77C58` | skin shade / mouth |
| `H` | `#ECC85E` | hair (short, blond) |
| `h` | `#AE8630` | hair shade / brows |
| `M` | `#D4D8E0` | lance point steel |
| `m` | `#858D9E` | steel shade |

## Cook (`cook`)

Signature color: Warm orange (neckerchief, apron, buttons, clogs, copper pan) on a white chef uniform. Colors used: battle 13, field 12.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#3D1F0E` | outline / eyes / smile / pant checks (deep burnt umber) |
| `O` | `#E8892A` | apron, neckerchief, copper pan: main orange |
| `q` | `#A9561A` | orange shade, jacket buttons, apron band, clogs |
| `Q` | `#FFC35E` | orange highlight, pan rim |
| `C` | `#FBF8F0` | chef jacket and toque (white) |
| `c` | `#CBBFAE` | white shade |
| `S` | `#F3C39A` | skin |
| `s` | `#CF8E66` | skin shade |
| `r` | `#EA7A6C` | cheek blush |
| `H` | `#8C3D22` | hair (auburn), brows, ingredient bag |
| `h` | `#58230F` | hair shade, wooden handle, bag shade, checked pants |
| `M` | `#C9CFD6` | tinned pan interior |
| `L` | `#7FB446` | leek / herb greens in the bag |

## Musician (trumpeter) (`musician`)

Signature color: Green, with a brass ramp for the trumpet. Colors used: battle 13, field 13.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#10301B` | outline / eyes (deep forest green) |
| `G` | `#3C9A4C` | bandsman jacket, cap, tassel: main green |
| `g` | `#22622F` | green shade, short cape |
| `X` | `#88D46C` | green highlight |
| `C` | `#F2E6BC` | cream braid (frogging), collar |
| `c` | `#C8B67E` | braid shade |
| `Y` | `#FBE58E` | brass highlight |
| `B` | `#E0A532` | brass (trumpet, buttons, cap badge, buckle) |
| `b` | `#8F5E18` | brass shade, trumpet bore |
| `S` | `#ECBB93` | skin |
| `s` | `#BB7F5B` | skin shade / mouth |
| `K` | `#2C2333` | hair (near-black, messy), brows, cap peak, boots |
| `p` | `#4A3D57` | trousers, boot highlight (muted plum-grey) |

## Gambler (`gambler`)

Signature color: Crimson red. Colors used: battle 12, field 12. Red tartan skirt: crimson base, dark crimson lines, light crimson lines, deep-shade crossings and a gold thread.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#2E0A15` | outline / lashes / card dividers (deep crimson) |
| `R` | `#C3203C` | vest, tartan skirt base, boots, lips: main crimson |
| `r` | `#7C1026` | crimson shade, tartan dark lines, eyes |
| `Q` | `#F05A6C` | crimson highlight, vest lacing, tartan light lines |
| `S` | `#FCEFE8` | skin (pale) |
| `s` | `#DCBFBA` | skin shade |
| `N` | `#382C42` | hair, brows, gloves, belt, tights (near-black) |
| `k` | `#6F5C80` | hair sheen, black-cloth highlight |
| `n` | `#211A29` | deep shade (hair nape, back leg), tartan crossings |
| `W` | `#F4F3F8` | shirt, cards, dice, bandages |
| `w` | `#B9B6C9` | white shade |
| `Y` | `#E3B94F` | gold: belt studs, earring, tartan thread |
