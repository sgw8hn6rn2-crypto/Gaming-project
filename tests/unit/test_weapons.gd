extends TestCase


func test_sword_table() -> void:
	var expect := {
		&"longsword": [3, 1.0, 1.5, 1.0],
		&"sabre": [1, 1.5, 1.5, 1.0],
		&"greatsword": [8, 0.6, 1.5, 1.0],
		&"rapier": [0, 1.0, 2.0, 1.0],
		&"wardens_edge": [5, 1.0, 1.5, 2.0],
	}
	assert_eq(Content.SWORD_IDS.size(), 5)
	for id in expect:
		var w := Content.sword(id)
		assert_true(w != null, str(id))
		assert_eq(w.atk_bonus, expect[id][0], str(id))
		assert_almost(w.window_mult, expect[id][1])
		assert_almost(w.perfect_mult, expect[id][2])
		assert_almost(w.counter_mult, expect[id][3])
		assert_true(w.description.length() > 10)
	assert_true(Content.sword(&"nope") == null)


func test_attack_power() -> void:
	var ren := Battler.new(Content.character("ren"))
	assert_true(ren.data.uses_swords)
	ren.weapon = Content.sword(&"longsword")
	assert_eq(ren.attack_power(), ren.data.atk + 3)
	ren.weapon = null
	assert_eq(ren.attack_power(), ren.data.atk - 4)
	var kael := Battler.new(Content.character("kael"))
	assert_false(kael.data.uses_swords)
	assert_eq(kael.attack_power(), kael.data.atk)


func test_twin_cut_requires_sword() -> void:
	var ren := Content.character("ren")
	assert_true(ren.skills[0].requires_sword)
	for id in ["kael", "mira", "tess", "oda", "vey"]:
		for s in Content.character(id).skills:
			assert_false(s.requires_sword, "%s %s" % [id, s.id])
