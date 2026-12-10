# Writes a pixelcore brief for one background layer of the field.
# usage: make_brief.py <layer: sky|far|mid> <width> <out.json>
import json, random, sys
layer, width, out = sys.argv[1], int(sys.argv[2]), sys.argv[3]
H = 270
fw = 480 / width          # one screen as a share of this layer's width
rng = random.Random({"sky": 1, "far": 7, "mid": 11}[layer])
shapes = [{"id": "skybg", "plane": "sky", "box": [0, 0, 1, 0.9], "tone": "#1a1a3a", "form": "flat", "pattern": "none", "role": "mass"}]
lamps = []
if layer == "sky":
    shapes.append({"id": "moon", "plane": "sky", "box": [0.80, 0.08, 0.06, 0.107], "kind": "ellipse", "tone": "#e8e4c9",
                   "form": {"kind": "round", "of": "sphere"}, "role": "light", "emis": 100, "pattern": "none"})
elif layer == "far":
    x, i = 0.0, 0
    while x < 1.0:
        w = rng.uniform(0.05, 0.10) * fw; h = rng.uniform(0.30, 0.55)
        top = 0.89 - h
        shapes.append({"id": "far%d" % i, "plane": "far", "box": [round(x, 4), round(top, 4), round(w, 4), round(h, 4)],
                       "tone": "#26264a", "form": "flat", "pattern": {"kind": "panels", "cell": 0.02}, "role": "mass",
                       "edge": {"kind": "step", "amp": 0.01, "cell": 0.03}})
        for k in range(rng.randint(0, 3)):   # a few distant lit windows
            shapes.append({"id": "fwin%d_%d" % (i, k), "plane": "far",
                           "box": [round(x + rng.uniform(0.2, 0.7) * w, 4), round(top + rng.uniform(0.1, 0.6) * h, 4), round(0.006 * fw, 4), 0.012],
                           "tone": "#e0b870", "form": "flat", "pattern": "none", "role": "light", "emis": 92})
        x += w + rng.uniform(0.0, 0.02) * fw; i += 1
elif layer == "mid":
    x, i = 0.02 * fw, 0
    while x < 1.0:
        w = rng.uniform(0.08, 0.15) * fw; h = rng.uniform(0.18, 0.32)
        top = 0.89 - h
        shapes.append({"id": "mid%d" % i, "plane": "mid", "box": [round(x, 4), round(top, 4), round(w, 4), round(h, 4)],
                       "tone": "#24243a", "form": "relief", "pattern": {"kind": "courses", "cell": 0.015}, "role": "mass"})
        for k in range(rng.randint(2, 4)):
            shapes.append({"id": "win%d_%d" % (i, k), "plane": "mid",
                           "box": [round(x + rng.uniform(0.15, 0.7) * w, 4), round(top + rng.uniform(0.15, 0.7) * h, 4), round(0.012 * fw, 4), 0.022],
                           "tone": "#ffcf7a", "form": "flat", "pattern": "none", "role": "light", "emis": 95})
        if rng.random() < 0.45 and x + w + 0.02 * fw < 1.0:   # a street lamp between buildings
            lx = x + w + 0.01 * fw
            shapes.append({"id": "post%d" % i, "plane": "mid", "box": [round(lx, 4), 0.74, round(0.006 * fw, 4), 0.15], "tone": "#3a3a44", "form": "flat", "pattern": "none", "role": "mass"})
            shapes.append({"id": "bulb%d" % i, "plane": "mid", "box": [round(lx - 0.006 * fw, 4), 0.725, round(0.018 * fw, 4), 0.018], "tone": "#ffe0a0", "form": "flat", "pattern": "none", "role": "light", "emis": 110})
            lamps.append({"x": round(lx + 0.003 * fw, 4), "y": 0.735, "radius": 0.22, "color": "#ffcf8a", "plane": "mid"})
        x += w + rng.uniform(0.02, 0.05) * fw; i += 1
planes = {"sky": ["mid", "far"], "far": ["mid", "far"], "mid": ["mid", "far"]}[layer]
brief = {"size": [width, H], "scene": [1, 1], "planes": planes, "backdrop": True, "shapes": shapes,
         "light": {"key": {"azimuth": 60, "elevation": 30, "behind": False, "color": "#9fb4ff", "intensity": 0.55},
                   "fill": {"near": 0.36, "far": 0.46}, "haze": {"color": "#2a3358", "from": 0.15, "to": 0.45},
                   "lamps": lamps, "mirrors": []},
         "motion": [], "regions": []}
json.dump(brief, open(out, "w"), indent=1)
print(layer, width, len(shapes), "shapes", len(lamps), "lamps")
