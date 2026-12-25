extends Control
## Field Equipment menu: choose the Swordsman's sword, or go unarmed.
## Up/down to move, action or accept to equip, cancel or menu to close.

signal closed

var cursor := 0
var _ids: Array[StringName] = []


## "" (unarmed) followed by every owned sword, in the game's sword order.
func entry_ids() -> Array[StringName]:
	var out: Array[StringName] = [&""]
	for id in Content.SWORD_IDS:
		if GameState.owned_swords.has(id):
			out.append(id)
	return out


func open() -> void:
	_ids = entry_ids()
	var s: Battler = GameState.swordsman()
	var current: StringName = s.weapon.id if s and s.weapon else &""
	cursor = maxi(_ids.find(current), 0)
	show()
	queue_redraw()


func choose(id: StringName) -> void:
	GameState.equip_sword(id)
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("ui_up"):
		cursor = wrapi(cursor - 1, 0, _ids.size())
	elif event.is_action_pressed("ui_down"):
		cursor = wrapi(cursor + 1, 0, _ids.size())
	elif event.is_action_pressed("action") or event.is_action_pressed("ui_accept"):
		choose(_ids[cursor])
	elif event.is_action_pressed("cancel") or event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		closed.emit()
		return
	else:
		return
	get_viewport().set_input_as_handled()
	queue_redraw()


func _draw() -> void:
	if _ids.is_empty():
		return
	var font := ThemeDB.fallback_font
	var box := Rect2(Vector2.ZERO, size)
	draw_rect(box, Color(0.06, 0.06, 0.1, 0.94))
	draw_rect(box, Color(0.6, 0.6, 0.7), false, 1.0)
	var s: Battler = GameState.swordsman()
	var equipped: StringName = s.weapon.id if s and s.weapon else &""
	var name := s.data.display_name if s else "Swordsman"
	draw_string(font, Vector2(10, 16), "EQUIPMENT  -  %s" % name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#f2e6b8"))
	for i in _ids.size():
		var id := _ids[i]
		var y := 34.0 + i * 13.0
		var label := "Unarmed (fists)" if id == &"" else Content.sword(id).display_name
		var col := Color.YELLOW if i == cursor else Color.WHITE
		if i == cursor:
			draw_string(font, Vector2(8, y), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
		draw_string(font, Vector2(18, y), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, col)
		if id == equipped:
			draw_string(font, Vector2(120, y), "[E]", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color("#69f0ae"))
	# Details of the highlighted entry.
	var sel := _ids[cursor]
	var detail_x := 160.0
	if sel == &"":
		draw_string(font, Vector2(detail_x, 40), "Fists: -4 attack.", HORIZONTAL_ALIGNMENT_LEFT, size.x - detail_x - 8, 8, Color.WHITE)
		draw_string(font, Vector2(detail_x, 54), "Sword skills cannot be used.", HORIZONTAL_ALIGNMENT_LEFT, size.x - detail_x - 8, 8, Color(0.8, 0.8, 0.85))
	else:
		var w := Content.sword(sel)
		var tex := SwordArt.texture(sel, true)
		draw_texture_rect(tex, Rect2(Vector2(detail_x, 22), tex.get_size() * 2), false)
		draw_string(font, Vector2(detail_x + 88, 40), w.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(w.color.lightened(0.2)))
		draw_string(font, Vector2(detail_x + 88, 54), "Attack +%d" % w.atk_bonus, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
		draw_multiline_string(font, Vector2(detail_x, 112), w.description, HORIZONTAL_ALIGNMENT_LEFT, size.x - detail_x - 8, 8, -1, Color(0.85, 0.85, 0.9))
	draw_string(font, Vector2(10, size.y - 8), "Z equip   X / Enter close", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1, 1, 1, 0.5))
