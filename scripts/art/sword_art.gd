class_name SwordArt
extends RefCounted
## Pixel-art swords drawn in code, held in the Swordsman's right hand.
## Each sword has its own length, width, curve, guard and colours.

const SIZE := 40
## Where the grip sits inside the sword image.
const GRIP := Vector2i(20, 8)
## Per three-quarter view of the 48x48 Swordsman sprite (measured from the
## art): where his right hand is, which way the blade points, and whether the
## sword is behind his body (his right hand is the far one when facing right).
## The south-east view is the south-west one mirrored, so its grip mirrors too
## (x' = 47 - x) and the blade points right.
const VIEWS := {
	"south-west": { "hand": Vector2(20, 26), "blade_left": true, "behind": false },
	"south-east": { "hand": Vector2(27, 26), "blade_left": false, "behind": false },
}

# id: [length, width, curve, guard half-width, blade, edge, guard, grip]
const SPECS := {
	&"longsword": [16, 2, 0.0, 3, "#b9c3d0", "#eef3f9", "#9a7a3a", "#5a3a22"],
	&"sabre": [15, 2, 0.9, 2, "#c4ccd6", "#f2f5f9", "#e0b84a", "#6a2a2a"],
	&"greatsword": [22, 4, 0.0, 5, "#8a96a4", "#c9d1db", "#5a4a3a", "#3a2a1a"],
	&"rapier": [21, 1, 0.0, 3, "#dde3ea", "#ffffff", "#c0c4d8", "#3a3a5a"],
	&"wardens_edge": [18, 3, 0.15, 4, "#34343e", "#ff4a4a", "#2a1a1a", "#1a1010"],
}

static var _cache: Dictionary = {}


static func hand_offset(view: String) -> Vector2:
	return VIEWS[view]["hand"]


static func blade_left(view: String) -> bool:
	return VIEWS[view]["blade_left"]


static func behind_body(view: String) -> bool:
	return VIEWS[view]["behind"]


## Top-left of the sword image relative to the sprite's top-left. The image
## is mirrored for a right-pointing blade, which moves the grip to x = SIZE-1-x.
static func draw_offset(view: String) -> Vector2:
	var grip := Vector2(GRIP)
	if not blade_left(view):
		grip.x = SIZE - 1 - GRIP.x
	return hand_offset(view) - grip


## Draws the sword for a sprite drawn at sprite_pos in the given view.
## angle swings it around his hand (Anim.swing_angle); mirrored for the
## right-facing view so a swing always cuts toward where he faces.
static func draw_in_hand(ci: CanvasItem, id: StringName, view: String, sprite_pos: Vector2, modulate := Color.WHITE, angle := 0.0) -> void:
	var tex := texture(id, blade_left(view))
	if tex == null:
		return
	if is_zero_approx(angle):
		ci.draw_texture(tex, (sprite_pos + draw_offset(view)).round(), modulate)
		return
	var hand := (sprite_pos + hand_offset(view)).round()
	var signed := -angle if blade_left(view) else angle
	ci.draw_set_transform(hand, signed, Vector2.ONE)
	ci.draw_texture(tex, draw_offset(view) - hand_offset(view), modulate)
	ci.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Builds every sword now (call during scene setup, never first inside _draw).
static func warm() -> void:
	for id in SPECS:
		texture(id, true)
		texture(id, false)


static func texture(id: StringName, facing_left: bool) -> Texture2D:
	var key := "%s_%s" % [id, facing_left]
	if _cache.has(key):
		return _cache[key]
	if not SPECS.has(id):
		return null
	var img := _build(SPECS[id])
	if not facing_left:
		img.flip_x()
	var tex := ImageTexture.create_from_image(img)
	_cache[key] = tex
	return tex


## Draws a left-facing sword: blade points down and forward (down-left) from
## the grip, the handle and pommel point back up-right.
static func _build(spec: Array) -> Image:
	var length: int = spec[0]
	var width: int = spec[1]
	var curve: float = spec[2]
	var guard: int = spec[3]
	var blade := Color(spec[4])
	var edge := Color(spec[5])
	var guard_col := Color(spec[6])
	var grip_col := Color(spec[7])
	var outline := Color("#14141c")
	var img := Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var g := Vector2(GRIP)
	var dir := Vector2(-0.55, 0.83).normalized()
	var side := Vector2(-dir.y, dir.x)  # perpendicular
	var cells := {}  # Vector2i -> Color
	# Blade: from the guard toward the tip, bending forward for curved swords.
	# Half-pixel steps so diagonal blades have no gaps.
	for step in range(2, length * 2 + 1):
		var i := step / 2.0
		var t := i / length
		var p := g + dir * i + side * (curve * t * t * length * 0.35)
		var w := width
		if i > length - 2:
			w = maxi(width - int(i - (length - 2)), 1)  # taper to a point
		for k2 in range(0, w * 2 - 1):
			var k := k2 / 2.0
			var q := p + side * (k - (w - 1) / 2.0)
			var cell := Vector2i(roundi(q.x), roundi(q.y))
			if k == 0:
				cells[cell] = edge
			elif not cells.has(cell) or cells[cell] != edge:
				cells[cell] = blade
	# Guard: across the blade at the grip.
	for k in range(-guard, guard + 1):
		var q := g + side * k
		cells[Vector2i(roundi(q.x), roundi(q.y))] = guard_col
	# Handle and pommel, behind the guard.
	for i in range(1, 4):
		var q := g - dir * i
		cells[Vector2i(roundi(q.x), roundi(q.y))] = grip_col
	var pom := g - dir * 4
	cells[Vector2i(roundi(pom.x), roundi(pom.y))] = guard_col
	# Dark outline around every filled cell, then the cells on top.
	for c in cells:
		for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var n: Vector2i = c + o
			if not cells.has(n) and _inside(n):
				img.set_pixelv(n, outline)
	for c in cells:
		if _inside(c):
			img.set_pixelv(c, cells[c])
	return img


static func _inside(p: Vector2i) -> bool:
	return p.x >= 0 and p.y >= 0 and p.x < SIZE and p.y < SIZE
