"""Neo-retro shading engine for the style test.

A sprite is authored as a PART MAP: every pixel names a part (hair, face,
coat torso, sleeve...). Each part points at a 5-step color ramp (0 = darkest,
4 = highlight). The engine then shades the map with one consistent light:

  * Light comes from the upper FRONT of the character (the side facing the
    enemy). Maps are drawn facing LEFT, so the light is upper-left in the map.
  * Each horizontal run of a part gets a shadow band on its back side (about
    35% of the run) and a 1 px lit edge on its front side (cylinder forms,
    clustered, no pillow shading).
  * Top edges open to the air get +1 (lit from above); top edges under another
    part get -1 (cast shadow: under bangs, chin, pauldron, belt).
  * Parts flagged rim=True get a 1 px cool rim light on their back edge.
  * Hand overrides set exact levels (hair shine, glints, strands).
  * Sel-out: the outline pixel takes the darkest step (0) of the material it
    touches on shadow sides (back, bottom), and step 1 on lit sides (front, top).
    No interior lines: parts separate by value.

Rows are written as tokens "x:chars", painted left to right, later tokens on
top, so coordinates are explicit.
"""
from PIL import Image


def hex2rgba(h):
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def parse_map(spec, w, h, oy=0):
    g = [['.'] * w for _ in range(h)]
    for line in spec.strip('\n').split('\n'):
        line = line.strip()
        if not line or line.startswith('#'):
            continue
        y, rest = line.split('|', 1)
        y = int(y) + oy
        for tok in rest.split():
            x, chars = tok.split(':')
            x = int(x)
            for i, c in enumerate(chars):
                if c != '_':
                    g[y][x + i] = c
    return g


def shade(g, parts, overrides=(), rim_rows=None):
    """Return a grid of (ramp, level) or None."""
    h, w = len(g), len(g[0])
    out = [[None] * w for _ in range(h)]
    orig = g
    # Fixed details (eyes, mouth, brows) must not break the shading runs of
    # the part they sit on, so shade as if they were that part.
    g = [row[:] for row in orig]
    for y in range(h):
        for x in range(w):
            if g[y][x] != '.' and 'fixed' in parts[g[y][x]]:
                left = g[y][x - 1] if x > 0 else '.'
                if left != '.' and 'fixed' not in parts[left]:
                    g[y][x] = left
                else:
                    nx = x + 1
                    while nx < w and orig[y][nx] != '.' and 'fixed' in parts[orig[y][nx]]:
                        nx += 1
                    g[y][x] = orig[y][nx] if nx < w else '.'

    def part(x, y):
        if 0 <= x < w and 0 <= y < h:
            return g[y][x]
        return '.'

    for y in range(h):
        x = 0
        while x < w:
            c = g[y][x]
            if c == '.':
                x += 1
                continue
            x0 = x
            while x < w and g[y][x] == c:
                x += 1
            x1 = x - 1
            info = parts[c]
            run = x1 - x0 + 1
            ns = max(1, round(run * info.get('shadow', 0.35))) if run >= 2 else 0
            for xx in range(x0, x1 + 1):
                lv = 2 + info.get('off', 0)
                if xx > x1 - ns:
                    lv -= 1
                elif xx == x0 and run >= 3:
                    lv += 1
                up = part(xx, y - 1)
                if up != c:
                    if up == '.':
                        lv += 1
                    elif not parts.get(up, {}).get('no_cast'):
                        lv -= 1
                lv = max(info.get('min', 1), min(3, lv))
                if info.get('rim') and part(xx + 1, y) == '.' and (rim_rows is None or y in rim_rows):
                    lv = 3
                out[y][xx] = (info['ramp'], lv)
    for y in range(h):
        for x in range(w):
            c = orig[y][x]
            if c != '.' and 'fixed' in parts[c]:
                out[y][x] = parts[c]['fixed']
    for x, y, lv in overrides:
        c = orig[y][x]
        if c != '.' and 'fixed' not in parts[c]:
            out[y][x] = (parts[c]['ramp'], lv)
    return out


def selout(g, sh, parts, dark=False):
    """Add the selective outline around the silhouette.

    dark=True gives a solid dark outline (step 0 of the touching material on
    every side) instead of the lighter lit-side outline."""
    h, w = len(g), len(g[0])
    res = [row[:] for row in sh]
    for y in range(h):
        for x in range(w):
            if g[y][x] != '.':
                continue
            best = None
            # (dx, dy, level): neighbor offset from the empty pixel
            for dx, dy, lv in ((-1, 0, 0), (0, -1, 0), (1, 0, 1), (0, 1, 1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < w and 0 <= ny < h):
                    continue
                c = g[ny][nx]
                if c == '.':
                    continue
                info = parts[c]
                ramp = info.get('outline_ramp') or info.get('ramp') or info['fixed'][0]
                cand = (0 if dark else lv, ramp)
                if best is None or cand[0] < best[0]:
                    best = cand
            if best:
                res[y][x] = (best[1], best[0])
    return res


def render(grid, ramps):
    h, w = len(grid), len(grid[0])
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        for x in range(w):
            v = grid[y][x]
            if v:
                px[x, y] = hex2rgba(ramps[v[0]][v[1]])
    return img


def build(spec, w, h, parts, ramps, overrides=(), rim_rows=None, flip=False, oy=0, dark=False):
    g = parse_map(spec, w, h, oy)
    overrides = [(x, y + oy, lv) for x, y, lv in overrides]
    for y in range(h):
        for x in range(w):
            if g[y][x] != '.' and (x in (0, w - 1) or y in (0, h - 1)):
                raise ValueError(f'fill touches edge at ({x},{y})')
            if g[y][x] != '.' and g[y][x] not in parts:
                raise KeyError(f'unknown part {g[y][x]!r} at ({x},{y})')
    sh = shade(g, parts, overrides, rim_rows)
    img = render(selout(g, sh, parts, dark), ramps)
    if flip:
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
    return img
