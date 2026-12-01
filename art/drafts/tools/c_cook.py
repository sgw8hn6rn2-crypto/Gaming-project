from lib import overlay, outlined

PAL = {
    'o': ('#3d1f0e', 'outline / eyes / smile / pant checks (deep burnt umber)'),
    'O': ('#e8892a', 'apron, neckerchief, copper pan: main orange'),
    'q': ('#a9561a', 'orange shade, jacket buttons, apron band, clogs'),
    'Q': ('#ffc35e', 'orange highlight, pan rim'),
    'C': ('#fbf8f0', 'chef jacket and toque (white)'),
    'c': ('#cbbfae', 'white shade'),
    'S': ('#f3c39a', 'skin'),
    's': ('#cf8e66', 'skin shade'),
    'r': ('#ea7a6c', 'cheek blush'),
    'H': ('#8c3d22', 'hair (auburn), brows, ingredient bag'),
    'h': ('#58230f', 'hair shade, wooden handle, bag shade, checked pants'),
    'M': ('#c9cfd6', 'tinned pan interior'),
    'L': ('#7fb446', 'leek / herb greens in the bag'),
}

BODY = [
    "............cCCCCc..............",
    "..........cCCCCCCCCc............",
    ".........CCCCCCCCCCCc...........",
    ".........CCCcCCCCcCCc...........",
    "..........CCcCCCCcCc............",
    "...........CCCCCCCCc............",
    "..........CCCCCCCCCCcchh........",
    ".........HSSSSSSSSHHHHhh........",
    "........HSSHHSSHHSHHHHHh........",
    "........SSSoSSSoSSSSHHHh........",
    "........SSSoSSSoSSSSSHHh........",
    "........SSrrSSSrrSSSSHh.........",
    "........SSSSoSoSSSSSsh..........",
    ".........SSSSoSSSSSss...........",
    "..........sSSSSSSss.............",
    "...........OQOOOq...............",
    "..........CCOQOOCCCcc...........",
    ".........CCCCOOCCCCCccc.........",
    "........CCCCqCCCqCCCcccc........",
    "........CCCCCCCCCCCCcccc........",
    "........CCCCqCCCqCCCcccc........",
    "........cCCCCCCCCCCCcccc...L.L..",
    "........ccCSSCCCCCCCcccc..LLL...",
    ".......qqqqqqqqqqqqqqcccq..L....",
    ".......OOQOOOOOOOOOOqccqHHHHh...",
    ".......OOQOOqqqqqOOOqccqHHHHh...",
    ".......OOQOOqOOOqOOOqccqHHHHh...",
    "......OOOQOOqOOOqOOOqccqHHHHh...",
    "......OOOQOOqqqqqOOOqccqHHHHh...",
    "......OOOQOOOOOOOOOOqccqHHHh....",
    "......OOOOOOOOOOOOOOqcc.........",
    ".....OOOOOOOOOOOOOOOqcc.........",
    ".....OOOOOOOOOOOOOOOqqcc........",
    ".....OOOOOOOOOOOOOOOqqcc........",
    ".....qOOOOOOOOOOOOOOqqcc........",
    ".....qOOOOOOOOOOOOOqqqcc........",
    "......qqqqqqqqqqqqqqqqcc........",
    "..........hoh....hoh............",
    "..........oho....oho............",
    "..........hoh....hoh............",
    "..........oho....oho............",
    "..........hoh....hoh............",
    "..........oho....oho............",
    ".........qOqq....qOq............",
    "........qqqqq....qqqq...........",
    "........qqqqq....qqqq...........",
    "................................",
    "................................",
]

PAN = [
    "...QQQQQ.........",
    ".QQMMMMMQQ.......",
    "QMMMCCCMMMQ......",
    "QMMCCQCCMMQhhhSS.",
    ".QMMCCCMMQ...SSS.",
    "..qqqqqqq........",
]


def _build():
    rows = [r for r in BODY]
    p, x, y = outlined(PAN, 1, 20)
    rows = overlay(rows, p, x, y)
    return [ "." * 32 ] + rows[:-1]


BATTLE = _build()

FIELD = [
    "................",
    "......cCCc......",
    ".....CCCCCc.....",
    ".....CCcCCc.....",
    "....cCCCCCcc....",
    "...HSSSSSHHHh...",
    "...SoSSoSSHHh...",
    "...SrSSSrSHh....",
    "....SSoSSsh.....",
    ".....sOQs.......",
    "....CCOOCCcc....",
    "..QQQCqCCqCcc...",
    ".QMQMQhSCCCcHh..",
    "..qqqOOOOOOqHh..",
    "....OOOOOOOqHh..",
    "...OOOOOOOOq....",
    "...OOOOOOOqq....",
    "....qqqqqqqqq...",
    ".....ho..oh.....",
    ".....oh..ho.....",
    ".....ho..oh.....",
    "....qqq..qqq....",
    "....qOq..qOq....",
    "................",
]
