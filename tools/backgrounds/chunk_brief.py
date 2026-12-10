# Splits a wide layer brief into equal-width chunk briefs (same world positions).
# usage: chunk_brief.py <brief.json> <total_width> <chunks> <outdir>
import json, sys, copy
src, total, n, outdir = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4]
b = json.load(open(src))
cw = total // n
MARGIN = 70  # px: a lamp this close to a join is dropped (with its post and bulb)
lamps = b["light"]["lamps"]
drop = set()
for l in lamps:
    px = l["x"] * total
    if any(abs(px - k * cw) < MARGIN for k in range(1, n)):
        drop.add(round(l["x"], 3))
def near_dropped(s):
    if not s["id"].startswith(("post", "bulb")):
        return False
    x = s["box"][0]
    return any(abs(x - d) < 0.02 for d in drop)
for c in range(n):
    x0 = c * cw
    nb = copy.deepcopy(b)
    nb["size"] = [cw, b["size"][1]]
    shapes = []
    for s in b["shapes"]:
        if s["plane"] == "sky":
            shapes.append(copy.deepcopy(s)); continue
        if near_dropped(s):
            continue
        bx, by, bw, bh = s["box"]
        px0, px1 = bx * total, (bx + bw) * total
        if px1 <= x0 or px0 >= x0 + cw:
            continue
        t = copy.deepcopy(s)
        t["box"] = [round((px0 - x0) / cw, 5), by, round((px1 - px0) / cw, 5), bh]
        for key in ("pattern", "edge"):   # cells are shares of the shorter side: unchanged
            pass
        shapes.append(t)
    nb["shapes"] = shapes
    nb["light"]["lamps"] = [dict(l, x=round((l["x"] * total - x0) / cw, 5)) for l in lamps
                            if round(l["x"], 3) not in drop and x0 <= l["x"] * total < x0 + cw]
    json.dump(nb, open("%s/chunk%d.json" % (outdir, c), "w"), indent=1)
    print("chunk", c, len(shapes), "shapes", len(nb["light"]["lamps"]), "lamps")
