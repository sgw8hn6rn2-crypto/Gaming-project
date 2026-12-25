extends TestCase


func _count(m: LevelMap, ch: String) -> int:
	return m.spawns(ch).size()


func test_counts() -> void:
	var m := LevelMap.new()
	assert_eq(_count(m, "P"), 1)
	assert_eq(_count(m, "S"), 1)
	assert_eq(_count(m, "B"), 1)
	assert_eq(_count(m, "E"), 3)


func test_bottom_row_solid() -> void:
	var m := LevelMap.new()
	var last := m.rows.size() - 1
	for cx in m.cols():
		assert_true(m.is_solid(cx, last), "column %d" % cx)


func test_runs_cover_solids() -> void:
	var m := LevelMap.new()
	var tiles := 0
	for cy in m.rows.size():
		for cx in m.cols():
			if m.is_solid(cx, cy):
				tiles += 1
	var width := 0.0
	for r in m.solid_runs():
		width += r.size.x
		assert_eq(r.size.y, float(LevelMap.TILE))
	assert_eq(int(width), tiles * LevelMap.TILE)


## Ground top = top of the solid column that touches the bottom row.
## Walking left or right never needs a climb over 3 tiles (no dead ends).
func test_reachable_heights() -> void:
	var m := LevelMap.new()
	var prev := -1
	for cx in range(1, m.cols() - 1):
		var top := m.ground_top(cx)
		if prev >= 0:
			assert_true(absi(top - prev) <= 3, "step at column %d" % cx)
		prev = top


func test_spawn_positions_are_feet_in_pixels() -> void:
	var m := LevelMap.new(PackedStringArray(["...", ".P.", "###"]))
	assert_eq(m.spawns("P")[0], Vector2(24, 32))
	assert_eq(m.width_px(), 48)


func test_enemy_ids_in_reading_order() -> void:
	var m := LevelMap.new(PackedStringArray(["E.E", "..E", "###"]))
	assert_eq(m.enemy_ids(), [&"e0", &"e1", &"e2"])


func test_three_chests() -> void:
	var m := LevelMap.new()
	assert_eq(m.spawns("C").size(), 3)
	assert_eq(m.chest_ids(), [&"c0", &"c1", &"c2"])


func test_chests_stand_on_solid_ground() -> void:
	var m := LevelMap.new()
	for p in m.spawns("C"):
		var cx := int(p.x / LevelMap.TILE)
		var cy := int(p.y / LevelMap.TILE)
		assert_true(m.is_solid(cx, cy), "chest at %s rests on a tile" % p)
