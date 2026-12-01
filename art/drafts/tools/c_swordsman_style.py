"""Swordsman STYLE TEST (neo-retro). Build: python3 art/drafts/tools/c_swordsman_style.py

Writes to art/drafts/style_test/. Does not touch the approved sprites.
"""
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import style_lib as S  # noqa: E402

# 5-step ramps, 0 = darkest (outline on shadow side) .. 4 = highlight.
# Hue shift: shadows lean blue/purple, highlights lean warm/yellow.
RAMPS = {
    'hair':  ['#2b1530', '#5a2c2e', '#8a4a30', '#b8743c', '#e6ae62'],
    'skin':  ['#6b2f3f', '#b65d55', '#e08f6e', '#f7c294', '#fff0cf'],
    'coat':  ['#1c1c4f', '#263f96', '#3462c8', '#4f93e6', '#92d0f2'],
    'steel': ['#26264d', '#56658f', '#9aa9c6', '#d6e0ec', '#fffbe6'],
    'lthr':  ['#2b1622', '#5c2f27', '#8c5033', '#bb7d47', '#e8b26a'],
    'pants': ['#1b1a35', '#2f3560', '#4a5384', '#6c7aac'],
}

PARTS = {
    'H': {'ramp': 'hair', 'rim': True},
    'F': {'ramp': 'skin', 'off': 1, 'shadow': 0.18},
    'N': {'ramp': 'skin', 'off': -1},
    'C': {'ramp': 'coat', 'rim': True},
    'A': {'ramp': 'coat'},
    'L': {'ramp': 'coat'},
    'T': {'ramp': 'coat', 'off': 1, 'no_cast': True},
    'M': {'ramp': 'steel'},
    'B': {'ramp': 'steel', 'shadow': 0.34},
    'X': {'ramp': 'steel'},
    'G': {'ramp': 'lthr'},
    'W': {'ramp': 'lthr'},
    'O': {'ramp': 'lthr'},
    'R': {'ramp': 'lthr', 'off': -1},
    'Z': {'ramp': 'lthr', 'off': -1, 'min': 0},
    'P': {'ramp': 'pants'},
    'Q': {'ramp': 'pants', 'off': -1},
    # fixed colors (not shaded, not outlined)
    'e': {'fixed': ('coat', 0)},   # lash line / pupil
    'i': {'fixed': ('coat', 3)},   # iris
    'w': {'fixed': ('steel', 4)},  # eye glint
    'm': {'fixed': ('skin', 1)},   # mouth
    'b': {'fixed': ('hair', 1)},   # brows
    'Y': {'fixed': ('lthr', 4)},   # buckle
}

# ---------------------------------------------------------------- B 48x64
MAP_B = """
1| 19:HHHHHHHHH
2| 16:HHHHHHHHHHHHHHH
3| 14:HHHHHHHHHHHHHHHHHHH
4| 13:HHHHHHHHHHHHHHHHHHHHH
5| 12:HHHHHHHHHHHHHHHHHHHHHHH
6| 11:HHHHHHHHHHHHHHHHHHHHHHHH
7| 11:HHHHHHHHHHHHHHHHHHHHHHHH
8| 11:HHHHHHHHHHHHHHHHHHHHHHHH 15:FF 20:FF
9| 11:HHHHHHHHHHHHHHHHHHHHHHHH 13:FFFF 18:FFFFF
10| 11:HH 13:FFFFFFFFFF 23:HHHHHHHHHHHH 13:bbb 19:bbbb
11| 12:FFFFFFFFFFF 23:HHHHHHHHHHHH 13:eee 19:eeee
12| 12:FFFFFFFFFFF 23:HHHHHHHHHHHHH 14:wi 19:wie
13| 12:FFFFFFFFFFF 23:HHHHHHHHHHHHH 14:ii 19:iii
14| 11:FFFFFFFFFFFF 23:HHHHHHHHHHHHHH
15| 12:FFFFFFFFFFF 23:HHHHHHHHHHHHHH
16| 12:FFFFFFFFFFF 23:HHHHHHHHHHHHH
17| 13:FFFFFFFFFF 23:HHHHHHHHHHHHH 15:mm
18| 13:FFFFFFFFF 22:HHHHHHHHHHHHHH
19| 14:FFFFFFF 21:HHHHHHHHHHHHHHH
20| 15:FFFF 19:NN 21:HHHHHHHHHHHHHHH
21| 17:NNNNN 22:HHHHHHHHHHHHH
22| 13:MMMMM 18:TTTTT 23:CC 25:HHHHHHHHHH
23| 11:MMMMMMMM 19:T 20:CCCCCC 26:HHHHHHHHH
24| 10:MMMMMMMMM 19:T 20:CCCCCCC 27:HHHHHHHH
25| 10:MMMMMMMMM 19:T 20:CCCCCCC 27:HHHHHHHHH
26| 10:MMMMMMMM 18:C 19:T 20:CCCCCCC 27:HHHHHHHHH
27| 11:MMMMMM 17:CC 19:T 20:CCCCCCCC 28:HHHHHHHH
28| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HHHHHHH
29| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HHHHHHHH
30| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HHHHHH
31| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HHHHHH
32| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HHHHH
33| 11:AAAAA 16:CCC 19:T 20:CCCCCCCCC 28:HH 31:HHH
34| 10:AAAAA 15:CCCC 19:T 20:CCCCCCCCC 28:H 31:H 33:H
35| 9:GGGG 14:CCCCC 19:T 20:CCCCCCCCC
36| 8:GGGGGG 15:WWWWWWWWWWWWWW 16:YY
37| 8:GGGGGG 15:WWWWWWWWWWWWWW 16:YY
38| 9:GGGG 15:LLLL 19:T 20:LLLLLLLLL
39| 6:XXXXXXXX 15:LLLL 19:T 20:LLLLLLLLL
40| 8:BBB 15:LLLL 19:T 20:LLLLLLLLLL
41| 8:BBB 14:LLLLL 19:T 20:LLLLLLLLLL
42| 8:BBB 14:LLLLL 19:T 20:LLLLLLLLLLL
43| 7:BBB 14:LLLLL 19:P 20:LLLLLLLLLLL
44| 7:BBB 13:LLLLL 18:PP 20:LLLLLLLLLLL
45| 7:BBB 13:LLLL 17:PPP 20:LLLLLLLLLLLL
46| 6:BBB 13:LLL 16:PPPP 20:LLLLLLLLLLLL
47| 6:BBB 16:PPPPP 21:LLLLLLLLLL
48| 6:BBB 16:PPPPP 23:QQQQQ
49| 5:BBB 16:PPPPP 23:QQQQQ
50| 5:BBB 15:PPPPP 23:QQQQQ
51| 5:BBB 15:PPPPP 23:QQQQQ
52| 4:BBB 15:PPPPP 23:QQQQQ
53| 4:BBB 15:OOOOO 23:RRRRR
54| 4:BBB 15:OOOOO 23:RRRRR
55| 3:BBB 15:OOOOO 23:RRRRR
56| 3:BB 15:OOOOO 23:RRRRR
57| 3:BB 14:OOOOOO 23:RRRRR
58| 3:B 14:OOOOOO 23:RRRRR
59| 13:OOOOOOO 23:RRRRRR
60| 12:OOOOOOOO 23:RRRRRR
61| 12:OOOOOOOO 23:RRRRRR
62| 12:ZZZZZZZZ 23:ZZZZZZ
"""

OVR_B = [
    # hair shine arc (upper front of the head)
    (15, 4, 4), (16, 4, 4), (17, 3, 4), (18, 3, 4), (19, 3, 4), (20, 4, 3), (14, 5, 3),
    # pauldron glint
    (12, 23, 4), (11, 24, 4), (12, 24, 3),
    # blade glint
    (8, 41, 4), (7, 44, 4), (6, 48, 4),
    # boot toe and buckle-side leather shine
    (13, 59, 4), (12, 60, 3),
    # cheek warmth / nose, cheek highlight
    (11, 14, 4), (12, 15, 3),
    # coat highlight: lit collar trim and shoulder top
    (19, 24, 4), (19, 25, 4), (21, 23, 4), (22, 23, 4),
]


def line(pts, lv, dx=0):
    """Pixels along a polyline, as override tuples (x, y, level)."""
    res = []
    for (x0, y0), (x1, y1) in zip(pts, pts[1:]):
        n = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(n + 1):
            res.append((round(x0 + (x1 - x0) * i / n) + dx, round(y0 + (y1 - y0) * i / n), lv))
    return res


def strands(lines):
    """Each lock edge: dark seam (1) with a lit strand (3) on its front side."""
    res = []
    for pts in lines:
        res += line(pts, 3, dx=-1)
        res += line(pts, 1)
    return res


HAIR_B = strands([
    [(24, 9), (25, 14), (26, 19), (27, 23), (28, 28)],
    [(28, 7), (29, 12), (30, 18), (31, 24), (31, 29)],
    [(32, 9), (33, 15), (34, 21)],
]) + line([(14, 7), (14, 8)], 1) + line([(17, 5), (17, 8)], 1) + line([(21, 6), (22, 9)], 1) \
    + line([(15, 6), (15, 7)], 3) + line([(19, 5), (19, 7)], 3)


# ---------------------------------------------------------------- A 32x48
MAP_A = """
1| 13:HHHHHH
2| 10:HHHHHHHHHHHH
3| 9:HHHHHHHHHHHHHH
4| 8:HHHHHHHHHHHHHHHH
5| 8:HHHHHHHHHHHHHHHH
6| 8:HHHHHHHHHHHHHHHH 11:F 14:FF
7| 8:H 9:FFFFFFFF 17:HHHHHHH 9:bb 13:bbb
8| 8:FFFFFFFFF 17:HHHHHHH 9:ee 13:eee
9| 8:FFFFFFFFF 17:HHHHHHHH 9:wi 13:wie
10| 7:FFFFFFFFFF 17:HHHHHHHH 9:ii 13:iii
11| 8:FFFFFFFFF 17:HHHHHHHH
12| 9:FFFFFFFF 17:HHHHHHHH 11:mm
13| 9:FFFFFFF 16:HHHHHHHHH
14| 10:FFFF 14:NN 16:HHHHHHHHH
15| 12:NNNN 16:HHHHHHHH
16| 8:MMMM 12:TTTT 16:C 17:HHHHHHH
17| 6:MMMMMM 12:T 13:CCCC 17:HHHHHHH
18| 6:MMMMMM 12:T 13:CCCCC 18:HHHHHH
19| 6:MMMMM 11:C 12:T 13:CCCCC 18:HHHHHH
20| 7:AAAA 11:C 12:T 13:CCCCCC 19:HHHHH
21| 7:AAAA 11:C 12:T 13:CCCCCC 19:HHHHH
22| 7:AAAA 11:C 12:T 13:CCCCCC 19:HHHH
23| 7:AAAA 11:C 12:T 13:CCCCCC 19:HHHH
24| 7:AAAA 11:C 12:T 13:CCCCCC 19:H 21:HH
25| 6:GGGG 10:CC 12:T 13:CCCCCC 19:H 22:H
26| 5:GGGGG 10:WWWWWWWWWW 11:Y
27| 5:GGGG 10:WWWWWWWWWW 11:Y
28| 3:XXXXXX 10:LL 12:T 13:LLLLLLL
29| 5:BB 10:LL 12:T 13:LLLLLLL
30| 5:BB 10:LL 12:T 13:LLLLLLLL
31| 5:BB 9:LLL 12:P 13:LLLLLLLL
32| 4:BB 9:LL 11:PP 13:LLLLLLLL
33| 4:BB 9:L 10:PPP 13:LLLLLLLL
34| 4:BB 10:PPPP 14:LLLLLLL
35| 3:BB 10:PPPP 15:QQQQ
36| 3:BB 10:PPPP 15:QQQQ
37| 3:BB 10:PPPP 15:QQQQ
38| 3:BB 10:OOOO 15:RRRR
39| 2:BB 10:OOOO 15:RRRR
40| 2:BB 10:OOOO 15:RRRR
41| 2:B 9:OOOOO 15:RRRR
42| 2:B 9:OOOOO 15:RRRR
43| 8:OOOOOO 15:RRRRR
44| 8:OOOOOO 15:RRRRR
45| 8:OOOOOO 15:RRRRR
46| 8:ZZZZZZ 15:ZZZZZ
"""

OVR_A = strands([
    [(17, 7), (18, 11), (19, 16), (20, 21)],
    [(21, 6), (22, 11), (22, 16)],
]) + line([(11, 4), (11, 5)], 1) + line([(15, 4), (16, 6)], 1) + [
    (10, 3, 4), (11, 2, 4), (12, 2, 4), (13, 2, 3), (9, 4, 3),
    (7, 17, 4), (8, 17, 3),
    (5, 30, 4), (4, 34, 4),
    (8, 43, 3), (7, 10, 3),
    (9, 11, 4), (12, 18, 4), (13, 17, 4), (14, 17, 4),
]

# ---------------------------------------------------------------- B field 24x32 (drawn facing left, flipped)
MAP_BF = """
1| 9:HHHHH
2| 7:HHHHHHHHH
3| 6:HHHHHHHHHHH
4| 5:HHHHHHHHHHHH
5| 5:H 6:FFFFFFF 13:HHHH 7:b 10:bb
6| 5:FFFFFFFF 13:HHHHH 7:e 10:ee
7| 6:FFFFFFF 13:HHHHH 7:i 10:wi
8| 6:FFFFFFF 13:HHHHH
9| 7:FFFFF 12:HHHHHH 8:m
10| 8:NNN 11:HHHHHH
11| 5:MMMM 9:TT 11:CC 13:HHHH
12| 4:MMMMM 9:T 10:CCCC 14:HHH
13| 4:MMMM 8:C 9:T 10:CCCCC 15:HH
14| 5:AAA 8:C 9:T 10:CCCCC 15:H
15| 5:AAA 7:X 8:C 9:T 10:CCCCC 15:H
16| 5:GGG 8:WWWWWWW 9:Y
17| 5:GG 8:LLLLLLL 15:OO
18| 8:LLL 11:PP 13:LL 16:OO
19| 8:PPPP 13:QQQ 17:OO
20| 8:PPPP 13:QQQ 18:O
21| 8:PPPP 13:QQQ
22| 8:PPPP 13:QQQ
23| 8:OOOO 13:RRR
24| 8:OOOO 13:RRR
25| 8:OOOO 13:RRR
26| 7:OOOOO 13:RRRR
27| 7:OOOOO 13:RRRR
28| 7:ZZZZZ 13:ZZZZ
"""

OVR_BF = line([(13, 5), (14, 9)], 1) + [(8, 2, 4), (9, 2, 4), (10, 1, 3), (5, 12, 4), (7, 3, 3), (9, 3, 1),
                                         (6, 7, 4), (10, 12, 4), (11, 12, 4)]


def build_all(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    imgs = {}
    imgs['B_battle'] = S.build(MAP_B, 48, 64, PARTS, RAMPS, HAIR_B + OVR_B, rim_rows=range(0, 36))
    imgs['A_battle'] = S.build(MAP_A, 32, 48, PARTS, RAMPS, OVR_A, rim_rows=range(0, 27))
    imgs['B_field'] = S.build(MAP_BF, 24, 32, PARTS, RAMPS, OVR_BF, rim_rows=range(0, 17), flip=True, oy=2)
    for k, img in imgs.items():
        img.save(os.path.join(out_dir, f'swordsman_{k}.png'))
        img.resize((img.width * 4, img.height * 4), 0).save(os.path.join(out_dir, f'swordsman_{k}_4x.png'))
    compare(imgs, out_dir)
    return imgs


def compare(imgs, out_dir):
    """Current vs A vs B at 4x, bottom-aligned, labeled, on #1b1b26."""
    from PIL import Image, ImageDraw, ImageFont
    cur = Image.open(os.path.join(HERE, '..', 'swordsman_battle.png')).convert('RGBA')
    items = [('Current', cur), ('A 32x48', imgs['A_battle']), ('B 48x64', imgs['B_battle'])]
    k, pad, label_h = 4, 32, 44
    W = sum(i.width * k for _, i in items) + pad * (len(items) + 1)
    H = 64 * k + pad * 2 + label_h
    sheet = Image.new('RGBA', (W, H), (0x1b, 0x1b, 0x26, 255))
    d = ImageDraw.Draw(sheet)
    try:
        font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf', 16)
    except OSError:
        font = ImageFont.load_default()
    x = pad
    base = pad + 64 * k
    for name, img in items:
        big = img.resize((img.width * k, img.height * k), Image.NEAREST)
        sheet.alpha_composite(big, (x, base - big.height))
        tw = d.textlength(name, font=font)
        d.text((x + (big.width - tw) / 2, base + 14), name, fill=(0xe6, 0xe6, 0xee, 255), font=font)
        x += big.width + pad
    sheet.save(os.path.join(out_dir, 'compare_4x.png'))


if __name__ == '__main__':
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.normpath(os.path.join(HERE, '..', 'style_test'))
    for k, img in build_all(out).items():
        px = list((getattr(img, 'get_flattened_data', None) or img.getdata)())
        cols = {p[:3] for p in px if p[3] == 255}
        assert not any(0 < p[3] < 255 for p in px)
        print(k, img.size, 'colors', len(cols))
