from lib import overlay, outlined

PAL = {
    'o': ('#160c1e', 'outline / eyes (near-black plum)'),
    'V': ('#6b3b98', 'tabard, shield face, lance stripes: purple accent'),
    'v': ('#442361', 'purple shade'),
    'U': ('#9c6ccb', 'purple highlight'),
    'K': ('#3c3c4c', 'black plate armor'),
    'k': ('#25252f', 'black plate shade, lance grip'),
    'W': ('#f0f1f5', 'white trim, shield rim, lance stripes'),
    'w': ('#a6aabb', 'white trim shade'),
    'S': ('#e8b890', 'skin'),
    's': ('#b77c58', 'skin shade / mouth'),
    'H': ('#ecc85e', 'hair (short, blond)'),
    'h': ('#ae8630', 'hair shade / brows'),
    'M': ('#d4d8e0', 'lance point steel'),
    'm': ('#858d9e', 'steel shade'),
}

BODY = [
    "................................",
    "................................",
    "................................",
    "..............hHHh..............",
    "............hHHHHHHh............",
    "...........HHHHHHHHHh...........",
    "..........HHHHHHHHHHhh..........",
    "..........HSHHSSHHHHhh..........",
    "..........ShhSShhSHHhh..........",
    ".........SSoSSSoSSHhh...........",
    "..........SoSSSoSSsHh...........",
    "..........SSSSSSSsh.............",
    "...........SSsSSs...............",
    "............SSSs................",
    "............sss.................",
    ".........WWKKkVVVVVWWw..........",
    "........WKKKKkVUVVVvKKKk........",
    "........KKKKKkVUVVVvKKKk........",
    "........wwwwwVVUVVVvwwww........",
    ".........KKkVVVUVVVVvKKk........",
    ".........KKkVVVUVVVvvKKk........",
    ".........KKkVVVUVVVvvKKk........",
    ".........KkkVVVUVVVvvkKk........",
    ".........kkkVVVUVVVvvkkk........",
    ".........SSkVVVUVVVvvkk.........",
    "..........kkKWKKKKKKkk..........",
    "...........VVVUVVVVvvv..........",
    "...........VVVUVVVVvvv..........",
    "...........VVVUVVVVvvv..........",
    "..........KKVVUVVVvvkk..........",
    "..........KKKkUVVVvkkk..........",
    "..........WWWw.vvv.www..........",
    "..........VVVVv..VVvvv..........",
    "..........VVVVv..VVvvv..........",
    "..........VVVVv..VVvvv..........",
    "..........WWKKk..WKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    "..........wKKKk..wKKkk..........",
    ".........KKKKKk..KKKkk..........",
    "........KKKKKKk..KKKKkk.........",
    "........kkkkkkk..kkkkkk.........",
    "................................",
    "................................",
]

SHIELD = [
    ".WWWWWWWWWW.",
    "WWwwwwwwwwwk",
    "WwVVVVVVVVvk",
    "WwVUUUVVVVvk",
    "WwVUVVVVVvvk",
    "WwVUVVWVVvvk",
    "WwVUVWwWVvvk",
    "WwVVWwwwWvvk",
    "WwVWwwWwwWvk",
    "WwVVWwwwWvvk",
    "WwVVVWwWVvvk",
    "WwVVVVWVVvvk",
    "WwVVVVVVVvvk",
    "WwVUVVVVVvvk",
    "WwVUVVVVvvvk",
    "WwVVVVVVvvvk",
    "WwVVVVVVvvvk",
    "WwVVVVVVvvkk",
    ".WwVVVVVvvk.",
    ".WwVVVVvvvk.",
    "..WwVVVvvk..",
    "..WwwVvvkk..",
    "...Wwwkkk...",
    "....kkkk....",
]


def _lance():
    """Jousting lance, held upright: a striped cone tapering to a steel point,
    a round vamplate (hand guard), a gauntleted hand and a short grip."""
    rows = []
    n = 20
    for r in range(n):
        w = 1 + round(r * 5 / (n - 1))
        x0 = round(3.5 - w / 2)
        row = ['.'] * 8
        for x in range(x0, x0 + w):
            if r < 3:
                c = 'M' if x == x0 else 'm'
            else:
                c = 'W' if ((x + r) // 2) % 2 == 0 else 'V'
                if x == x0 + w - 1 and w > 2:
                    c = {'W': 'w', 'V': 'v'}[c]
            row[x] = c
        rows.append(''.join(row))
    rows += [".WWWWWw.", "WWWWWWww", ".kkkkkk.", "..KWKK..", "..KKKk.."]
    rows += ["...kk..."] * 7 + ["...ww..."]
    return rows


LANCE = _lance()


def _build():
    rows = BODY
    l, x, y = outlined(LANCE, 20, 1)
    rows = overlay(rows, l, x, y)
    sh, x, y = outlined(SHIELD, 3, 17)
    rows = overlay(rows, sh, x, y)
    return ["." * 32] + rows[:-1]


BATTLE = _build()

FIELD = [
    "................",
    ".............M..",
    ".............M..",
    "......hHHh..WV..",
    ".....HHHHHh.VW..",
    ".....HSHHHh.WVW.",
    "....SoSSoSh.VWV.",
    ".....SSSs...WVW.",
    ".....sSs..wWWWw.",
    "..WWWWVVVKKKKK..",
    ".WKVVKUVVvKKWK..",
    ".WKVWVKVVvKkkk..",
    ".WKWKWKVVvkkkk..",
    ".WKVWVKkkkkkkk..",
    ".WKVVVKVVvv.kk..",
    "..WKVKVvvvv.kk..",
    "..WKKKvv.vv.kk..",
    "...kkVVv.Vv.kk..",
    ".....wK.wKk.kk..",
    ".....wK.wKk.kk..",
    ".....wK.wKk.kk..",
    "....wKK.wKk.kk..",
    "....kkk.kkk.ww..",
    "................",
]
