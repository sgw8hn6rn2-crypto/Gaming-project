extends TestCase


func _gs():
	var g = load("res://scripts/autoload/game_state.gd").new()
	g.rest()
	return g


func test_victory_marks_enemy_defeated() -> void:
	var g = _gs()
	g.start_encounter(Content.encounter(&"shade"), &"e1", BattleController.Advantage.NONE, Vector2(10, 10))
	g.finish_battle(true)
	assert_true(g.is_defeated(&"e1"))
	assert_false(g.is_defeated(&"e2"))
	assert_true(g.encounter == null)
	g.free()


func test_player_position_kept() -> void:
	var g = _gs()
	g.start_encounter(Content.encounter(&"shade"), &"e1", BattleController.Advantage.PARTY, Vector2(300, 100))
	assert_eq(g.advantage, BattleController.Advantage.PARTY)
	g.finish_battle(true)
	assert_eq(g.player_position, Vector2(300, 100))
	g.free()


func test_retry_keeps_boss_encounter() -> void:
	var g = _gs()
	g.start_encounter(Content.encounter(&"warden"), &"warden", BattleController.Advantage.NONE, Vector2(500, 100))
	g.finish_battle(false)
	assert_true(g.encounter != null)
	assert_eq(g.encounter.id, &"warden")
	g.free()


func test_ko_persists_until_rest() -> void:
	var g = _gs()
	var p: Party = g.get_party()
	p.active[2].take_damage(9999)
	g.start_encounter(Content.encounter(&"shade"), &"e0", BattleController.Advantage.NONE, Vector2.ZERO)
	g.finish_battle(true)
	assert_true(g.get_party().active[2].is_ko())
	g.rest()
	assert_eq(g.get_party().active[2].hp, g.get_party().active[2].data.max_hp)
	g.free()


func test_rest_refills_and_respawns() -> void:
	var g = _gs()
	g.items["potion"] = 0
	g.defeated[&"e0"] = true
	g.player_position = Vector2(50, 50)
	g.rest()
	assert_eq(g.items, { "potion": 3, "revive": 2 })
	assert_true(g.defeated.is_empty())
	assert_eq(g.player_position, Vector2.INF)
	assert_true(g.encounter == null)
	g.free()


func test_sp_survives_battles_and_rest() -> void:
	var g = _gs()
	g.get_party().active[0].add_sp(4)
	g.start_encounter(Content.encounter(&"shade"), &"e0", BattleController.Advantage.NONE, Vector2.ZERO)
	g.finish_battle(true)
	g.get_party().reset_for_battle()
	assert_eq(g.get_party().active[0].sp, 4)
	g.rest()
	assert_eq(g.get_party().active[0].sp, 4)
	g.free()


func test_new_game_resets_everything() -> void:
	var g = _gs()
	var p: Party = g.get_party()
	p.active[0].add_sp(4)
	p.begin_turn()
	p.swap(0, 0)
	g.loss_assist.debug_set_losses(&"warden", 7)
	g.new_game()
	var fresh: Party = g.get_party()
	assert_eq(fresh.active[0].sp, 0)
	assert_eq(fresh.active[0].data.id, &"kael", "party order back to the start")
	assert_eq(g.loss_assist.losses(&"warden"), 0)
	g.free()


func test_field_leader_defaults_to_front() -> void:
	var g = _gs()
	assert_eq(g.field_leader().data.id, &"kael")
	g.free()


func test_cycle_field_leader_skips_knocked_out() -> void:
	var g = _gs()
	var p: Party = g.get_party()
	p.active[1].take_damage(9999)  # mira
	g.cycle_field_leader()
	assert_eq(g.field_leader().data.id, &"ren", "skips knocked-out Mira")
	g.cycle_field_leader()
	g.cycle_field_leader()
	assert_eq(g.field_leader().data.id, &"kael", "wraps around")
	g.free()


func test_field_leader_falls_back_when_benched() -> void:
	var g = _gs()
	g.cycle_field_leader()  # mira
	var p: Party = g.get_party()
	p.begin_turn()
	p.swap(1, 0)  # mira to the bench
	assert_eq(g.field_leader().data.id, &"kael")
	g.free()


func _fresh():
	var g = load("res://scripts/autoload/game_state.gd").new()
	g.new_game()
	return g


func test_starts_with_longsword_equipped() -> void:
	var g = _fresh()
	assert_eq(g.owned_swords, [&"longsword"])
	assert_eq(g.swordsman().data.id, &"ren")
	assert_eq(g.swordsman().weapon.id, &"longsword")
	g.free()


func test_open_chest_once() -> void:
	var g = _fresh()
	assert_true(g.open_chest(&"c0", &"sabre"))
	assert_false(g.open_chest(&"c0", &"sabre"))
	assert_eq(g.owned_swords.count(&"sabre"), 1)
	g.free()


func test_chests_stay_open_after_rest() -> void:
	var g = _fresh()
	g.open_chest(&"c1", &"greatsword")
	g.rest()
	assert_true(g.opened_chests.has(&"c1"))
	assert_true(g.owned_swords.has(&"greatsword"))
	g.free()


func test_wardens_edge_once() -> void:
	var g = _fresh()
	for i in 2:
		g.start_encounter(Content.encounter(&"warden"), &"warden", BattleController.Advantage.NONE, Vector2.ZERO)
		g.finish_battle(true)
	assert_eq(g.owned_swords.count(&"wardens_edge"), 1)
	g.free()


func test_warden_reward_reported_first_time_only() -> void:
	var g = _fresh()
	g.start_encounter(Content.encounter(&"warden"), &"warden", BattleController.Advantage.NONE, Vector2.ZERO)
	g.finish_battle(true)
	assert_eq(g.last_reward, &"wardens_edge")
	g.start_encounter(Content.encounter(&"warden"), &"warden", BattleController.Advantage.NONE, Vector2.ZERO)
	g.finish_battle(true)
	assert_eq(g.last_reward, &"")
	g.free()


func test_shade_victory_gives_no_sword() -> void:
	var g = _fresh()
	g.start_encounter(Content.encounter(&"shade"), &"e0", BattleController.Advantage.NONE, Vector2.ZERO)
	g.finish_battle(true)
	assert_eq(g.owned_swords, [&"longsword"])
	g.free()


func test_equip_only_owned() -> void:
	var g = _fresh()
	assert_false(g.equip_sword(&"rapier"))
	assert_eq(g.swordsman().weapon.id, &"longsword")
	assert_true(g.equip_sword(&""))
	assert_true(g.swordsman().weapon == null)
	g.open_chest(&"c2", &"rapier")
	assert_true(g.equip_sword(&"rapier"))
	assert_eq(g.swordsman().weapon.id, &"rapier")
	g.free()


func test_new_game_resets_swords() -> void:
	var g = _fresh()
	g.open_chest(&"c0", &"sabre")
	g.equip_sword(&"sabre")
	g.new_game()
	assert_eq(g.owned_swords, [&"longsword"])
	assert_true(g.opened_chests.is_empty())
	assert_eq(g.swordsman().weapon.id, &"longsword")
	g.free()
