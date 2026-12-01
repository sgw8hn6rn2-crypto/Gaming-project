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
