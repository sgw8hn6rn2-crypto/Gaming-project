extends Control
## Comic-style panel that plays over the battle before it starts.
##   first_strike: the party's front character bursts in, "FIRST STRIKE!"
##   ambush:       the enemy bursts in, "AMBUSH!"
##   battle:       a short plain card with the enemy's name.
##   chain_parry:  every parrying character lined up, "CHAIN PARRY!"

signal finished

const DURATION := 1.3
const PLAIN_DURATION := 0.8
const SLIDE_IN := 0.2
const FADE_OUT := 0.25

var kind := "battle"
var sprite_data: BattlerData
## For chain_parry: the characters shown side by side.
var sprites: Array = []
var title := ""
var _t := 0.0
var _playing := false


func play(play_kind: String, data: BattlerData, text: String) -> void:
	kind = play_kind
	sprite_data = data
	var art: Array = sprites.map(func(d: BattlerData) -> String: return d.sprite)
	if data:
		art.append(data.sprite)
	Content.warm_sprites(art)
	title = text
	_t = 0.0
	_playing = true
	show()
	queue_redraw()


func duration() -> float:
	return PLAIN_DURATION if kind == "battle" else DURATION


func _process(delta: float) -> void:
	if not _playing:
		return
	_t += delta
	queue_redraw()
	if _t >= duration():
		_playing = false
		hide()
		finished.emit()


func _draw() -> void:
	if not _playing:
		return
	var w := size.x
	var h := size.y
	var fade := clampf((duration() - _t) / FADE_OUT, 0.0, 1.0)
	var slide := ease(clampf(_t / SLIDE_IN, 0.0, 1.0), 0.3)
	var shake := Vector2.ZERO
	if _t < SLIDE_IN + 0.15:
		shake = Vector2(randf_range(-2, 2), randf_range(-2, 2))
	if kind == "chain_parry":
		_draw_chain(fade, slide, shake)
		return
	var ambush := kind == "ambush"
	var bg := Color("#3a0a12") if ambush else (Color("#0f2350") if kind == "first_strike" else Color("#101018"))
	draw_rect(Rect2(0, 0, w, h), Color(bg, fade))
	var center := Vector2(w / 2, h / 2)
	_draw_speed_lines(center, Color(1, 1, 1, 0.12 * fade))
	if kind == "battle":
		_outlined_text(Vector2(0, h / 2 + 4) + shake, title, 28, Color(1, 0.95, 0.8, fade), w)
		_outlined_text(Vector2(0, h / 2 + 22), "BATTLE START", 8, Color(0.8, 0.8, 0.9, fade), w)
		return
	# Tilted comic panel slides in from the side (left for ambush, right for first strike).
	var dir := -1.0 if ambush else 1.0
	var off := Vector2(dir * (1.0 - slide) * w, 0) + shake
	var panel := PackedVector2Array([
		Vector2(40, 40) + off, Vector2(w - 20, 24) + off,
		Vector2(w - 40, h - 40) + off, Vector2(20, h - 24) + off])
	draw_colored_polygon(panel, Color(Color("#ffe9a8") if not ambush else Color("#ffd0d0"), fade))
	_draw_halftone(off, Color(0, 0, 0, 0.12 * fade))
	var outline := panel.duplicate()
	outline.append(panel[0])
	draw_polyline(outline, Color(0, 0, 0, fade), 4.0)
	# The big sprite.
	if sprite_data:
		var big := Vector2(78, 110) if not ambush else Vector2(110, 124)
		var pos := Vector2(w * (0.30 if not ambush else 0.68), h * 0.55) - big / 2 + off
		var tex := Content.sprite_texture(sprite_data.sprite, "south")
		if tex:
			# Art scaled up by a whole number, bottom-centred in the sprite box.
			var k := floorf(minf(big.x * 1.6 / tex.get_width(), big.y * 1.4 / tex.get_height()))
			var ts := tex.get_size() * maxf(k, 1.0)
			var tpos := Vector2(pos.x + big.x / 2 - ts.x / 2, pos.y + big.y - ts.y + 10)
			draw_texture_rect(tex, Rect2(tpos + Vector2(5, 5), ts), false, Color(0, 0, 0, 0.45 * fade))
			draw_texture_rect(tex, Rect2(tpos, ts), false, Color(1, 1, 1, fade))
			_draw_shout(fade, off, ambush)
			return
		draw_rect(Rect2(pos + Vector2(5, 5), big), Color(0, 0, 0, 0.5 * fade))
		draw_rect(Rect2(pos, big), Color(sprite_data.color, fade))
		draw_rect(Rect2(pos, big), Color(0, 0, 0, fade), false, 3.0)
		if ambush:
			draw_rect(Rect2(pos + Vector2(big.x * 0.2, big.y * 0.2), Vector2(14, 10)), Color(Color("#ff2a2a"), fade))
			draw_rect(Rect2(pos + Vector2(big.x * 0.62, big.y * 0.2), Vector2(14, 10)), Color(Color("#ff2a2a"), fade))
		else:
			draw_rect(Rect2(pos + Vector2(big.x * 0.55, big.y * 0.18), Vector2(10, 10)), Color(1, 1, 1, fade))
	_draw_shout(fade, off, ambush)


## Big shouted text with a burst behind it.
func _draw_shout(fade: float, off: Vector2, ambush: bool) -> void:
	var text_x := size.x * (0.48 if not ambush else 0.05)
	var text_pos := Vector2(text_x, size.y * 0.42) + off
	_draw_burst(text_pos + Vector2(110, -10), Color(Color("#ff3b3b") if ambush else Color("#ffd400"), fade))
	_outlined_text(text_pos, title, 32, Color(1, 1, 1, fade), 240)


func _draw_chain(fade: float, slide: float, shake: Vector2) -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(0, 0, w, h), Color(Color("#0d3b3b"), fade))
	_draw_speed_lines(Vector2(w / 2, h / 2), Color(1, 1, 1, 0.12 * fade))
	var off := Vector2(0, (1.0 - slide) * -h) + shake
	var panel := PackedVector2Array([
		Vector2(24, 44) + off, Vector2(w - 24, 32) + off,
		Vector2(w - 36, h - 30) + off, Vector2(36, h - 42) + off])
	draw_colored_polygon(panel, Color(Color("#c8fff4"), fade))
	_draw_halftone(off, Color(0, 0, 0, 0.1 * fade))
	var outline := panel.duplicate()
	outline.append(panel[0])
	draw_polyline(outline, Color(0, 0, 0, fade), 4.0)
	# Characters pop in one after another, left to right.
	var n := sprites.size()
	var big := Vector2(56, 84)
	var gap := 22.0
	var total := n * big.x + maxf(n - 1, 0) * gap
	for i in n:
		var appear := clampf((_t - SLIDE_IN - i * 0.08) / 0.12, 0.0, 1.0)
		if appear <= 0.0:
			continue
		var d: BattlerData = sprites[i]
		var pos := Vector2((w - total) / 2 + i * (big.x + gap), h * 0.42) + Vector2(0, (1.0 - appear) * 20) + off
		draw_rect(Rect2(pos + Vector2(4, 4), big), Color(0, 0, 0, 0.5 * fade))
		var ctex := Content.sprite_texture(d.sprite, "south")
		if ctex:
			var cs := ctex.get_size() * 2.0
			draw_texture_rect(ctex, Rect2(pos + Vector2(big.x / 2 - cs.x / 2, big.y - cs.y + 6), cs), false, Color(1, 1, 1, fade))
			continue
		draw_rect(Rect2(pos, big), Color(d.color, fade))
		draw_rect(Rect2(pos, big), Color(0, 0, 0, fade), false, 3.0)
		draw_rect(Rect2(pos + Vector2(big.x * 0.55, big.y * 0.16), Vector2(8, 8)), Color(1, 1, 1, fade))
	_draw_burst(Vector2(w / 2, 78) + off, Color(Color("#00e0b0"), fade))
	var font := get_theme_default_font()
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2), Vector2(-2, -2), Vector2(2, 2), Vector2(-2, 2), Vector2(2, -2)]:
		draw_string(font, Vector2(0, 90) + off + o, title, HORIZONTAL_ALIGNMENT_CENTER, w, 32, Color(0, 0, 0, fade))
	draw_string(font, Vector2(0, 90) + off, title, HORIZONTAL_ALIGNMENT_CENTER, w, 32, Color(1, 1, 1, fade))


func _draw_speed_lines(center: Vector2, col: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for i in 40:
		var a := rng.randf() * TAU
		var r0 := rng.randf_range(60, 120)
		draw_line(center + Vector2.from_angle(a) * r0, center + Vector2.from_angle(a) * 400, col, rng.randf_range(1, 3))


func _draw_halftone(off: Vector2, col: Color) -> void:
	for y in range(40, int(size.y) - 30, 8):
		for x in range(30, int(size.x) - 30, 8):
			draw_circle(Vector2(x + (4 if (y / 8) % 2 == 0 else 0), y) + off, 1.5, col)


func _draw_burst(c: Vector2, col: Color) -> void:
	var pts := PackedVector2Array()
	for i in 24:
		var r := 70.0 if i % 2 == 0 else 46.0
		pts.append(c + Vector2.from_angle(i * TAU / 24) * Vector2(r * 1.6, r * 0.6))
	draw_colored_polygon(pts, col)


func _outlined_text(pos: Vector2, text: String, font_size: int, col: Color, width: float) -> void:
	var font := get_theme_default_font()
	var align := HORIZONTAL_ALIGNMENT_CENTER if kind == "battle" else HORIZONTAL_ALIGNMENT_LEFT
	for o in [Vector2(-2, 0), Vector2(2, 0), Vector2(0, -2), Vector2(0, 2), Vector2(-2, -2), Vector2(2, 2), Vector2(-2, 2), Vector2(2, -2)]:
		draw_string(font, pos + o, text, align, width, font_size, Color(0, 0, 0, col.a))
	draw_string(font, pos, text, align, width, font_size, col)
