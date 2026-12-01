from lib import overlay, outlined

PAL = {
    'o': ('#3d1f0e', 'outline / eyes / smile (deep burnt umber)'),
    'O': ('#e8892a', 'blouse, skirt, kerchief, copper pan: main orange'),
    'q': ('#a9561a', 'orange shade'),
    'Q': ('#ffc35e', 'orange highlight, pan rim'),
    'C': ('#f7ecd3', 'apron (cream)'),
    'c': ('#cdb48e', 'apron shade, burlap bag'),
    'S': ('#f3c39a', 'skin'),
    's': ('#cf8e66', 'skin shade'),
    'r': ('#ea7a6c', 'cheek blush'),
    'H': ('#8c3d22', 'hair (auburn)'),
    'h': ('#58230f', 'hair shade, wooden handle, shoes'),
    'M': ('#c9cfd6', 'tinned pan interior'),
    'L': ('#7fb446', 'leek / herb greens in the bag'),
}

BODY = [
    "................................",
    "................................",
    "....................hHHh........",
    ".............QQOOO.hHHHHh.......",
    "...........QQOOOOOOOhHHHh.......",
    "..........QOOOOOOOOOOqHHh.......",
    ".........OOOOOOOOOOOqqHhh.......",
    ".........HHHSSSHHHHHHHhh........",
    "........HSSSSSSSSSHHHHHh........",
    "........SSSoSSSSoSSSHHHh........",
    "........SSSoSSSSoSSSSHHh........",
    "........SrrSSSSSrrSSSHh.........",
    "........SSSSoSoSSSSSsh..........",
    ".........SSSSoSSSSSss...........",
    "..........sSSSSSSss.............",
    "............sssss...............",
    "..........OOQOOOOOOqq...........",
    ".........OOQCCCCCCCOqqq.........",
    "........OOOQCCCCCCCOqqqq........",
    "........OOOCCCCCCCCCOqqq........",
    "........OOOCCCCCCCCCOqqq........",
    "........qOOOOCCCCCCCcqqq...L.L..",
    "........qqOSSCCCCCCCcqqqq.LLL...",
    ".......qCCCCCCCCCCCCcqqqq..L....",
    ".......OCCCCCCCCCCCCcccqccccc...",
    ".......OCCCcccccCCCCcccqccccc...",
    ".......OCCCcCCCcCCCCcccqccccc...",
    "......OOCCCcCCCcCCCCcccqccccc...",
    "......OOCCCcccccCCCCcccqccccc...",
    "......OOCCCCCCCCCCCcccqqcccc....",
    "......OOOCCCCCCCCCCcccqq........",
    ".....OOOOCCCCCCCCCccccqqq.......",
    ".....OOOOCCCCCCCCCcccqqqq.......",
    ".....OOOOCCCCCCCCCcccqqqq.......",
    ".....qOOOOCCCCCCCcccqqqqq.......",
    ".....OOOOOOOOOOOOOOOqqqqq.......",
    ".....OOOOOOOOOOOOOOqqqqqq.......",
    "......qqqqqqqqqqqqqqqqqq........",
    "..........SSs....SSs............",
    "..........SSs....SSs............",
    "..........SSs....SSs............",
    "..........SSs....SSs............",
    "..........SSs....SSs............",
    ".........hhhh....hhh............",
    "........hhhhh....hhhh...........",
    "........hhhhh....hhhh...........",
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
    "..........hHh...",
    ".....QOOOOhHHh..",
    "....QOOOOOOqHh..",
    "....OOOOOOqqh...",
    "...HSSSSSHHHh...",
    "...SoSSoSSHHh...",
    "...SrSSSrSHh....",
    "....SSoSSsh.....",
    ".....sssss......",
    "....OOCCCCOqq...",
    "..QQQOCCCCCOqq..",
    ".QMQMQhSCCCcqqc.",
    "..qqqOCCCCCcqcc.",
    "....OOCCCCCcqcc.",
    "...OOOCCCCCcqq..",
    "...OOOOCCCcqqq..",
    "...OOOOOOOqqqq..",
    "....qqqqqqqqq...",
    ".....SS..Ss.....",
    ".....SS..Ss.....",
    "....hhh..hhh....",
    "....hhh..hhh....",
    "................",
]
