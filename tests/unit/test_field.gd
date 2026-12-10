extends TestCase


func _field():
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var f = load("res://scenes/field/field.tscn").instantiate()
	f.change_scene_enabled = false
	root.add_child(f)
	return f


func _free(f) -> void:
	f.get_parent().remove_child(f)
	f.free()


func test_spawns_three_enemies() -> void:
	GameState.rest()
	var f = _field()
	assert_eq(f.enemies.size(), 3)
	_free(f)


func test_defeated_enemy_not_spawned() -> void:
	GameState.rest()
	GameState.defeated[&"e1"] = true
	var f = _field()
	assert_eq(f.enemies.size(), 2)
	assert_false(f.enemies.has(&"e1"))
	_free(f)
	GameState.rest()


func test_player_starts_at_save_point_after_rest() -> void:
	GameState.rest()
	var f = _field()
	assert_eq(f.player.position, f.map.spawns("S")[0])
	_free(f)


func test_player_starts_at_saved_position() -> void:
	GameState.rest()
	GameState.player_position = Vector2(200, 100)
	var f = _field()
	assert_eq(f.player.position, Vector2(200, 100))
	_free(f)
	GameState.rest()


func test_only_one_encounter_starts() -> void:
	GameState.rest()
	var f = _field()
	f.begin_encounter(&"e0", true)
	f.begin_encounter(&"e1", false)
	assert_eq(GameState.encounter_enemy_id, &"e0")
	assert_eq(GameState.advantage, BattleController.Advantage.PARTY)
	assert_eq(GameState.encounter.id, &"shade")
	_free(f)
	GameState.rest()


func test_boss_door_sets_warden() -> void:
	GameState.rest()
	var f = _field()
	f.enter_boss_door()
	assert_eq(GameState.encounter.id, &"warden")
	assert_eq(GameState.advantage, BattleController.Advantage.NONE)
	_free(f)
	GameState.rest()


func test_field_frames_run_without_errors() -> void:
	GameState.rest()
	var f = _field()
	for i in 10:
		f._physics_process(1.0 / 60.0)
		f.player._physics_process(1.0 / 60.0)
		for e in f.enemies.values():
			e._physics_process(1.0 / 60.0)
		f._process(1.0 / 60.0)
	assert_true(true)
	_free(f)


func test_touched_by_enemy_gives_enemy_advantage() -> void:
	GameState.rest()
	var f = _field()
	f.begin_encounter(&"e2", false)
	assert_eq(GameState.advantage, BattleController.Advantage.ENEMY)
	_free(f)
	GameState.rest()


func test_switch_character_changes_walker() -> void:
	GameState.new_game()
	var f = _field()
	var before: Color = f.player.color
	f.switch_character()
	assert_eq(GameState.field_leader().data.id, &"mira")
	assert_eq(f.player.color, GameState.field_leader().data.color)
	assert_true(f.player.color != before)
	_free(f)
	GameState.new_game()


func test_open_chest_gives_sword() -> void:
	GameState.new_game()
	var f = _field()
	f.player.position = f.map.spawns("C")[2]  # near the start
	assert_true(f.open_chest_at_player())
	assert_true(GameState.owned_swords.has(&"sabre"))
	assert_false(f.open_chest_at_player(), "already open")
	_free(f)
	GameState.new_game()


func test_chest_needs_to_be_near() -> void:
	GameState.new_game()
	var f = _field()
	f.player.position = f.map.spawns("C")[0] + Vector2(80, 0)
	assert_false(f.open_chest_at_player())
	_free(f)
	GameState.new_game()


func test_equip_menu_lists_owned() -> void:
	GameState.new_game()
	GameState.open_chest(&"c1", &"greatsword")
	var f = _field()
	f.open_equip_menu()
	assert_true(f.equip_menu.visible)
	assert_eq(f.equip_menu.entry_ids(), [&"", &"longsword", &"greatsword"])
	f.equip_menu.choose(&"greatsword")
	assert_eq(GameState.swordsman().weapon.id, &"greatsword")
	f.close_equip_menu()
	assert_false(f.equip_menu.visible)
	_free(f)
	GameState.new_game()


func test_equip_menu_targets_swordsman_anywhere() -> void:
	GameState.new_game()
	var p: Party = GameState.get_party()
	p.begin_turn()
	p.swap(2, 0)  # the Swordsman (ren) to the bench
	var f = _field()
	f.open_equip_menu()
	f.equip_menu.choose(&"")
	assert_true(GameState.swordsman().weapon == null)
	_free(f)
	GameState.new_game()


func test_player_frozen_while_menu_open() -> void:
	GameState.new_game()
	var f = _field()
	f.open_equip_menu()
	assert_true(f.player.frozen)
	f.close_equip_menu()
	assert_false(f.player.frozen)
	_free(f)
	GameState.new_game()


func test_parallax_layers_cover_the_level() -> void:
	GameState.new_game()
	var f = _field()
	for layer in f.BACKGROUND_LAYERS:
		var tex: Texture2D = load(layer["path"])
		assert_true(tex != null, layer["path"])
		if tex == null:
			continue
		var needed: float = Screen.W + (f.map.width_px() - Screen.W) * layer["factor"]
		assert_true(tex.get_width() >= needed, "%s is %d wide, needs %d" % [layer["path"], tex.get_width(), needed])
	_free(f)
