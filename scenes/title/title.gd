extends Control
## Title screen: placeholder title over a scrolling night sky.

const FIELD_SCENE := "res://scenes/field/field.tscn"
## Ignore input briefly so a held button from before does not pick an option.
const INPUT_GRACE := 0.5

var options := ["Start", "Quit"]
var cursor := 0
var _opened_at := 0
var _t := 0.0
var _stars: Array[Vector3] = []  # x, y, depth


func _ready() -> void:
	_opened_at = Time.get_ticks_msec()
	var t := Theme.new()
	t.default_font_size = 8
	theme = t
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 60:
		_stars.append(Vector3(rng.randf_range(0, 320), rng.randf_range(0, 120), rng.randf_range(0.2, 1.0)))


func accepts_input() -> bool:
	return Time.get_ticks_msec() - _opened_at >= INPUT_GRACE * 1000.0


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not accepts_input():
		return
	if event.is_action_pressed("ui_up"):
		cursor = wrapi(cursor - 1, 0, options.size())
	elif event.is_action_pressed("ui_down"):
		cursor = wrapi(cursor + 1, 0, options.size())
	elif event.is_action_pressed("action") or event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if options[cursor] == "Start":
			start_game()
		else:
			get_tree().quit()
		return
	else:
		return
	get_viewport().set_input_as_handled()


func start_game() -> void:
	GameState.rest()
	get_tree().change_scene_to_file(FIELD_SCENE)


func _draw() -> void:
	var font := get_theme_default_font()
	draw_rect(Rect2(0, 0, 320, 180), Color("#0b0b1a"))
	for s in _stars:
		var x := fposmod(s.x - _t * 6.0 * s.z, 320.0)
		var a := 0.4 + 0.6 * s.z
		draw_rect(Rect2(x, s.y, 1, 1), Color(1, 1, 1, a))
	# Moon and skyline silhouettes
	draw_circle(Vector2(250, 40), 14, Color("#e8e4c9"))
	draw_circle(Vector2(256, 36), 13, Color("#0b0b1a"))
	var x := 0.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	while x < 320:
		var w := rng.randf_range(14, 34)
		var h := rng.randf_range(20, 60)
		draw_rect(Rect2(x, 180 - h - 30, w, h), Color("#15152a"))
		x += w + 2
	draw_rect(Rect2(0, 150, 320, 30), Color("#101020"))
	draw_string(font, Vector2(0, 62), "UNTITLED RPG", HORIZONTAL_ALIGNMENT_CENTER, 320, 24, Color("#f2e6b8"))
	draw_string(font, Vector2(0, 76), "a 16-bit turn-based adventure", HORIZONTAL_ALIGNMENT_CENTER, 320, 8, Color(0.7, 0.7, 0.8))
	for i in options.size():
		var y := 108.0 + i * 14.0
		var col := Color.YELLOW if i == cursor else Color.WHITE
		if i == cursor:
			draw_string(font, Vector2(132, y), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
		draw_string(font, Vector2(142, y), options[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
