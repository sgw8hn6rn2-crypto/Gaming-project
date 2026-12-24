"""Turn an AI-made sprite sheet (for example from ChatGPT) into game frames.

usage:
  python3 -I tools/art_import/import_sheet.py <sheet.png> <sprite> <anim> --frames N
      [--rows R] [--height 46] [--canvas 64x48] [--palette art/characters/<x>_south-west.png]
      [--colors 32] [--face right] [--preview out.png]

The sheet holds N frames in equal cells, left to right (and top to bottom when
--rows is more than 1), drawn large on a flat background (magenta #FF00FF is
best, but any flat color in the corners works, and transparency too).

For each cell it:
  1. removes the background (the color in the sheet's corners),
  2. keeps the largest drawing in the cell (stray specks are dropped),
  3. scales every frame by the same amount, so the tallest frame is --height
     pixels tall (46 fits the 48 px party, 62 the 64 px boss),
  4. sets the feet on the bottom row and centers them horizontally, so the
     body stays in place while a weapon swings out,
  5. reduces colors (to the palette of --palette when given, so the frames
     match the existing sprite, else to --colors colors) and makes the edges hard.

Frames are written as art/characters/anim/<sprite>_<anim>_<i>.png, facing
left like the rest of the game's art. If the sheet faces right, pass --face right.
"""
import argparse
import os
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "art", "characters", "anim")


def background_color(img):
    w, h = img.size
    corners = [img.getpixel((x, y)) for x, y in [(2, 2), (w - 3, 2), (2, h - 3), (w - 3, h - 3)]]
    corners.sort(key=lambda c: corners.count(c), reverse=True)
    return corners[0]


def strip_background(cell, bg, tol=60):
    cell = cell.convert("RGBA")
    px = cell.load()
    w, h = cell.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 128 or (abs(r - bg[0]) + abs(g - bg[1]) + abs(b - bg[2]) < tol):
                px[x, y] = (0, 0, 0, 0)
            # magenta fringe left by soft edges
            elif r > 180 and b > 180 and g < 110:
                px[x, y] = (0, 0, 0, 0)
    return cell


def largest_blob(cell):
    """Keep the biggest connected drawing plus anything close to it (a sword
    held a few pixels away); drop small specks far away."""
    w, h = cell.size
    a = cell.split()[3].load()
    seen = [[False] * w for _ in range(h)]
    blobs = []
    for y in range(h):
        for x in range(w):
            if a[x, y] and not seen[y][x]:
                stack, pts = [(x, y)], []
                seen[y][x] = True
                while stack:
                    cx, cy = stack.pop()
                    pts.append((cx, cy))
                    for nx, ny in ((cx + 1, cy), (cx - 1, cy), (cx, cy + 1), (cx, cy - 1)):
                        if 0 <= nx < w and 0 <= ny < h and a[nx, ny] and not seen[ny][nx]:
                            seen[ny][nx] = True
                            stack.append((nx, ny))
                blobs.append(pts)
    if not blobs:
        return cell
    blobs.sort(key=len, reverse=True)
    biggest = len(blobs[0])
    keep = set()
    for b in blobs:
        if len(b) >= max(20, biggest * 0.01):
            keep.update(b)
    out = Image.new("RGBA", cell.size, (0, 0, 0, 0))
    src, dst = cell.load(), out.load()
    for p in keep:
        dst[p] = src[p]
    return out


def feet_center(img):
    """x center of the lowest 12% of the drawing (the feet)."""
    box = img.getbbox()
    a = img.split()[3].load()
    top = box[3] - max(1, int((box[3] - box[1]) * 0.12))
    xs = [x for y in range(top, box[3]) for x in range(box[0], box[2]) if a[x, y]]
    return sum(xs) / len(xs) if xs else (box[0] + box[2]) / 2


def quantize(img, palette_src, colors):
    alpha = img.split()[3].point(lambda v: 255 if v >= 128 else 0)
    rgb = Image.new("RGB", img.size, (0, 0, 0))
    rgb.paste(img.convert("RGB"), mask=alpha)
    if palette_src:
        ref = Image.open(palette_src).convert("RGBA")
        cols = sorted({p[:3] for p in ref.getdata() if p[3] > 0})[:256]
        pal = Image.new("P", (1, 1))
        flat = [c for col in cols for c in col]
        pal.putpalette(flat + flat[:3] * (256 - len(cols)))
        q = rgb.quantize(palette=pal, dither=Image.Dither.NONE)
    else:
        q = rgb.quantize(colors=colors, dither=Image.Dither.NONE)
    out = q.convert("RGBA")
    out.putalpha(alpha)
    return out


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("sheet")
    ap.add_argument("sprite")
    ap.add_argument("anim")
    ap.add_argument("--frames", type=int, required=True)
    ap.add_argument("--rows", type=int, default=1)
    ap.add_argument("--height", type=int, default=46)
    ap.add_argument("--canvas", default="64x48")
    ap.add_argument("--palette")
    ap.add_argument("--colors", type=int, default=32)
    ap.add_argument("--face", choices=["left", "right"], default="left")
    ap.add_argument("--out", default=OUT)
    ap.add_argument("--preview")
    args = ap.parse_args()

    sheet = Image.open(args.sheet).convert("RGBA")
    bg = background_color(sheet)
    cols = -(-args.frames // args.rows)
    cw, ch = sheet.width // cols, sheet.height // args.rows
    cells = []
    for i in range(args.frames):
        r, c = divmod(i, cols)
        cell = sheet.crop((c * cw, r * ch, (c + 1) * cw, (r + 1) * ch))
        cell = largest_blob(strip_background(cell, bg))
        if args.face == "right":
            cell = cell.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        if not cell.getbbox():
            raise SystemExit("frame %d is empty: check --frames and --rows" % i)
        cells.append(cell)

    tallest = max(c.getbbox()[3] - c.getbbox()[1] for c in cells)
    scale = args.height / tallest
    cw_out, ch_out = (int(v) for v in args.canvas.split("x"))
    os.makedirs(args.out, exist_ok=True)
    frames = []
    for i, cell in enumerate(cells):
        box = cell.getbbox()
        fx = feet_center(cell) - box[0]
        part = cell.crop(box)
        size = (max(1, round(part.width * scale)), max(1, round(part.height * scale)))
        small = part.resize(size, Image.Resampling.BOX)
        small = quantize(small, args.palette, args.colors)
        frame = Image.new("RGBA", (cw_out, ch_out), (0, 0, 0, 0))
        x = round(cw_out / 2 - fx * scale)
        frame.paste(small, (x, ch_out - size[1]), small)
        path = os.path.join(args.out, "%s_%s_%d.png" % (args.sprite, args.anim, i))
        frame.save(path)
        frames.append(frame)
        print("wrote", os.path.relpath(path, ROOT))
    # drop leftover frames from an older, longer animation
    i = len(frames)
    while os.path.exists(os.path.join(args.out, "%s_%s_%d.png" % (args.sprite, args.anim, i))):
        os.remove(os.path.join(args.out, "%s_%s_%d.png" % (args.sprite, args.anim, i)))
        i += 1

    if args.preview:
        k = 6
        pv = Image.new("RGBA", (cw_out * k * len(frames), ch_out * k), (40, 40, 56, 255))
        for i, f in enumerate(frames):
            pv.alpha_composite(f.resize((cw_out * k, ch_out * k), Image.Resampling.NEAREST), (i * cw_out * k, 0))
        pv.save(args.preview)


if __name__ == "__main__":
    main()
