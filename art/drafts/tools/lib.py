"""Tiny pixel-sprite toolkit: ASCII grids -> transparent PNGs.

Each sprite is a list of strings. '.' is transparent. Every other char maps to
a palette entry. After parsing, any transparent pixel that touches a filled
pixel (4-neighbour) becomes the outline color 'o', unless auto_outline=False.
"""
from PIL import Image, ImageDraw, ImageFont


def hex2rgba(h):
    h = h.lstrip('#')
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), 255)


def parse(rows, w, h, name='?'):
    if len(rows) != h:
        raise ValueError(f'{name}: {len(rows)} rows, expected {h}')
    grid = []
    for y, r in enumerate(rows):
        if len(r) > w:
            raise ValueError(f'{name}: row {y} has {len(r)} chars (max {w}): {r!r}')
        grid.append(list(r.ljust(w, '.')))
    return grid


def outline(grid, oc='o'):
    h, w = len(grid), len(grid[0])
    out = [row[:] for row in grid]
    for y in range(h):
        for x in range(w):
            if grid[y][x] != '.':
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and grid[ny][nx] not in '.' + oc:
                    out[y][x] = oc
                    break
    return out


def to_image(grid, pal, name='?'):
    h, w = len(grid), len(grid[0])
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    px = img.load()
    for y in range(h):
        for x in range(w):
            c = grid[y][x]
            if c == '.':
                continue
            if c not in pal:
                raise KeyError(f'{name}: char {c!r} at ({x},{y}) not in palette')
            px[x, y] = hex2rgba(pal[c][0])
    return img


def build(rows, pal, w, h, name='?', auto=True, flip=False):
    g = parse(rows, w, h, name)
    if auto:
        # make sure fills never touch the canvas edge, so the outline fits
        for y in range(h):
            for x in range(w):
                if g[y][x] not in '.o' and (x in (0, w - 1) or y in (0, h - 1)):
                    raise ValueError(f'{name}: fill touches edge at ({x},{y})')
        g = outline(g)
    img = to_image(g, pal, name)
    if flip:
        img = img.transpose(Image.FLIP_LEFT_RIGHT)
    return img


def pixels(img):
    get = getattr(img, 'get_flattened_data', None) or img.getdata
    return list(get())


def colors(img):
    return sorted({p[:3] for p in pixels(img) if p[3] == 255})


def partial_alpha(img):
    return any(0 < p[3] < 255 for p in pixels(img))


def scale(img, k):
    return img.resize((img.width * k, img.height * k), Image.NEAREST)


def preview(imgs, k=8, bg=(0x1b, 0x1b, 0x26), gap=8):
    """Side-by-side preview on a dark background, plus 1x copies at the right."""
    ws = sum(i.width * k + gap for i in imgs) + gap
    hs = max(i.height * k for i in imgs) + 2 * gap
    small = sum(i.width + 4 for i in imgs) + gap
    canvas = Image.new('RGBA', (ws + small, hs), bg + (255,))
    x = gap
    for i in imgs:
        canvas.alpha_composite(scale(i, k), (x, gap))
        x += i.width * k + gap
    for i in imgs:
        canvas.alpha_composite(i, (x, gap))
        x += i.width + 4
    return canvas


def overlay(rows, layer, ox, oy, w=None):
    """Paste ASCII `layer` onto `rows` at (ox, oy). '.' in layer is see-through,
    ' ' in layer forces transparency."""
    w = w or max(len(r) for r in rows)
    g = [list(r.ljust(w, '.')) for r in rows]
    for j, lr in enumerate(layer):
        for i, c in enumerate(lr):
            if c == '.':
                continue
            x, y = ox + i, oy + j
            if 0 <= y < len(g) and 0 <= x < w:
                g[y][x] = '.' if c == ' ' else c
    return [''.join(r) for r in g]


def outlined(layer, ox, oy):
    """Return (rows, ox, oy) of `layer` with its own 1px outline added, so it
    separates cleanly from whatever it is pasted over."""
    w = max(len(r) for r in layer) + 2
    g = [['.'] * w] + [list(('.' + r).ljust(w, '.')) for r in layer] + [['.'] * w]
    g = outline(g)
    return [''.join(r) for r in g], ox - 1, oy - 1
