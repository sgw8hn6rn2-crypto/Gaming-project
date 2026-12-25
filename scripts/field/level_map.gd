class_name LevelMap
extends RefCounted
## The field level as an ASCII map. One character per 16x16 tile.
##   #  solid      .  empty      P  player start   S  save point
##   E  enemy      B  boss door      C  chest
## The bottom row must be solid across the whole width (no falling deaths).

const TILE := 16
const ROWS := [
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#......................................................................................................................#",
	"#.................................................#####.......................................E.C......................#",
	"#..................................E....C...........................E.......................#####......................#",
	"#...................########################................################...........................................#",
	"#..P..S...C...##################################............####################....................####...........B...#",
	"####################################################################################....################################",
	"########################################################################################################################",
]

var rows: PackedStringArray


func _init(map_rows: PackedStringArray = PackedStringArray(ROWS)) -> void:
	rows = map_rows


func cols() -> int:
	return rows[0].length() if rows.size() > 0 else 0


func width_px() -> int:
	return cols() * TILE


func height_px() -> int:
	return rows.size() * TILE


func is_solid(cx: int, cy: int) -> bool:
	if cy < 0 or cy >= rows.size() or cx < 0 or cx >= cols():
		return false
	return rows[cy][cx] == "#"


## Feet positions (bottom-center of the tile, in pixels) of every ch, in
## reading order: top row first, left to right.
func spawns(ch: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	for cy in rows.size():
		for cx in cols():
			if rows[cy][cx] == ch:
				out.append(Vector2(cx * TILE + TILE / 2.0, (cy + 1) * TILE))
	return out


## Ids for each E spawn, matching spawns("E") order: e0, e1, ...
func enemy_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for i in spawns("E").size():
		out.append(StringName("e%d" % i))
	return out


## Ids for each C spawn, matching spawns("C") order: c0, c1, ...
func chest_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for i in spawns("C").size():
		out.append(StringName("c%d" % i))
	return out


## Top row of the solid stack that rises from the bottom of column cx.
func ground_top(cx: int) -> int:
	var cy := rows.size() - 1
	while cy > 0 and is_solid(cx, cy - 1):
		cy -= 1
	return cy


## Solid tiles merged into horizontal runs, one Rect2 per run, for collision.
func solid_runs() -> Array[Rect2]:
	var out: Array[Rect2] = []
	for cy in rows.size():
		var start := -1
		for cx in cols() + 1:
			var solid := cx < cols() and is_solid(cx, cy)
			if solid and start < 0:
				start = cx
			elif not solid and start >= 0:
				out.append(Rect2(start * TILE, cy * TILE, (cx - start) * TILE, TILE))
				start = -1
	return out
