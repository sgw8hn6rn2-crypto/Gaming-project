from lib import overlay, outlined

PAL = {
    'o': ('#24132f', 'outline / eyes (deep plum)'),
    'V': ('#6b3b98', 'tabard and shield field, main purple'),
    'v': ('#442361', 'purple shade'),
    'U': ('#9c6ccb', 'purple highlight'),
    'B': ('#bf8a3e', 'bronze armor and half-helm'),
    'b': ('#7c5424', 'bronze shade'),
    'Y': ('#eec67c', 'bronze highlight, shield rim, helm brow guard'),
    'S': ('#e0aa80', 'skin (sun-tanned)'),
    's': ('#ae7450', 'skin shade / mouth'),
    'H': ('#4a3426', 'hair (short, dark brown, under the helm)'),
    'h': ('#2c1d15', 'hair shade / brows'),
    'M': ('#d4d8e0', 'lance head steel'),
    'm': ('#858d9e', 'steel shade'),
}

BODY = [
    "................................",
    "................................",
    "................................",
    "..............YYBB..............",
    "............YYBBBBBb............",
    "...........YBBBBBBBBb...........",
    "...........BBBBBBBBbbb..........",
    "..........bbbbbbbbbbbb..........",
    "..........SSSSSSHHHhh...........",
    ".........SSoSSoSHhSh............",
    "..........SoSSoSSSs.............",
    "..........SSSSSSSs..............",
    "...........SSsSSs...............",
    "............SSSs................",
    "............sss.................",
    ".........YYBBbVVVVVBBb..........",
    "........YBBBBbVUVVVvBBBb........",
    "........BBBBBbVUVVVvBBBb........",
    "........bbbbbVVUVVVvbbbb........",
    ".........BBbVVVUVVVVvBBb........",
    ".........BBbVVVUVVVvvBBb........",
    ".........BBbVVVUVVVvvBBb........",
    ".........BbbVVVUVVVvvbBb........",
    ".........bbbVVVUVVVvvbbb........",
    ".........SSbVVVUVVVvvbb.........",
    "..........bbBYBBBBBBbb..........",
    "...........VVVUVVVVvvv..........",
    "...........VVVUVVVVvvv..........",
    "...........VVVUVVVVvvv..........",
    "..........BBVVUVVVvvbb..........",
    "..........BBBbUVVVvbbb..........",
    "..........BBBb.vvv.bbb..........",
    "..........VVVVv..VVvvv..........",
    "..........VVVVv..VVvvv..........",
    "..........VVVVv..VVvvv..........",
    "..........YYBBb..YBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    "..........BBBBb..BBBbb..........",
    ".........BBBBBb..BBBbb..........",
    "........BBBBBBb..BBBBbb.........",
    "........bbbbbbb..bbbbbb.........",
    "................................",
    "................................",
]

SHIELD = [
    ".YYYYYYYYYY.",
    "YYBBBBBBBBBb",
    "YBVVVVVVVVvb",
    "YBVUUUVVVVvb",
    "YBVUVVVVVvvb",
    "YBVUVVYVVvvb",
    "YBVUVYBYVvvb",
    "YBVVYBBBYvvb",
    "YBVYBBYBBYvb",
    "YBVVYBBBYvvb",
    "YBVVVYBYVvvb",
    "YBVVVVYVVvvb",
    "YBVVVVVVVvvb",
    "YBVUVVVVVvvb",
    "YBVUVVVVvvvb",
    "YBVVVVVVvvvb",
    "YBVVVVVVvvvb",
    "YBVVVVVVvvbb",
    ".YBVVVVVvvb.",
    ".YBVVVVvvvb.",
    "..YBVVVvvb..",
    "..YBBVvvbb..",
    "...YBBbbb...",
    "....bbbb....",
]

LANCE = ["..MM..", ".MMMm.", ".MMMm.", "MMMMmm", ".MMmm.", ".MMmm.", "..Mm..", ".YBb."] + \
    ["..Bb.."] * 9 + \
    ["..YB..", ".YBBb.", ".YBBb.", "YYBBbb", "bbbbbb", "..Bb..",
     ".SSSS.", ".SSSs."] + ["..Bb.."] * 19 + ["..bb.."]


def _build():
    rows = BODY
    l, x, y = outlined(LANCE, 21, 1)
    rows = overlay(rows, l, x, y)
    sh, x, y = outlined(SHIELD, 3, 17)
    rows = overlay(rows, sh, x, y)
    return ["." * 32] + rows[:-1]


BATTLE = _build()

FIELD = [
    "................",
    "............MM..",
    "...........MMmm.",
    "......YBBb..Mm..",
    ".....YBBBBb.Bb..",
    ".....bYYYBb.Bb..",
    "....SoSoShh.Bb..",
    ".....SSSs...Bb..",
    ".....sSs....Bb..",
    "..YYYYVVVBBSSS..",
    ".YBVVBUVVvBSSS..",
    ".YBVYVBVVvBbBb..",
    ".YBYBYBVVvbbBb..",
    ".YBVYVBbbbbbBb..",
    ".YBVVVBVVvv.Bb..",
    "..YBVBVvvvv.Bb..",
    "..YBBBvv.vv.Bb..",
    "...bbVVv.Vv.Bb..",
    ".....BB.BBb.Bb..",
    ".....BB.BBb.Bb..",
    ".....BB.BBb.Bb..",
    "....BBB.BBb.Bb..",
    "....bbb.bbb.bb..",
    "................",
]
