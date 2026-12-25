"""Cut-out animation for the PixelLab sprites: builds idle and strike frames
by moving parts of one drawing (no new art).

usage: python3 tools/anim/cutout_anim.py <character|all> [--preview out.png]

Each character in CHARACTERS gives, for its south-west (left-facing) sprite:
  waist     the row that splits upper body from legs (breathing and leaning
            move only the rows above it)
  parts     named polygons (sprite pixels) that move as rigid pieces
  idle      frames of {"breath": dy}
  strike    frames of {"lean": px, "<part>": [dx, dy] or {"rot": deg, "dx", "dy"}}
  pivots    for a rotating part, the point it turns round (the grip)
  slide     parts that slide through the grip (stamped along the move, no gap)
A moved part leaves a hole where it covered the body; holes are filled from
the nearest body pixel that did not move. Frames are written to
art/characters/anim/<sprite>_<anim>_<i>.png (left-facing; the game mirrors
them for right-facing).
"""
import os
import sys
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "art", "characters")
OUT = os.path.join(SRC, "anim")

CHARACTERS = {
    "shield_lance": {
        "waist": 28,
        "parts": {
            # the lance below the hand, out to the tip (the hand stays on the arm)
            "lance_low": [(0, 33), (10, 26), (13, 28), (11, 32), (4, 40), (0, 40)],
            # the butt of the lance above the shoulder
            "lance_high": [(32, 0), (45, 0), (45, 7), (37, 12), (33, 12)],
        },
        "slide": ["lance_low", "lance_high"],  # parts that slide through the grip: no gap behind them
        "idle": [{"breath": 0}, {"breath": 0}, {"breath": 1}, {"breath": 1}],
        "strike": [
            {"lean": 1, "lance_low": [2, -2], "lance_high": [2, -2]},   # wind-up: draw the lance back
            {"lean": -2, "lance_low": [-3, 2], "lance_high": [-3, 2]},  # thrust
            {"lean": -2, "lance_low": [-5, 4], "lance_high": [-5, 4]},  # full reach (impact)
            {"lean": -1, "lance_low": [-2, 1], "lance_high": [-2, 1]},  # recover
            {},
        ],
    },
    "gunblade": {
        "waist": 27,
        "parts": {"blade": [(1, 37), (15, 30), (23, 28), (25, 33), (15, 36), (6, 42), (1, 42)]},
        "pivots": {"blade": (21, 31)},
        "idle": [{"breath": 0}, {"breath": 0}, {"breath": 1}, {"breath": 1}],
        "strike": [
            {"lean": 1, "blade": {"rot": -75}},   # wind-up: blade raised back over the shoulder
            {"lean": -2, "blade": {"rot": -20}},  # the slash comes down
            {"lean": -3, "blade": {"rot": 15}},   # follow-through low
            {"lean": -1, "blade": {"rot": 5}},    # recover
            {},
        ],
    },
    "cook": {
        "waist": 26,
        "parts": {"pan": [(0, 7), (15, 6), (18, 21), (20, 27), (16, 30), (8, 26), (0, 23)]},
        "pivots": {"pan": (17, 26)},
        "idle": [{"breath": 0}, {"breath": 0}, {"breath": 1}, {"breath": 1}],
        "strike": [
            {"lean": 1, "pan": {"rot": -30}},    # wind-up: pan raised high
            {"lean": -2, "pan": {"rot": 35}},    # slam down
            {"lean": -3, "pan": {"rot": 55}},    # impact
            {"lean": -1, "pan": {"rot": 15}},    # recover
            {},
        ],
    },
    "swordsman": {
        # his sword is drawn by the game (it swings in code), so only breathing;
        # the waist sits above his hands so the sword stays in his grip
        "waist": 24,
        "parts": {},
        "idle": [{"breath": 0}, {"breath": 0}, {"breath": 1}, {"breath": 1}],
        "strike": [],
    },
}


def polygon_mask(size, poly):
    """The polygon grown by one px, so a part's outline moves with it."""
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).polygon(poly, fill=255)
    return m.filter(ImageFilter.MaxFilter(3))


def shift_rows(img, waist, dy=0, lean=0):
    """Upper body (rows < waist): down by dy, and sheared by lean px at the
    top (0 at the waist). Legs stay put."""
    w, h = img.size
    src = img.load()
    out = img.copy()
    o = out.load()
    for y in range(waist):
        for x in range(w):
            o[x, y] = (0, 0, 0, 0)
    for y in range(waist):
        k = (waist - y) / waist
        sx = round(lean * k)
        ny = y + dy
        if ny >= waist + dy or ny >= h:
            continue
        for x in range(w):
            p = src[x, y]
            if p[3] == 0:
                continue
            nx = x + sx
            if 0 <= nx < w and 0 <= ny < h:
                o[nx, ny] = p
    return out


def frame(base, spec, cfg):
    w, h = base.size
    parts = cfg.get("parts", {})
    moving = {name: off for name, off in spec.items() if name in parts and off not in ([0, 0], (0, 0), {})}
    body = base.copy()
    pieces = []
    if moving:
        bp = body.load()
        holes = set()
        for name, off in moving.items():
            m = polygon_mask(base.size, parts[name]).load()
            piece = Image.new("RGBA", base.size, (0, 0, 0, 0))
            pp = piece.load()
            for y in range(h):
                for x in range(w):
                    if m[x, y] and bp[x, y][3] > 0:
                        pp[x, y] = bp[x, y]
                        bp[x, y] = (0, 0, 0, 0)
                        holes.add((x, y))
            pieces.append((piece, off))
        fill_holes(body, holes, parts, base)
    body = shift_rows(body, cfg["waist"], spec.get("breath", 0), spec.get("lean", 0))
    slide = set(cfg.get("slide", []))
    pivots = cfg.get("pivots", {})
    for (name, off), (piece, _) in zip(moving.items(), pieces):
        if isinstance(off, dict):  # rotate round the grip, then shift
            turned = piece.rotate(off.get("rot", 0), resample=Image.NEAREST, center=pivots[name])
            moved = Image.new("RGBA", base.size, (0, 0, 0, 0))
            moved.paste(turned, (off.get("dx", 0), off.get("dy", 0)), turned)
            body.alpha_composite(moved)
            continue
        dx, dy = off
        steps = max(abs(dx), abs(dy)) if name in slide else 1
        # a sliding part is stamped at every step from where it was: the shaft
        # stays one piece through the grip; the last stamp is the part itself
        for i in range(1, steps + 1):
            moved = Image.new("RGBA", base.size, (0, 0, 0, 0))
            moved.paste(piece, (round(dx * i / steps), round(dy * i / steps)), piece)
            body.alpha_composite(moved)
    return body


def fill_holes(body, holes, parts, base):
    """A hole inside the body's outline gets the colour of the nearest pixel
    that stayed; a hole at the outline edge stays empty."""
    bp = body.load()
    w, h = body.size
    for (x, y) in sorted(holes, key=lambda p: p[1]):
        best = None
        for r in range(1, 4):
            for dx in range(-r, r + 1):
                for dy in range(-r, r + 1):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in holes and bp[nx, ny][3] > 0:
                        best = bp[nx, ny]
                        break
                if best:
                    break
            if best:
                break
        inside = sum(1 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                     if 0 <= x + dx < w and 0 <= y + dy < h and bp[x + dx, y + dy][3] > 0) >= 3
        if best and inside:
            bp[x, y] = best


PAD = 8  # empty px added on each side so a thrust or swing never leaves the frame


def padded(img):
    out = Image.new("RGBA", (img.width + PAD * 2, img.height), (0, 0, 0, 0))
    out.paste(img, (PAD, 0))
    return out


def build(name):
    cfg = dict(CHARACTERS[name])
    # parts are given in the 48 px sprite's coordinates; shift them for the padding
    cfg["parts"] = {k: [(x + PAD, y) for x, y in v] for k, v in cfg.get("parts", {}).items()}
    base = padded(Image.open(os.path.join(SRC, name + "_south-west.png")).convert("RGBA"))
    os.makedirs(OUT, exist_ok=True)
    made = {}
    cfg["pivots"] = {k: (x + PAD, y) for k, (x, y) in cfg.get("pivots", {}).items()}
    for anim in ("idle", "strike"):
        frames = [frame(base, spec, cfg) for spec in cfg[anim]]
        for i, f in enumerate(frames):
            f.save(os.path.join(OUT, "%s_%s_%d.png" % (name, anim, i)))
        made[anim] = frames
    return made


def preview(all_made, path, scale=4):
    rows = [(n, a, fr) for n, m in all_made.items() for a, fr in m.items()]
    cols = max(len(fr) for _, _, fr in rows)
    fw = 48 + PAD * 2
    sheet = Image.new("RGBA", (cols * fw * scale, len(rows) * 48 * scale), (40, 40, 52, 255))
    for r, (_, _, fr) in enumerate(rows):
        for c, f in enumerate(fr):
            sheet.alpha_composite(f.resize((fw * scale, 48 * scale), Image.NEAREST), (c * fw * scale, r * 48 * scale))
    sheet.save(path)


if __name__ == "__main__":
    names = list(CHARACTERS) if sys.argv[1] == "all" else [sys.argv[1]]
    made = {n: build(n) for n in names}
    if "--preview" in sys.argv:
        preview(made, sys.argv[sys.argv.index("--preview") + 1])
    print("built", ", ".join("%s (%s)" % (n, ", ".join("%s %d" % (a, len(f)) for a, f in m.items())) for n, m in made.items()))
