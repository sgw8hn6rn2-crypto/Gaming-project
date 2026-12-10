# Field backgrounds (made with pixelcore)

`art/backgrounds/night_{sky,far,mid}.png` are the field's parallax layers, rendered with the
[pixelcore](https://github.com/xikhar/pixelcore) 0.2.0 engine (MIT). pixelcore is not part of this
project. These scripts rebuild the layers with it.

| Layer | Width | Scroll factor | How |
|---|---|---|---|
| night_sky | 480 | 0.0 (fixed) | `make_brief.py sky 480`, rendered whole |
| night_far | 768 | 0.2 | `make_brief.py far 768`, sky cut away with `cutout.py` |
| night_mid | 1200 | 0.5 | `make_brief.py mid 1200`, split by `chunk_brief.py ... 3` into 400 px chunks, stitched, then `cutout.py` |

- **Width:** each layer must be at least `480 + (level width - 480) * factor` wide. `tests/unit/test_field.gd` checks it.
- **Steps for one layer:**
  1. `new-project.mjs <dir> --kind still --size WxH`.
  2. Write the brief with `make_brief.py`, then run `refkit.mjs plan --brief brief.json --out plan.json`.
  3. Run `shot.mjs "index.html?forms=1" --view final,depth --t 0`.
  4. Run `cutout.py final.png final_depth.png out.png`. It keeps every pixel whose depth is not the sky's.
- **Why the near layer is split:** at 1200 px wide with lamps, software WebGL never finished rendering. Chunks of 400 px with a few lamps each render in about 25 s.
- **Sky bottom rows:** the sky render leaves its bottom rows unpainted. They were filled with the darkest sky colour.
