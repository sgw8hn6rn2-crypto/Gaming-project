from lib import overlay, outlined

PAL = {
    'o': ('#2e0a15', 'outline / lashes / card dividers (deep crimson)'),
    'R': ('#c3203c', 'vest, tartan skirt base, boots, lips: main crimson'),
    'r': ('#7c1026', 'crimson shade, tartan dark lines, eyes'),
    'Q': ('#f05a6c', 'crimson highlight, vest lacing, tartan light lines'),
    'S': ('#fcefe8', 'skin (pale)'),
    's': ('#dcbfba', 'skin shade'),
    'N': ('#382c42', 'hair, brows, gloves, belt, tights (near-black)'),
    'k': ('#6f5c80', 'hair sheen, black-cloth highlight'),
    'n': ('#211a29', 'deep shade (hair nape, back leg), tartan crossings'),
    'W': ('#f4f3f8', 'shirt, cards, dice, bandages'),
    'w': ('#b9b6c9', 'white shade'),
    'Y': ('#e3b94f', 'gold: belt studs, earring, tartan thread'),
}

BODY = [
    "................................",
    "................................",
    "..............kNNNNk............",
    "............kNNNNNNNNk..........",
    "...........NNNNNNNNNNNN.........",
    "..........NNNNkNNNNNNNNN........",
    "..........NNkNNNNNNNNNNNN.......",
    ".........NNNNNNSSNNNNNNNN.......",
    ".........NNNNSSNNSNNNNNNNk......",
    ".........NSrSSSrSSNNNNnnnk......",
    ".........NSrSSSrSSNNNNnnnk......",
    ".........NSSSSSSrsYNNNnnnk......",
    "..........WwSSrrSsNNNNnnkk......",
    "...........SSSSSsNNNNNnnkk......",
    ".............ssNNNNNNNnkk.......",
    "...........WWRRRRRwNNNnnk.......",
    "..........WWRRQRRRrNNNNNk.......",
    ".........WWWRRQRRRrNNNNk........",
    ".........WwWRRQRRRrrNNNk........",
    "........wWwRRRQRRrrWWNk.........",
    "..........rRRQRRRrWWWw..........",
    "..........RRRQRRRrrWwwW.........",
    "..........RRRQRRRrr.wWWW........",
    "..........RRRQRRrr...WWw........",
    "..........NYNYNYNNNNNkN.........",
    "...........YQrQQQrQNk...........",
    "..........RQRrRRRrRQR...........",
    "..........rrrnrrrnrrrn..........",
    ".........rRQRrRRRrRQRr..........",
    ".........rRQRrRRRrRQRrR.........",
    "........RrRQRrRRRrRQRrR.........",
    "........rnrrrnrrrnrrrnrr........",
    ".......RRrRQRrRRRrRQRrRR........",
    ".......QQrQYQrQQQrQYQrQQ........",
    ".......RRrRQRrRRRrRQRrRR........",
    ".......NNNN.....nnnk............",
    "......NNNN......nnnk............",
    "......RRRR......RRRr............",
    "......RRRR......RRRr............",
    "......RRRr......RRRr............",
    "......RRRr......RRRr............",
    "......RRRr......RRRr............",
    "......RRRr......RRRr............",
    ".....RRRRr......RRRr............",
    "....RRRRRr.....RRRRr............",
    "....rrrrrr.....rrrrr............",
    "................................",
    "................................",
]

CARD = [
    "WWWWW",
    "WRRRW",
    "WRQRW",
    "WQRQW",
    "WRQRW",
    "WRRRW",
    "WWWWw",
]

HAND = [
    "kN",
    "NN",
    "N.",
]

DIE = [
    "WWWw",
    "WoWw",
    "WWow",
    "wwww",
]


def _build():
    rows = BODY
    for cx, cy in ((2, 16), (6, 15)):
        c, x, y = outlined(CARD, cx, cy)
        rows = overlay(rows, c, x, y)
    h, x, y = outlined(HAND, 7, 22)
    rows = overlay(rows, h, x, y)
    d, x, y = outlined(DIE, 25, 14)
    rows = overlay(rows, d, x, y)
    return ["." * 32] + rows[:-1]


BATTLE = _build()

FIELD = [
    "................",
    "......kNNk......",
    ".....NNNNNNk....",
    "....NNkNNNnnk...",
    "...NNNNSNNnnk...",
    "...SrSSrSNnnk...",
    "....SSSSrNnnk...",
    ".....SrSsNnnk...",
    "......ssNNnk....",
    "....WRRRRNNk....",
    ".WW.WRQRRrNk....",
    ".WRWWRQRRrWWk...",
    ".WRWNRQRrrWw....",
    ".WWW.YNYNNNw....",
    ".....RrRQr......",
    "....RRrRQrR.....",
    "....rnrrnrr.....",
    "...RRrRQrRRr....",
    "....NN...nn.....",
    "...RRR...RRr....",
    "...RRr...RRr....",
    "..RRRr..RRRr....",
    "..rrrr..rrrr....",
    "................",
]
