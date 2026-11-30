extends TestCase


func test_viewport_is_480x270() -> void:
	assert_eq(Screen.W, 480)
	assert_eq(Screen.H, 270)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), Screen.W)
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), Screen.H)


func test_level_fills_screen_height() -> void:
	var m := LevelMap.new()
	assert_true(m.height_px() >= Screen.H, "map %d px tall" % m.height_px())


func _battle():
	GameState.rest()
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	root.add_child(b)
	return b


func test_wide_gap_between_enemy_and_party() -> void:
	var b = _battle()
	var boss_right: float = b.BOSS_RECT.end.x
	var party_left: float = b._slot_rect(0).position.x
	assert_true(party_left - boss_right >= 150.0, "gap %s" % (party_left - boss_right))
	b.get_parent().remove_child(b)
	b.free()


func test_acting_character_steps_forward_to_the_left() -> void:
	var b = _battle()
	var guard := 0
	while b.ctrl.phase != BattleController.Phase.PLAYER_CHOOSE and guard < 10:
		guard += 1
		b._process(0.1)
	b._process(1.0)  # finish the step animation
	var actor_i: int = b.party.active.find(b.ctrl.actor)
	assert_true(actor_i >= 0)
	var actor_x: float = b._drawn_slot_rect(actor_i).position.x
	for i in b.party.active.size():
		if i != actor_i:
			assert_true(actor_x < b._drawn_slot_rect(i).position.x - 8.0, "actor left of slot %d" % i)
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func test_others_close_the_gap_and_return() -> void:
	var b = _battle()
	var guard := 0
	while b.ctrl.phase != BattleController.Phase.PLAYER_CHOOSE and guard < 10:
		guard += 1
		b._process(0.1)
	b._process(1.0)
	var actor = b.ctrl.actor
	var k := 0
	for i in b.party.active.size():
		if b.party.active[i] == actor:
			continue
		assert_almost(b._drawn_slot_rect(i).position.x, b._slot_rect(k).position.x, 0.5, "member %d fills slot %d" % [i, k])
		k += 1
	# Turn over (enemy's turn): everyone back in their own slot.
	b.ctrl.phase = BattleController.Phase.ENEMY_DEFENSE
	b._process(1.0)
	for i in b.party.active.size():
		assert_almost(b._drawn_slot_rect(i).position.x, b._slot_rect(i).position.x, 0.5, "member %d home" % i)
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()
