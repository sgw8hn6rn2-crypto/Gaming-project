"""Build all party draft sprites into art/drafts/.

Usage: python3 art/drafts/tools/make_sprites.py [out_dir]   (default: art/drafts/)
Sprite sources live in c_<role>.py next to this file (ASCII grids + palettes).
"""
import importlib
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import lib  # noqa: E402
from PIL import Image, ImageDraw, ImageFont  # noqa: E402

ROLES = ['swordsman', 'gunblade', 'shield_lance', 'cook', 'musician', 'gambler']
LABELS = {'shield_lance': 'SHIELD & LANCE'}
BG = (0x1b, 0x1b, 0x26, 255)

out = sys.argv[1] if len(sys.argv) > 1 else os.path.normpath(os.path.join(HERE, '..'))
os.makedirs(out, exist_ok=True)

battles = {}
report = []
for role in ROLES:
    m = importlib.import_module('c_' + role)
    b = lib.build(m.BATTLE, m.PAL, 32, 48, role + '_battle')            # faces left
    f = lib.build(m.FIELD, m.PAL, 16, 24, role + '_field', flip=True)   # drawn left, flipped to face right
    b.save(os.path.join(out, f'{role}_battle.png'))
    f.save(os.path.join(out, f'{role}_field.png'))
    lib.scale(b, 4).save(os.path.join(out, f'{role}_battle_4x.png'))
    battles[role] = b
    pal_hex = {v[0].lower() for v in m.PAL.values()}
    for kind, img in (('battle', b), ('field', f)):
        cols = lib.colors(img)
        used = {'#%02x%02x%02x' % c for c in cols}
        assert used <= pal_hex, (role, kind, used - pal_hex)
        assert not lib.partial_alpha(img)
        report.append((role, kind, img.size, len(cols), img.getbbox()))

# lineup
k, pad, label_h = 4, 24, 40
cell_w = 32 * k + pad
W = cell_w * len(ROLES) + pad
H = 48 * k + pad * 2 + label_h
sheet = Image.new('RGBA', (W, H), BG)
d = ImageDraw.Draw(sheet)
try:
    font = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf', 15)
except OSError:
    font = ImageFont.load_default()
for i, role in enumerate(ROLES):
    x = pad + i * cell_w
    sheet.alpha_composite(lib.scale(battles[role], k), (x, pad))
    text = LABELS.get(role, role.upper())
    tw = d.textlength(text, font=font)
    d.text((x + (32 * k - tw) / 2, pad + 48 * k + 12), text, fill=(0xe6, 0xe6, 0xee, 255), font=font)
sheet.save(os.path.join(out, 'lineup_4x.png'))

for r in report:
    print('%-13s %-6s size=%s colors=%2d bbox=%s' % r)
