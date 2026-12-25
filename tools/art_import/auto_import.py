"""Import every image waiting in art/incoming/ into the game, by file name.

usage: python3 -I tools/art_import/auto_import.py

File names (the ones docs/chatgpt/HANDOFF.md asks for):
  <sprite>_idle.png, _strike.png, _walk.png   4-frame sheets
  <sprite>_hurt.png                            2 frames: hurt, knocked out
  <sprite>_base.png                            one still: the character's main sprite
  battle_bg.png, title_bg.png                  backgrounds (480 x 270)

Sheets become art/characters/anim/<sprite>_<anim>_<i>.png, a base becomes
art/characters/<sprite>_south-west.png (plus the mirrored south-east), and a
background becomes art/backgrounds/<name>.png. A preview of each import is
written to docs/chatgpt/previews/, and the source is moved to
art/incoming/done/ so it is not imported twice. Files with other names are
left alone and listed.
"""
import os
import shutil
import subprocess
import sys
from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
INCOMING = os.path.join(ROOT, "art", "incoming")
DONE = os.path.join(INCOMING, "done")
CHARS = os.path.join(ROOT, "art", "characters")
PREVIEWS = os.path.join(ROOT, "docs", "chatgpt", "previews")
SHEET = os.path.join(os.path.dirname(os.path.abspath(__file__)), "import_sheet.py")

FRAMES = {"idle": 4, "strike": 4, "walk": 4, "hurt": 2}
BIG = {"warden": ("62", "80x64", "64x64")}  # height, anim canvas, base canvas
ENEMIES = {"shade", "warden"}  # drawn facing right


def run_sheet(path, sprite, anim, frames, extra):
    os.makedirs(PREVIEWS, exist_ok=True)
    preview = os.path.join(PREVIEWS, "%s_%s.png" % (sprite, anim))
    cmd = [sys.executable, "-I", SHEET, path, sprite, anim, "--frames", str(frames), "--preview", preview] + extra
    subprocess.run(cmd, check=True)


def import_anim(path, sprite, anim):
    extra = []
    if sprite in BIG:
        extra += ["--height", BIG[sprite][0], "--canvas", BIG[sprite][1]]
    if sprite in ENEMIES:
        extra += ["--face", "right"]
    palette = os.path.join(CHARS, "%s_south-west.png" % sprite)
    if os.path.exists(palette):
        extra += ["--palette", palette]
    run_sheet(path, sprite, anim, FRAMES[anim], extra)


def import_base(path, sprite):
    height, _, canvas = BIG.get(sprite, ("46", "", "48x48"))
    tmp = os.path.join(INCOMING, ".tmp_base")
    extra = ["--height", height, "--canvas", canvas, "--out", tmp]
    if sprite in ENEMIES:
        extra += ["--face", "right"]
    run_sheet(path, sprite, "base", 1, extra)
    still = Image.open(os.path.join(tmp, "%s_base_0.png" % sprite))
    still.save(os.path.join(CHARS, "%s_south-west.png" % sprite))
    still.transpose(Image.Transpose.FLIP_LEFT_RIGHT).save(os.path.join(CHARS, "%s_south-east.png" % sprite))
    shutil.rmtree(tmp)


def import_background(path, name):
    img = Image.open(path).convert("RGB")
    w, h = img.size
    target = 480 / 270
    if w / h > target:  # too wide: crop the sides
        nw = round(h * target)
        img = img.crop(((w - nw) // 2, 0, (w - nw) // 2 + nw, h))
    else:  # too tall: keep the bottom (the ground) and crop the top
        nh = round(w / target)
        img = img.crop((0, h - nh, w, h))
    small = img.resize((480, 270), Image.Resampling.BOX).quantize(colors=48, dither=Image.Dither.NONE).convert("RGB")
    out = os.path.join(ROOT, "art", "backgrounds", name + ".png")
    small.save(out)
    os.makedirs(PREVIEWS, exist_ok=True)
    small.resize((960, 540), Image.Resampling.NEAREST).save(os.path.join(PREVIEWS, name + ".png"))
    print("wrote", os.path.relpath(out, ROOT))


def main():
    if not os.path.isdir(INCOMING):
        print("nothing to import")
        return 0
    imported, skipped = [], []
    for name in sorted(os.listdir(INCOMING)):
        path = os.path.join(INCOMING, name)
        if not name.lower().endswith(".png") or not os.path.isfile(path):
            continue
        stem = name[:-4].lower()
        try:
            if stem in ("battle_bg", "title_bg"):
                import_background(path, stem)
            elif "_" in stem and stem.rsplit("_", 1)[1] in FRAMES:
                sprite, anim = stem.rsplit("_", 1)
                import_anim(path, sprite, anim)
            elif stem.endswith("_base"):
                import_base(path, stem[: -len("_base")])
            else:
                skipped.append(name)
                continue
        except (subprocess.CalledProcessError, SystemExit, OSError) as e:
            print("FAILED", name, e)
            skipped.append(name)
            continue
        os.makedirs(DONE, exist_ok=True)
        shutil.move(path, os.path.join(DONE, name))
        imported.append(name)
    print("imported:", ", ".join(imported) or "none")
    if skipped:
        print("not imported (unknown name or failed):", ", ".join(skipped))
    return 0


if __name__ == "__main__":
    sys.exit(main())
