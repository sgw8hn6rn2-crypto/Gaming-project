from lib import overlay, outlined

PAL = {
    'o': ('#10301b', 'outline / eyes (deep forest green)'),
    'G': ('#3c9a4c', 'bandsman jacket, cap, tassel: main green'),
    'g': ('#22622f', 'green shade, short cape'),
    'X': ('#88d46c', 'green highlight'),
    'C': ('#f2e6bc', 'cream braid (frogging), collar'),
    'c': ('#c8b67e', 'braid shade'),
    'Y': ('#fbe58e', 'brass highlight'),
    'B': ('#e0a532', 'brass (trumpet, buttons, cap badge, buckle)'),
    'b': ('#8f5e18', 'brass shade, trumpet bore'),
    'S': ('#ecbb93', 'skin'),
    's': ('#bb7f5b', 'skin shade / mouth'),
    'K': ('#2c2333', 'hair (near-black, messy), brows, cap peak, boots'),
    'p': ('#4a3d57', 'trousers, boot highlight (muted plum-grey)'),
}

BODY = [
    "................................",
    "................................",
    "............GGGGGGg.............",
    "...........GXGGGGGGg............",
    "...........GXGGBGGGgg...........",
    "...........gggggggggg...........",
    "........KKKKKKKKgKKKK...........",
    "..........SSSSSSKKKKKK..........",
    "..........SKKSSKKKKKKK..........",
    ".........SSoSSSoSSKKKKK.........",
    "..........SoSSSoSSKKKKK.........",
    "..........SSSSSSSsKKKKKK........",
    "..........SSSSSSssKKKKK.........",
    "...........SSSSsKKKKK...........",
    ".............ss.KKKK............",
    "......GG...CCGGGGGgKgg..........",
    ".......GGXGCCGGGGGGggKgg........",
    "........XGGCCcBGGGgggggg........",
    "..........GGGGGGGGGggggg........",
    ".........GCCCcBGGGgggggg........",
    ".........GGGGGGGGGgggggg........",
    ".........GCCCcBGGGggggg.........",
    ".........GGGGGGGGGggggg.........",
    ".........GCCCcBGGGgggg..........",
    ".........GGGGGGGGGggg...........",
    ".........KKKKKBKKKKg............",
    ".........GGXGGGGGGGgg...........",
    ".........GGXGGGGGGgg............",
    "..........GXGGGGGgg.............",
    "..........pppppppppp............",
    "..........ppppp.pppp............",
    "...........pGpp.ppp.............",
    "...........pGpp.ppp.............",
    "...........pGpp.ppp.............",
    "...........pGpp.ppp.............",
    "...........pGpp.ppp.............",
    "...........pGpp.ppp.............",
    "...........KKKK.KKK.............",
    "...........KpKK.KKK.............",
    "...........KpKK.KKK.............",
    "...........KpKK.KKK.............",
    "...........KpKK.KKK.............",
    "...........KpKK.KKK.............",
    "..........KKpKK.KKK.............",
    ".........KKKKKK.KKKK............",
    ".........KKKKKK.KKKK............",
    "................................",
    "................................",
]

# Trumpet raised to the lips, bell toward the enemy, green cord tassel.
TRUMPET = [
    "Y...........",
    "BY...YYY....",
    "BBY..BBB....",
    "BBBYYYYYYYYb",
    "BBb..BBB....",
    "Bb..bBBBBb..",
    "b....SSS.G..",
    ".....SSS.G..",
    ".........G..",
    "........GXG.",
    "........GGG.",
]


def _build():
    t, x, y = outlined(TRUMPET, 1, 9)
    rows = overlay(BODY, t, x, y)
    return ["." * 32] + rows[:-1]


BATTLE = _build()

FIELD = [
    "................",
    "......GGGg......",
    ".....GXGBGg.....",
    ".....gggggg.....",
    "...KKKKKgKKK....",
    "....SSSSKKKK....",
    "...SoSSoSKKK....",
    "....SSSsKKK.....",
    ".....sSsKK......",
    "....CcGGGgg.....",
    "....GCcBGggg....",
    ".Y..GGGGGggg....",
    ".BYYYYSGGggg....",
    ".Bb.bbSKBKKg....",
    "....GCcBGgg.....",
    "....GXGGGgg.....",
    "....ppppp.......",
    "....pG.pp.......",
    "....pG.pp.......",
    "....KK.KK.......",
    "....Kp.KK.......",
    "...KKK.KK.......",
    "...KKK.KKK......",
    "................",
]
