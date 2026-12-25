extends TestCase


func _opaque(tex: Texture2D) -> int:
	var img := tex.get_image()
	var n := 0
	for y in img.get_height():
		for x in img.get_width():
			if img.get_pixel(x, y).a > 0.5:
				n += 1
	return n


func test_each_sword_texture_distinct() -> void:
	var counts := {}
	for id in Content.SWORD_IDS:
		var t := SwordArt.texture(id, true)
		assert_true(t != null, str(id))
		if t:
			var n := _opaque(t)
			assert_true(n > 10, "%s has pixels" % id)
			assert_false(counts.has(n), "%s shape differs from %s" % [id, counts.get(n, "")])
			counts[n] = id


func test_facing_mirrors() -> void:
	var l := SwordArt.texture(&"longsword", true).get_image()
	var r := SwordArt.texture(&"longsword", false).get_image()
	l.flip_x()
	assert_eq(l.get_data(), r.get_data())


func test_three_quarter_views() -> void:
	assert_eq(SwordArt.hand_offset("south-west"), Vector2(20, 26))
	assert_eq(SwordArt.hand_offset("south-east"), Vector2(27, 26))
	assert_true(SwordArt.blade_left("south-west"))
	assert_false(SwordArt.blade_left("south-east"), "facing right, the blade points right")
	assert_false(SwordArt.behind_body("south-west"))
	assert_false(SwordArt.behind_body("south-east"))


func test_facing_right_draw_mirrors_facing_left() -> void:
	# The right-facing sprite is the left-facing one mirrored, so the sword's
	# draw offset must mirror too: x' = 48 - sword width - x.
	var left := SwordArt.draw_offset("south-west")
	var right := SwordArt.draw_offset("south-east")
	assert_eq(right.x, 48.0 - SwordArt.SIZE - left.x)
	assert_eq(right.y, left.y)


func test_greatsword_longer_than_rapier_wider() -> void:
	var g := _opaque(SwordArt.texture(&"greatsword", true))
	var r := _opaque(SwordArt.texture(&"rapier", true))
	assert_true(g > r * 1.5, "greatsword %d vs rapier %d" % [g, r])
