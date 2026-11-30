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
