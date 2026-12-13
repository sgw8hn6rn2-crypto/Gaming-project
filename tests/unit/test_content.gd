extends TestCase

const CHARS := ["kael", "mira", "ren", "tess", "oda", "vey"]


func test_six_characters_load() -> void:
	for id in CHARS:
		var d: BattlerData = load("res://data/characters/%s.tres" % id)
		assert_true(d != null, id)
		if d == null:
			continue
		assert_eq(d.id, StringName(id))
		assert_true(d.skills.size() >= 1, "%s has a skill" % id)
		assert_true(d.max_hp > 0)


func test_warden_loads() -> void:
	var w: BattlerData = load("res://data/bosses/warden.tres")
	assert_true(w != null)
	if w:
		assert_eq(w.id, &"warden")
		assert_eq(w.max_hp, 600)


func test_warden_attacks_readable() -> void:
	var atks := Content.warden_attacks()
	assert_eq(atks.size(), 3)
	var any_wide := false
	for a in atks:
		assert_true(a.hit_times.size() >= 1)
		assert_true(a.hit_times[0] >= 0.5, "%s winds up for at least 0.5 s" % a.id)
		any_wide = any_wide or a.party_wide
	assert_true(any_wide)


func test_party_builder_slots() -> void:
	var p := Content.build_party()
	assert_eq(p.active[0].data.id, &"kael")
	assert_eq(p.bench[0].data.id, &"oda")
	assert_eq(p.bench[1].data.id, &"vey")


func test_every_skill_has_a_description() -> void:
	for id in CHARS:
		var d: BattlerData = load("res://data/characters/%s.tres" % id)
		for s in d.skills:
			assert_true(s.description.length() > 10, "%s needs a description" % s.id)


func test_role_names_and_sprites() -> void:
	var expect := {
		"kael": ["Lancer", "shield_lance"], "mira": ["Cook", "cook"],
		"ren": ["Swordsman", "swordsman"], "tess": ["Gunblade", "gunblade"],
		"oda": ["Musician", ""], "vey": ["Gambler", ""],
	}
	for id in expect:
		var d: BattlerData = load("res://data/characters/%s.tres" % id)
		assert_eq(d.display_name, expect[id][0])
		assert_eq(d.sprite, expect[id][1])


func test_sprites_load_for_both_directions() -> void:
	for sprite_id in ["swordsman", "gunblade", "shield_lance", "cook", "shade", "warden"]:
		for dir in ["south-west", "south-east", "south"]:
			var t := Content.sprite_texture(sprite_id, dir)
			assert_true(t != null, "%s_%s" % [sprite_id, dir])


func test_missing_sprite_is_null_not_error() -> void:
	assert_true(Content.sprite_texture("", "west") == null)
	assert_true(Content.sprite_texture("musician", "west") == null)


func test_enemies_have_sprites() -> void:
	assert_eq(Content.shade().sprite, "shade")
	assert_eq(Content.warden().sprite, "warden")


func _mirrored(a: String, b: String) -> bool:
	var ia: Image = load("res://art/characters/%s.png" % a).get_image()
	var ib: Image = load("res://art/characters/%s.png" % b).get_image()
	ia.flip_x()
	# Compare what is visible: the importer may change the hidden colour of
	# fully transparent pixels.
	for y in ia.get_height():
		for x in ia.get_width():
			var pa := ia.get_pixel(x, y)
			var pb := ib.get_pixel(x, y)
			if pa.a == 0.0 and pb.a == 0.0:
				continue
			if pa != pb:
				return false
	return true


## Weapons point the way the character faces: each pair of three-quarter views
## is one drawing mirrored.
func test_three_quarter_views_are_mirrors() -> void:
	for id in ["swordsman", "shield_lance", "cook", "gunblade"]:
		assert_true(_mirrored("%s_south-west" % id, "%s_south-east" % id), id)


func test_lancer_has_idle_and_strike_frames() -> void:
	var idle := Content.anim_frames("shield_lance", "idle")
	var strike := Content.anim_frames("shield_lance", "strike")
	assert_eq(idle.size(), 4)
	assert_eq(strike.size(), 5)
	for t in idle + strike:
		assert_true(t != null)
	assert_eq(Content.anim_frames("musician", "idle").size(), 0, "no frames yet: empty, not an error")
