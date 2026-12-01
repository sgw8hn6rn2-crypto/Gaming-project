"""Swordsman v2: big anime battle sprite, crisp dark outlines, dynamic stance.

Build: python3 art/drafts/tools/c_swordsman_v2.py   -> art/drafts/style_test_v2/
Does not touch the approved sprites or style_test/.
Maps are drawn FACING LEFT; the field sprite is mirrored to face right.
Light: upper front (upper-left in the maps). Outline: solid, darkest step of the
touching material.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import style_lib as S  # noqa: E402
from PIL import Image, ImageDraw, ImageFilter, ImageFont  # noqa: E402

# Ramps: index 0 = outline dark, then shade / base / light (/ specular).
RAMPS = {
    'hair':  ['#22100c', '#5c2c1a', '#8e4e2a', '#c98544', '#ffd08a'],
    'skin':  ['#4a1c1c', '#c46e55', '#f0ad85', '#ffdab5'],
    'blue':  ['#0b1240', '#1d36a0', '#2c62e0', '#5aa2ff', '#c4ecff'],
    'dark':  ['#0a0a16', '#262a44', '#3b4166', '#5e6898'],
    'lthr':  ['#1c0e0a', '#4a2a1a', '#74462a', '#a8703e'],
    'steel': ['#121628', '#5e6a88', '#aab8d0', '#e4eeff', '#ffffff'],
}

PARTS = {
    'H': {'ramp': 'hair', 'shadow': 0.3},
    'F': {'ramp': 'skin', 'off': 1, 'shadow': 0.2},
    'N': {'ramp': 'skin', 'off': -1},
    'Y': {'ramp': 'skin'},
    'J': {'ramp': 'blue'},
    'A': {'ramp': 'blue'},
    'T': {'ramp': 'blue', 'shadow': 0.4},
    'K': {'ramp': 'blue', 'off': 1, 'no_cast': True},   # popped collar / lapel edge
    'U': {'ramp': 'dark'},
    'P': {'ramp': 'dark'},
    'Q': {'ramp': 'dark', 'off': -1},
    'G': {'ramp': 'lthr'},
    'C': {'ramp': 'lthr', 'off': -1},
    'O': {'ramp': 'lthr'},
    'R': {'ramp': 'lthr', 'off': -1},
    'X': {'ramp': 'steel'},
    'B': {'ramp': 'steel', 'shadow': 0.3},
    # fixed accents
    'e': {'fixed': ('blue', 0)},    # lash / pupil
    'i': {'fixed': ('blue', 2)},    # iris
    'w': {'fixed': ('steel', 4)},   # eye glint
    'm': {'fixed': ('skin', 1)},    # mouth
    'b': {'fixed': ('hair', 0)},    # brows
    '%': {'fixed': ('hair', 1)},    # hair clump seam
    '=': {'fixed': ('hair', 3)},    # hair light
    '^': {'fixed': ('hair', 4)},    # hair specular
    '+': {'fixed': ('blue', 4)},    # jacket specular
    '*': {'fixed': ('steel', 4)},   # metal specular
    'c': {'fixed': ('steel', 3)},   # chain link, light
    'z': {'fixed': ('steel', 1)},   # chain link, dark
    'g': {'fixed': ('lthr', 1)},    # soles
    'k': {'fixed': ('steel', 3)},   # buckle
    'l': {'fixed': ('blue', 0)},    # interior line on cloth
    'q': {'fixed': ('dark', 0)},    # interior line on trousers
}


def blade(x_hilt, y_hilt, x_tip, y_tip, width):
    """Tokens for a straight blade from the guard up to the tip (2 px taper)."""
    lines = []
    for y in range(y_tip, y_hilt + 1):
        t = (y_hilt - y) / (y_hilt - y_tip)
        xc = round(x_hilt + (x_tip - x_hilt) * t)
        wdt = width if y > y_tip + 3 else max(1, width - (y_tip + 4 - y))
        lines.append(f'{y}| {xc - wdt // 2}:' + 'B' * wdt)
    return '\n'.join(lines)


def spans(rows, ch):
    """{y: [(x0, x1), ...]} -> token lines painting ch over those spans."""
    out = []
    for y, segs in rows.items():
        out.append(f'{y}| ' + ' '.join(f'{x0}:' + ch * (x1 - x0 + 1) for x0, x1 in segs))
    return '\n'.join(out)


def pline(pts, ch):
    """Token lines for a 1 px polyline."""
    out = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n + 1):
            out.append(f'{round(y0 + (y1 - y0) * i / n)}| {round(x0 + (x1 - x0) * i / n)}:{ch}')
    return '\n'.join(out)


HAIR_B = spans({
    1: [(30, 31)],
    2: [(29, 32), (40, 41)],
    3: [(21, 22), (28, 33), (38, 42)],
    4: [(19, 24), (27, 34), (37, 43), (49, 50)],
    5: [(17, 49)],
    6: [(15, 50)],
    7: [(13, 48)],
    8: [(12, 46)],
    9: [(11, 47)],
    10: [(11, 50)],
    11: [(11, 52)],
    12: [(11, 53)],
    13: [(27, 50)],
    14: [(27, 47)],
    15: [(27, 45)],
    16: [(27, 49)],
    17: [(27, 51)],
    18: [(26, 52)],
    19: [(25, 49)],
    20: [(24, 46)],
    21: [(26, 45)],
    22: [(28, 46)],
    23: [(33, 47)],
    24: [(36, 48)],
    25: [(37, 49)],
    26: [(38, 49)],
    27: [(39, 50)],
    28: [(40, 49)],
    29: [(41, 48)],
    30: [(42, 48)],
    31: [(43, 47)],
    32: [(44, 47)],
    33: [(45, 46)],
}, 'H')

FACE_B = """
10| 15:FF 19:FFFF 25:FF
11| 14:FFFF 18:FFFFFF 26:F
12| 13:FFFFFFFFFFFFFF
13| 14:FFFFFFFFFFFFF
14| 14:FFFFFFFFFFFFF
15| 13:FFFFFFFFFFFFFF
16| 12:FFFFFFFFFFFFFFF
17| 14:FFFFFFFFFFFFF
18| 14:FFFFFFFFFFFF
19| 15:FFFFFFFFFF
20| 16:FFFFFFFF
21| 17:FFFFF 22:NNNN
12| 14:bbb 20:bbb
11| 23:bbb
13| 15:ee 20:eeeee
14| 16:e 20:wie
18| 17:mm
"""

def chain(pts):
    """Alternating light/dark links along a polyline (reads as a chain)."""
    out, k = [], 0
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n + (1 if (x1, y1) == pts[-1] else 0)):
            out.append(f'{round(y0 + (y1 - y0) * i / n)}| {round(x0 + (x1 - x0) * i / n)}:' + 'cz'[k % 2])
            k += 1
    return '\n'.join(out)


HAIR_LINES_B = '\n'.join([
    pline([(30, 5), (37, 7), (44, 10), (49, 11)], '%'),
    pline([(30, 9), (37, 13), (43, 17), (48, 18)], '%'),
    pline([(29, 14), (35, 19), (40, 23), (44, 28)], '%'),
    pline([(33, 4), (40, 6), (46, 6)], '%'),
    pline([(31, 6), (38, 8), (44, 11)], '='),
    pline([(31, 10), (37, 14), (43, 18)], '='),
    pline([(30, 15), (35, 20), (39, 24)], '='),
    pline([(17, 7), (15, 10)], '%'),
    pline([(23, 7), (22, 10)], '%'),
    spans({4: [(20, 23)], 5: [(18, 21), (28, 31)], 6: [(25, 27)]}, '^'),
    spans({6: [(16, 18)], 7: [(19, 21)], 8: [(14, 15)]}, '='),
])

BODY_B = HAIR_B + "\n" + FACE_B + """
22| 23:NNNN 28:HHHHHHHHHHHHHHHHHHH
23| 23:K 24:NNNN 28:KKKKK 33:HHHHHHHHHHHHHH
24| 21:JJJ 24:UUU 27:KJJJJJJJJ 36:HHHHHHHHHHHH
25| 20:JJJJ 24:UU 26:KJJJJJJJJJJ 37:HHHHHHHHHHH
26| 19:AAAAA 24:UU 26:JJJJJJJJJJJJ 38:HHHHHHHHH 48:HH
27| 19:AAAAA 24:U 25:JJJJJJJJJJJJJ 38:HHHHHHHHHHH
28| 18:AAAAA 23:UU 25:JJJJJJJJJJJJJ 38:HHHHHHHHH
29| 18:AAAAA 23:UU 25:JJJJJJJJJJJJJ 38:HHHHHHHHHH
30| 18:AAAAA 23:UUU 26:JJJJJJJJJJJJ 38:HHHHHHH 46:HH
31| 18:AAAA 22:UUUU 26:JJJJJJJJJJJJ 38:HHHHHHH
32| 18:AAAA 22:UUUUU 27:JJJJJJJJJJJ 38:HHHH 43:HH
33| 18:AAAA 22:UUUUU 27:JJJJJJJJJJJ 38:HH 41:H
34| 18:AAAA 22:UUUUUU 28:JJJJJJJJJJ 38:H
35| 22:UUUUUU 28:JJJJJJJJJJ
36| 23:UUUUU 28:JJJJJJJJJJ
37| 24:UUUU 28:JJJJJJJJJJ
38| 24:GGGGGGGGGGGGGG
39| 24:GGGGGGGGGGGGGG
40| 26:TTTTTTTTTTTTTT
41| 30:TTTTTTTTTTT
42| 31:TTTTTTTTTTT
43| 32:TTTTTTTTTTTT
44| 33:TTTTTTTTTTTTT
45| 34:TTTTTTTTTTTTTT
46| 35:TTTTTTTTTTTTTTT
47| 36:TTTTTTTTTTTTTTTT
48| 38:TTTTTTTTTTTTTTT
49| 40:TTTTTTTTTTTTTT
50| 42:TTTTTTTTTTTT
51| 44:TTTTTTTTTT
52| 46:TTTTTTTT
53| 47:TTT 51:TTTT
54| 48:TT 52:TTT
55| 53:TT
56| 54:T
41| 24:PPPPPPP 31:QQQQQQQ
42| 23:PPPPPPP 31:QQQQQQQQ
43| 22:PPPPPPP 32:QQQQQQQ
44| 21:PPPPPPP 33:QQQQQQQ
45| 20:PPPPPPP 34:QQQQQQQ
46| 19:PPPPPPP 35:QQQQQQQ
47| 18:PPPPPPP 36:QQQQQQQ
48| 17:PPPPPPP 37:QQQQQQQ
49| 16:PPPPPP 38:QQQQQQ
50| 16:PPPPPP 39:QQQQQQ
51| 16:PPPPP 40:QQQQQ
52| 16:PPPPP 41:QQQQQ
53| 16:PPPPP 42:QQQQQ
54| 15:PPPPP 43:QQQQQ
55| 14:OOOOOO 44:QQQQ
56| 14:OOOOOO 44:RRRRR
57| 13:OOOOOOO 44:RRRRRR
58| 12:OOOOOOOO 44:RRRRRR
59| 11:OOOOOOOOO 43:RRRRRRR
60| 10:OOOOOOOOOO 42:RRRRRRRR
61| 10:OOOOOOOOOOO 41:RRRRRRRRR
62| 10:ggggggggggg 41:ggggggggg
40| 23:TTTT
41| 22:TTTT
42| 22:TTT
43| 21:TT
44| 21:T
38| 27:kk
"""

HILT_B = """
30| 20:XXX
31| 17:XXXX
32| 15:XXXX
33| 13:XXX
32| 18:YYYY
33| 17:YYYYY
34| 17:YYYYY
35| 18:YYYYY
36| 19:YYYYY
37| 20:YYYY
38| 21:CC
39| 22:CC
40| 23:XX
41| 24:XX
"""

ACCENTS_B = HAIR_LINES_B + """
24| 28:++
25| 27:+
26| 20:++
27| 19:+
"""


CHAINS_B = '\n'.join([
    chain([(25, 42), (27, 46), (28, 50), (27, 52)]),          # wrapped on the pommel, dangling
    chain([(26, 40), (29, 44), (33, 46), (37, 44), (40, 40)]),  # belt loop
    chain([(23, 26), (27, 30), (31, 34), (35, 37)]),            # across the chest
])

BLADE_SPEC_B = """
8| 5:*
11| 7:*
12| 7:*
16| 9:*
20| 11:*
21| 11:*
25| 13:*
31| 16:*
"""


def build_battle():
    spec = (BODY_B + '\n' + blade(17, 30, 4, 6, 5) + '\n' + HILT_B + '\n' + ACCENTS_B
            + '\n' + CHAINS_B + '\n' + BLADE_SPEC_B)
    blade_spec = [(13, 12, 4), (11, 16, 4), (9, 20, 4), (7, 13, 4)]
    return S.build(spec, 64, 64, PARTS, RAMPS, overrides=(), dark=True), spec


FIELD_SPEC = spans({
    1: [(10, 11)],
    2: [(9, 12), (15, 16)],
    3: [(7, 18)],
    4: [(6, 20)],
    5: [(5, 21)],
    6: [(5, 19)],
    7: [(12, 19)],
    8: [(12, 21)],
    9: [(12, 19)],
    10: [(11, 18)],
    11: [(11, 17)],
    12: [(14, 17)],
    13: [(15, 17)],
    14: [(15, 17)],
    15: [(15, 18)],
    16: [(16, 18)],
    17: [(16, 17)],
    18: [(17, 17)],
}, 'H') + """
6| 7:FFFF
7| 6:FFFFFF
8| 5:FFFFFFF
9| 6:FFFFFF
10| 7:FFFF
11| 8:NN
6| 7:bb 10:b
7| 7:e 9:eee
8| 9:wi
9| 8:m
19| 9:TTTTTTT
20| 10:TTTTTTT
21| 11:TTTTTTT
22| 12:TTTTTTT
23| 13:TTTTTTT
24| 14:TTTTTT
25| 15:TTTTT
26| 17:TT
27| 18:T
12| 6:KK 8:UU 10:JJJJJ
13| 5:AAA 8:UU 10:JJJJJ
14| 5:AAA 8:UU 10:JJJJJ
15| 5:AAA 8:UU 10:JJJJJ
16| 5:AAA 8:UUU 11:JJJJ
17| 5:AAA 8:UUU 11:JJJJ
18| 5:YYY 8:GGGGGGG
19| 5:YY 8:PPP 12:QQQ
20| 8:PPP 12:QQQ
21| 8:PPP 12:QQQ
22| 8:PPP 12:QQQ
23| 8:PPP 12:QQQ
24| 8:PPP 12:QQQ
25| 8:PPP 12:QQQ
26| 8:OOO 12:RRR
27| 8:OOO 12:RRR
28| 7:OOOO 12:RRR
29| 6:OOOOO 11:RRRR
30| 6:ggggg 11:gggg
19| 7:T
20| 7:T 3:XXXXX
21| 4:BB
22| 4:BB
23| 4:BB
24| 3:BB
25| 3:BB
26| 3:BB
27| 2:BB
28| 2:BB
29| 2:B
22| 3:*
25| 2:*
""" + '\n'.join([
    chain([(8, 13), (10, 15), (13, 17)]),
    chain([(9, 19), (11, 21), (14, 19)]),
    pline([(11, 4), (16, 6), (20, 8)], '%'),
    pline([(12, 2), (15, 3), (19, 4)], '%'),
    pline([(12, 5), (16, 7)], '='),
    spans({3: [(9, 11)], 4: [(8, 9)]}, '^'),
])


def build_all(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    img, _ = build_battle()
    imgs = {'battle': img,
            'field': S.build(FIELD_SPEC, 24, 32, PARTS, RAMPS, dark=True, flip=True)}
    for k, im in imgs.items():
        im.save(os.path.join(out_dir, f'swordsman_{k}.png'))
        im.resize((im.width * 4, im.height * 4), Image.NEAREST).save(os.path.join(out_dir, f'swordsman_{k}_4x.png'))
    scene_mock(img).save(os.path.join(out_dir, 'scene_mock_4x.png'))
    scene_mock(img, party=True).save(os.path.join(out_dir, 'scene_mock_party_4x.png'))
    compare(img, out_dir)
    return imgs


def background():
    """Soft painterly stone courtyard, misty green/grey, 480x270 (background only)."""
    W, H = 480, 270
    bg = Image.new('RGB', (W, H))
    d = ImageDraw.Draw(bg)
    horizon = 118
    top, mid, low = (168, 186, 172), (122, 140, 128), (70, 86, 76)
    for y in range(H):
        if y < horizon:
            t = y / horizon
            c = tuple(round(top[i] + (mid[i] - top[i]) * t) for i in range(3))
        else:
            t = (y - horizon) / (H - horizon)
            c = tuple(round((mid[i] - 22) + (low[i] - (mid[i] - 22)) * t) for i in range(3))
        d.line([(0, y), (W, y)], fill=c)
    # distant foliage
    for x, y, r, c in [(40, 70, 46, (96, 122, 98)), (120, 60, 40, (88, 116, 92)), (380, 58, 52, (92, 120, 96)),
                       (450, 74, 40, (84, 110, 88)), (250, 52, 34, (100, 128, 102))]:
        d.ellipse([x - r, y - r, x + r, y + r], fill=c)
    # back wall with arches and pillars
    d.rectangle([0, 70, W, horizon + 6], fill=(112, 124, 116))
    for ax in range(20, W, 92):
        d.rectangle([ax, 86, ax + 50, horizon + 6], fill=(76, 90, 84))
        d.ellipse([ax, 70, ax + 50, 104], fill=(76, 90, 84))
        d.rectangle([ax + 58, 64, ax + 74, horizon + 6], fill=(132, 144, 134))
        d.rectangle([ax + 55, 60, ax + 77, 68], fill=(140, 152, 142))
    d.rectangle([0, 62, W, 70], fill=(126, 138, 128))
    # flagstones in perspective
    vp = (240, horizon - 40)
    y, step = horizon + 8, 6
    while y < H:
        d.line([(0, y), (W, y)], fill=(84, 98, 88), width=1)
        y += step
        step = round(step * 1.35) + 1
    for x in range(-600, W + 600, 60):
        d.line([vp, (x, H)], fill=(84, 98, 88), width=1)
    # moss patches and a low planter on the left
    for x, y, rx, ry in [(70, 200, 50, 12), (200, 160, 40, 8), (420, 236, 60, 14), (300, 140, 30, 6)]:
        d.ellipse([x - rx, y - ry, x + rx, y + ry], fill=(86, 112, 86))
    d.rectangle([0, 128, 90, 150], fill=(104, 116, 108))
    bg = bg.filter(ImageFilter.GaussianBlur(2.2))
    # mist: lighter toward the horizon
    fog = Image.new('RGB', (W, H), (196, 212, 200))
    mask = Image.new('L', (W, H))
    md = ImageDraw.Draw(mask)
    for y in range(H):
        md.line([(0, y), (W, y)], fill=max(0, round(110 - abs(y - horizon) * 1.1)))
    bg = Image.composite(fog, bg, mask)
    return bg.convert('RGBA')


def place(frame, sprite, feet_x, feet_y):
    """Paste a sprite with its feet centered at (feet_x, feet_y) plus a soft ground shadow."""
    sh = Image.new('RGBA', frame.size, (0, 0, 0, 0))
    ImageDraw.Draw(sh).ellipse([feet_x - 22, feet_y - 4, feet_x + 22, feet_y + 4], fill=(10, 20, 16, 110))
    frame.alpha_composite(sh)
    frame.alpha_composite(sprite, (feet_x - sprite.width // 2, feet_y - 63))


def scene_mock(sprite, party=False):
    frame = background()
    if party:
        ghost = sprite.copy()
        px = ghost.load()
        for y in range(ghost.height):
            for x in range(ghost.width):
                r, g, b, a = px[x, y]
                if a:
                    px[x, y] = (40, 52, 60, 150)
        # 2x2 staggered formation: three dark ghosts mark the other party slots
        for fx, fy in ((300, 176), (400, 176), (340, 236)):
            place(frame, ghost, fx, fy)
        place(frame, sprite, 440, 236)
        # boss footprint placeholder: 128x128 px outline on the left
        d = ImageDraw.Draw(frame)
        d.rectangle([60, 96, 188, 224], outline=(150, 60, 60, 255), width=1)
    else:
        place(frame, sprite, 360, 214)
    return frame.resize((480 * 4, 270 * 4), Image.NEAREST)


def compare(v2, out_dir):
    first = Image.open(os.path.join(HERE, '..', 'swordsman_battle.png')).convert('RGBA')
    items = [('First draft', first), ('v2', v2)]
    k, pad, label_h = 4, 40, 44
    W = sum(i.width * k for _, i in items) + pad * 3
    H = 64 * k + pad * 2 + label_h
    sheet = Image.new('RGBA', (W, H), (0x1b, 0x1b, 0x26, 255))
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf', 16)
    except OSError:
        font = ImageFont.load_default()
    x, base = pad, pad + 64 * k
    for name, img in items:
        big = img.resize((img.width * k, img.height * k), Image.NEAREST)
        sheet.alpha_composite(big, (x, base - big.height))
        tw = d.textlength(name, font=font)
        d.text((x + (big.width - tw) / 2, base + 14), name, fill=(0xe6, 0xe6, 0xee, 255), font=font)
        x += big.width + pad
    sheet.save(os.path.join(out_dir, 'compare_4x.png'))


def stats(img):
    px = list((getattr(img, 'get_flattened_data', None) or img.getdata)())
    assert not any(0 < p[3] < 255 for p in px), 'partial alpha'
    return len({p[:3] for p in px if p[3] == 255})


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.normpath(os.path.join(HERE, '..', 'style_test_v2'))
    for k, img in build_all(out).items():
        print(k, img.size, 'colors', stats(img), 'bbox', img.getbbox())
