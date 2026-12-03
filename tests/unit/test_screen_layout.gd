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
	b.play_intro = false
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


func test_dialogue_box_between_stage_and_panels() -> void:
	var b = _battle()
	var stage_bottom: float = b.FLOOR_Y + b.FLOOR_H
	var box: Rect2 = b.DIALOGUE_RECT
	assert_true(box.position.y >= stage_bottom + 4.0, "box below stage")
	assert_true(box.end.y <= b._panel.position.y - 4.0, "box above panels")
	assert_true(box.size.y >= 24.0, "box tall enough for a line of dialogue")
	assert_true(box.encloses(Rect2(b._message.position, b._message.size)), "message inside box: %s vs %s" % [Rect2(b._message.position, b._message.size), box])
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func _intro_battle(adv: int, enc := &"shade"):
	GameState.rest()
	GameState.start_encounter(Content.encounter(enc), &"e0", adv, Vector2.ZERO)
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	root.add_child(b)
	return b


func test_first_strike_intro_shows_character_then_starts() -> void:
	var b = _intro_battle(BattleController.Advantage.PARTY)
	assert_true(b.ctrl.actor == null, "battle waits for the intro")
	assert_eq(b._intro.kind, "first_strike")
	assert_eq(b._intro.sprite_data, b.party.active[0].data)
	b._intro._process(3.0)
	assert_true(b.ctrl.actor != null, "battle started after the intro")
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func test_ambush_intro_shows_enemy() -> void:
	var b = _intro_battle(BattleController.Advantage.ENEMY)
	assert_eq(b._intro.kind, "ambush")
	assert_eq(b._intro.sprite_data, b.boss.data)
	b._intro._process(3.0)
	assert_eq(b.ctrl.actor, b.boss, "ambush: enemy acts first")
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func test_boss_intro_is_plain() -> void:
	var b = _intro_battle(BattleController.Advantage.NONE, &"warden")
	assert_eq(b._intro.kind, "battle")
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func test_battle_holds_controller_for_chain_animation() -> void:
	var b = _intro_battle(BattleController.Advantage.NONE, &"warden")
	assert_true(b.ctrl.hold_for_chain, "with animations on, the chain waits for the view")
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func _menu_battle():
	var b = _battle()
	var guard := 0
	while b.ctrl.phase != BattleController.Phase.PLAYER_CHOOSE and guard < 20:
		guard += 1
		if b.ctrl.phase == BattleController.Phase.ENEMY_DEFENSE:
			b.ctrl.resolve_enemy_hit(0, TimingJudge.Move.DODGE, 0.0, false)
			b.ctrl.resolve_enemy_hit(1, TimingJudge.Move.DODGE, 0.0, false)
			b.ctrl.resolve_enemy_hit(2, TimingJudge.Move.DODGE, 0.0, false)
	return b


func test_menu_shows_descriptions_in_dialogue_box() -> void:
	var b = _menu_battle()
	assert_eq(b.ctrl.phase, BattleController.Phase.PLAYER_CHOOSE)
	assert_true(b._message.text.contains("basic attack"), "Attack described: %s" % b._message.text)
	b._menu._set_mode(b._menu.Mode.SKILL)
	var skill: SkillData = b.ctrl.actor.data.skills[0]
	assert_eq(b._message.text, skill.description)
	b._menu._set_mode(b._menu.Mode.ITEM)
	assert_true(b._message.text.contains("40%"), "Potion described: %s" % b._message.text)
	b._menu._move(1)
	assert_true(b._message.text.contains("knocked-out"), "Revive described: %s" % b._message.text)
	b.get_parent().remove_child(b)
	b.free()
	GameState.rest()


func test_first_strike_intro_uses_field_leader() -> void:
	GameState.new_game()
	GameState.cycle_field_leader()  # mira
	GameState.start_encounter(Content.encounter(&"shade"), &"e0", BattleController.Advantage.PARTY, Vector2.ZERO)
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var b = load("res://scenes/battle/battle.tscn").instantiate()
	root.add_child(b)
	assert_eq(b._intro.sprite_data.id, &"mira")
	var mira: Battler = GameState.field_leader()
	assert_eq(b.ctrl.opening_damage, DamageCalc.damage(mira.data.atk, 1.0, 1.0, b.boss.data.def))
	b.get_parent().remove_child(b)
	b.free()
	GameState.new_game()


func test_menu_greys_sword_skill_when_unarmed() -> void:
	GameState.new_game()
	GameState.equip_sword(&"")
	var b = _menu_battle()
	# Make the Swordsman act.
	var sw: Battler = GameState.swordsman()
	b.ctrl.actor = sw
	b._menu.open(b.ctrl)
	b._menu._set_mode(b._menu.Mode.SKILL)
	var e: Dictionary = b._menu._entries[0]
	assert_false(e["enabled"], "Twin Cut greyed out")
	assert_eq(e["desc"], "Needs a sword.")
	b.get_parent().remove_child(b)
	b.free()
	GameState.new_game()
