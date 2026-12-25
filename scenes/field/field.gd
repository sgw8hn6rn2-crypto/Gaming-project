extends Node2D
## Side-scrolling field: builds the level from LevelMap, spawns the player and
## enemies, follows the player with the camera and starts battles.

const BATTLE_SCENE := "res://scenes/battle/battle.tscn"
const PLAYER_SCRIPT := "res://scenes/field/player.gd"
const ENEMY_SCRIPT := "res://scenes/field/field_enemy.gd"
const INTERACT_X := 16.0
const INTERACT_Y := 10.0
const MESSAGE_TIME := 2.5
## Background layers, back to front. factor: how fast each scrolls with the
## camera (0 = fixed sky, 1 = with the ground). Made with pixelcore (lit,
## layered night city); each is at least Screen.W + (level width - Screen.W) *
## factor wide so it never runs out.
const BACKGROUND_LAYERS := [
	{ "path": "res://art/backgrounds/night_sky.png", "factor": 0.0 },
	{ "path": "res://art/backgrounds/night_far.png", "factor": 0.2 },
	{ "path": "res://art/backgrounds/night_mid.png", "factor": 0.5 },
]

## Sword in each chest, in map reading order (top row first): c0 is on the
## Shade's floating platform, c1 on the raised section, c2 near the start.
const CHEST_SWORDS: Array[StringName] = [&"rapier", &"greatsword", &"sabre"]

## Tests turn this off to check encounter setup without leaving the scene.
var change_scene_enabled := true

var map := LevelMap.new()
var player: CharacterBody2D
var enemies: Dictionary = {}  # StringName -> enemy node
var camera: Camera2D

var _encounter_started := false
var _message: Label
var _message_t := 0.0
var _t := 0.0
var _font: Font
var equip_menu
var _bg_textures: Array[Texture2D] = []  # loaded in _ready (never first inside _draw)


func _ready() -> void:
	_font = ThemeDB.fallback_font
	for layer in BACKGROUND_LAYERS:
		_bg_textures.append(load(layer["path"]))
	var art: Array = GameState.get_party().all_members().map(func(m: Battler) -> String: return m.data.sprite)
	art.append(Content.shade().sprite)
	Content.warm_sprites(art)
	SwordArt.warm()
	_build_collision()
	_spawn_player()
	_spawn_enemies()
	camera = Camera2D.new()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = map.width_px()
	camera.limit_bottom = map.height_px()
	add_child(camera)
	camera.position = player.position
	camera.make_current()
	_build_hud()
	if GameState.has_meta("field_message"):
		show_message(GameState.get_meta("field_message"))
		GameState.remove_meta("field_message")


func _build_collision() -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	for r in map.solid_runs():
		var shape := RectangleShape2D.new()
		shape.size = r.size
		var cs := CollisionShape2D.new()
		cs.shape = shape
		cs.position = r.get_center()
		body.add_child(cs)
	add_child(body)


func _spawn_player() -> void:
	player = CharacterBody2D.new()
	player.set_script(load(PLAYER_SCRIPT))
	player.color = GameState.field_leader().data.color
	player.sprite = GameState.field_leader().data.sprite
	player.weapon = GameState.field_leader().weapon
	var at: Vector2 = GameState.player_position
	player.position = map.spawns("S")[0] if at == Vector2.INF else at
	add_child(player)


func _spawn_enemies() -> void:
	var spots := map.spawns("E")
	var ids := map.enemy_ids()
	for i in spots.size():
		if GameState.is_defeated(ids[i]):
			continue
		var e := CharacterBody2D.new()
		e.set_script(load(ENEMY_SCRIPT))
		e.enemy_id = ids[i]
		e.field = self
		e.home_x = spots[i].x
		e.sprite = Content.shade().sprite
		e.position = spots[i]
		add_child(e)
		enemies[ids[i]] = e


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_message = Label.new()
	_message.add_theme_font_size_override("font_size", 8)
	_message.position = Vector2(0, 8)
	_message.size = Vector2(Screen.W, 12)
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(_message)
	var help := Label.new()
	help.add_theme_font_size_override("font_size", 8)
	help.text = "Arrows move   Z jump   X strike   Up use   C switch   Enter equipment"
	help.modulate = Color(1, 1, 1, 0.5)
	help.position = Vector2(4, Screen.H - 12)
	layer.add_child(help)
	equip_menu = Control.new()
	equip_menu.set_script(load("res://scenes/field/equip_menu.gd"))
	equip_menu.position = Vector2(60, 40)
	equip_menu.size = Vector2(360, 180)
	equip_menu.hide()
	equip_menu.closed.connect(close_equip_menu)
	layer.add_child(equip_menu)


func show_message(text: String) -> void:
	if _message:
		_message.text = text
	_message_t = MESSAGE_TIME


# --- Encounters and interactions -------------------------------------------

## Only the first call acts, so a strike and a touch in the same frame start
## one battle.
## struck_first: the player's strike hit the enemy (party advantage).
## Otherwise the enemy touched the player (enemy advantage).
func begin_encounter(enemy_id: StringName, struck_first: bool) -> void:
	if _encounter_started:
		return
	_encounter_started = true
	var adv := BattleController.Advantage.PARTY if struck_first else BattleController.Advantage.ENEMY
	GameState.start_encounter(Content.encounter(&"shade"), enemy_id, adv, player.position)
	_go(BATTLE_SCENE)


func enter_boss_door() -> void:
	if _encounter_started:
		return
	_encounter_started = true
	GameState.start_encounter(Content.encounter(&"warden"), &"warden", BattleController.Advantage.NONE, player.position)
	_go(BATTLE_SCENE)


func use_save_point() -> void:
	GameState.rest()
	GameState.set_meta("field_message", "Party rested. Items refilled. Enemies have returned.")
	if change_scene_enabled:
		get_tree().reload_current_scene()


func _go(path: String) -> void:
	if change_scene_enabled:
		get_tree().change_scene_to_file(path)


func _near(spot: Vector2) -> bool:
	return absf(player.position.x - spot.x) <= INTERACT_X and absf(player.position.y - spot.y) <= INTERACT_Y


## Cycle which party member walks in the field (and makes first strikes).
func switch_character() -> void:
	GameState.cycle_field_leader()
	var leader: Battler = GameState.field_leader()
	player.color = leader.data.color
	player.sprite = leader.data.sprite
	player.weapon = leader.weapon
	player.queue_redraw()
	show_message(leader.data.display_name)


func is_menu_open() -> bool:
	return equip_menu != null and equip_menu.visible


func open_equip_menu() -> void:
	equip_menu.open()
	player.frozen = true


func close_equip_menu() -> void:
	equip_menu.hide()
	player.frozen = false
	var leader: Battler = GameState.field_leader()
	player.weapon = leader.weapon
	player.queue_redraw()


## Opens the chest the player stands at. Returns true if a sword was obtained.
func open_chest_at_player() -> bool:
	var spots := map.spawns("C")
	var ids := map.chest_ids()
	for i in spots.size():
		if not _near(spots[i]):
			continue
		if not GameState.open_chest(ids[i], CHEST_SWORDS[i]):
			return false
		show_message("Obtained %s!" % Content.sword(CHEST_SWORDS[i]).display_name)
		return true
	return false


func _near_closed_chest() -> bool:
	var spots := map.spawns("C")
	var ids := map.chest_ids()
	for i in spots.size():
		if _near(spots[i]) and not GameState.opened_chests.has(ids[i]):
			return true
	return false


func _unhandled_input(event: InputEvent) -> void:
	if _encounter_started:
		return
	if event.is_action_pressed("menu"):
		get_viewport().set_input_as_handled()
		if is_menu_open():
			close_equip_menu()
		else:
			open_equip_menu()
		return
	if is_menu_open():
		return
	if event.is_action_pressed("ui_up") and _near_closed_chest():
		get_viewport().set_input_as_handled()
		open_chest_at_player()
		return
	if event.is_action_pressed("switch_char") and not _encounter_started:
		get_viewport().set_input_as_handled()
		switch_character()
		return
	if not event.is_action_pressed("ui_up") or _encounter_started:
		return
	# Mark the press handled before acting: changing scenes removes this node
	# from the tree, after which get_viewport() is null.
	if _near(map.spawns("S")[0]):
		get_viewport().set_input_as_handled()
		use_save_point()
	elif _near(map.spawns("B")[0]):
		get_viewport().set_input_as_handled()
		enter_boss_door()


# --- Frame updates ----------------------------------------------------------

func _physics_process(_delta: float) -> void:
	pass


func _process(delta: float) -> void:
	_t += delta
	if camera and player:
		camera.position = player.position + Vector2(0, -30)
	if _message_t > 0.0:
		_message_t -= delta
		if _message_t <= 0.0 and _message:
			_message.text = ""
	queue_redraw()


func _camera_left() -> float:
	if camera == null:
		return 0.0
	return clampf(camera.position.x - Screen.W / 2.0, 0.0, maxf(map.width_px() - Screen.W, 0.0))


func _draw() -> void:
	var left := _camera_left()
	# Parallax background: each layer shifts by left * factor on screen.
	draw_rect(Rect2(left, 0, Screen.W, map.height_px()), Color("#1a1a3a"))
	for i in BACKGROUND_LAYERS.size():
		var tex := _bg_textures[i] if i < _bg_textures.size() else null
		if tex:
			var factor: float = BACKGROUND_LAYERS[i]["factor"]
			draw_texture(tex, Vector2(roundf(left * (1.0 - factor)), 0))
	# Tiles in view only.
	var c0 := maxi(int(left / LevelMap.TILE) - 1, 0)
	var c1 := mini(int((left + Screen.W) / LevelMap.TILE) + 1, map.cols() - 1)
	for cy in map.rows.size():
		for cx in range(c0, c1 + 1):
			if not map.is_solid(cx, cy):
				continue
			var r := Rect2(cx * LevelMap.TILE, cy * LevelMap.TILE, LevelMap.TILE, LevelMap.TILE)
			draw_rect(r, Color("#3a3a52"))
			if not map.is_solid(cx, cy - 1):
				draw_rect(Rect2(r.position, Vector2(LevelMap.TILE, 3)), Color("#6b6b8f"))
	_draw_save_point(map.spawns("S")[0])
	_draw_boss_door(map.spawns("B")[0])
	var chest_spots := map.spawns("C")
	var chest_ids := map.chest_ids()
	for i in chest_spots.size():
		_draw_chest(chest_spots[i], GameState.opened_chests.has(chest_ids[i]))
	if player and not _encounter_started:
		var spots: Array = [map.spawns("S")[0], map.spawns("B")[0]]
		for i in chest_spots.size():
			if not GameState.opened_chests.has(chest_ids[i]):
				spots.append(chest_spots[i])
		for spot in spots:
			if _near(spot):
				draw_string(_font, player.position + Vector2(-3, -28), "^", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.YELLOW)


func _draw_save_point(at: Vector2) -> void:
	var glow := 0.5 + 0.5 * sin(_t * 3.0)
	var c := at + Vector2(0, -12)
	draw_circle(c, 9 + glow * 2, Color(0.3, 0.7, 1.0, 0.15 + glow * 0.1))
	draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(5, 0), c + Vector2(0, 9), c + Vector2(-5, 0)]), Color("#4fc3f7"))


func _draw_chest(at: Vector2, opened: bool) -> void:
	var body := Rect2(at + Vector2(-8, -10), Vector2(16, 10))
	draw_rect(body.grow(1), Color("#1a120a"))
	draw_rect(body, Color("#8a5a2a"))
	draw_rect(Rect2(body.position + Vector2(0, 4), Vector2(16, 2)), Color("#c9a040"))
	if opened:
		draw_rect(Rect2(at + Vector2(-8, -16), Vector2(16, 5)), Color("#5a3a1a"))
		draw_rect(Rect2(at + Vector2(-6, -11), Vector2(12, 2)), Color("#0c0806"))
	else:
		draw_rect(Rect2(at + Vector2(-8, -14), Vector2(16, 4)), Color("#a06a32"))
		draw_rect(Rect2(at + Vector2(-1, -9), Vector2(3, 4)), Color("#ffd400"))


func _draw_boss_door(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-12, -34), Vector2(24, 34)), Color("#3a2a2a"))
	draw_rect(Rect2(at + Vector2(-8, -30), Vector2(16, 30)), Color("#0c0808"))
	draw_string(_font, at + Vector2(-16, -38), "BOSS", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.9, 0.5, 0.5))
