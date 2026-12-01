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
| `w` | `#B9C1D4` | hair shade |
| `S` | `#F6D3B8` | skin |
| `s` | `#D29E80` | skin shade / mouth |
| `M` | `#C3CDD8` | blade steel |
| `m` | `#76828F` | blade steel shade, barrel, boot soles |
| `n` | `#3A4352` | gunmetal (receiver, grip, belt, boots) |
| `P` | `#26303C` | bodysuit / leggings |
| `X` | `#FF9440` | firing-chamber glow (accent) |

## Shield and Lance (`shield_lance`)

Signature color: Purple + bronze. Colors used: battle 13, field 12.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#24132F` | outline / eyes (deep plum) |
| `V` | `#6B3B98` | tabard and shield field, main purple |
| `v` | `#442361` | purple shade |
| `U` | `#9C6CCB` | purple highlight |
| `B` | `#BF8A3E` | bronze armor and half-helm |
| `b` | `#7C5424` | bronze shade |
| `Y` | `#EEC67C` | bronze highlight, shield rim, helm brow guard |
| `S` | `#E0AA80` | skin (sun-tanned) |
| `s` | `#AE7450` | skin shade / mouth |
| `H` | `#4A3426` | hair (short, dark brown, under the helm) |
| `h` | `#2C1D15` | hair shade / brows |
| `M` | `#D4D8E0` | lance head steel |
| `m` | `#858D9E` | steel shade |

## Cook (`cook`)

Signature color: Warm orange. Colors used: battle 13, field 12.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#3D1F0E` | outline / eyes / smile (deep burnt umber) |
| `O` | `#E8892A` | blouse, skirt, kerchief, copper pan: main orange |
| `q` | `#A9561A` | orange shade |
| `Q` | `#FFC35E` | orange highlight, pan rim |
| `C` | `#F7ECD3` | apron (cream) |
| `c` | `#CDB48E` | apron shade, burlap bag |
| `S` | `#F3C39A` | skin |
| `s` | `#CF8E66` | skin shade |
| `r` | `#EA7A6C` | cheek blush |
| `H` | `#8C3D22` | hair (auburn) |
| `h` | `#58230F` | hair shade, wooden handle, shoes |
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
| `K` | `#2C2333` | hair (near-black, messy), cap peak, boots |
| `p` | `#4A3D57` | trousers, boot highlight (muted plum-grey) |

## Gambler (`gambler`)

Signature color: Crimson red. Colors used: battle 12, field 12.

| Key | Hex | Used for |
|---|---|---|
| `o` | `#2E0A15` | outline / lashes / card dividers (deep crimson) |
| `R` | `#C3203C` | vest, coat-tails, boots, lips: main crimson |
| `r` | `#7C1026` | crimson shade, eye color |
| `Q` | `#F05A6C` | crimson highlight, vest lacing |
| `S` | `#FCEFE8` | skin (pale) |
| `s` | `#DCBFBA` | skin shade |
| `N` | `#382C42` | hair, gloves, trousers (near-black) |
| `k` | `#6F5C80` | hair sheen, black-cloth highlight |
| `n` | `#211A29` | hair and trouser deep shade (back leg, nape) |
| `W` | `#F4F3F8` | shirt, cards, dice, bandages |
| `w` | `#B9B6C9` | white shade |
| `Y` | `#E3B94F` | gold: belt studs, earring |
