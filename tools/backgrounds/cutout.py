# Keeps the pixels whose depth is not the sky's (0) and writes a transparent PNG.
# usage: cutout.py <final.png> <depth.png> <out.png> [preview.png]
import sys
from PIL import Image
final = Image.open(sys.argv[1]).convert("RGBA")
depth = Image.open(sys.argv[2]).convert("L")
out = Image.new("RGBA", final.size, (0, 0, 0, 0))
fp, dp, op = final.load(), depth.load(), out.load()
kept = 0
for y in range(final.height):
    for x in range(final.width):
        if dp[x, y] > 0:
            op[x, y] = fp[x, y]
            kept += 1
out.save(sys.argv[3])
print(sys.argv[3], final.size, "kept %.1f%%" % (100 * kept / (final.width * final.height)))
if len(sys.argv) > 4:
    bg = Image.new("RGBA", final.size)
    b = bg.load()
    for y in range(final.height):
        for x in range(final.width):
            b[x, y] = (90, 40, 90, 255) if (x // 8 + y // 8) % 2 else (60, 25, 60, 255)
    bg.alpha_composite(out)
    bg.resize((final.width * 2, final.height * 2), Image.NEAREST).save(sys.argv[4])
