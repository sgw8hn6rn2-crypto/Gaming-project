extends TestCase


func test_shade_loads() -> void:
	var s := Content.shade()
	assert_true(s != null)
	if s == null:
		return
	assert_eq(s.id, &"shade")
	assert_eq(s.max_hp, 140)
	var atks := Content.shade_attacks()
	assert_eq(atks.size(), 2)
	for a in atks:
		assert_true(a.hit_times[0] >= 0.5, "%s winds up" % a.id)


func test_encounter_ids() -> void:
	var w := Content.encounter(&"warden")
	var s := Content.encounter(&"shade")
	assert_true(w.is_boss)
	assert_false(s.is_boss)
	assert_eq(w.enemy.id, &"warden")
	assert_eq(s.enemy.id, &"shade")
	assert_eq(w.attacks.size(), 3)
