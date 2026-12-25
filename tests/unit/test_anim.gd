extends TestCase


func test_idle_bob_is_small_and_whole_pixels() -> void:
	for i in 200:
		var t := i * 0.037
		var y := Anim.idle_bob(t, 0.7)
		assert_true(y >= -1.0 and y <= 1.0, "bob %s" % y)
		assert_eq(y, roundf(y))


func test_idle_bob_phases_differ() -> void:
	var same := 0
	for i in 50:
		if Anim.idle_bob(i * 0.1, 0.0) == Anim.idle_bob(i * 0.1, 2.0):
			same += 1
	assert_true(same < 50, "characters do not breathe in lockstep")


func test_strike_lunges_out_and_back() -> void:
	assert_almost(Anim.strike_reach(-0.1), 0.0)  # before the dash starts
	assert_almost(Anim.strike_reach(0.0), 0.0)
	assert_almost(Anim.strike_reach(Anim.DASH), 1.0)  # arrives at impact
	assert_almost(Anim.strike_reach(Anim.DASH + Anim.HOLD * 0.5), 1.0)
	assert_almost(Anim.strike_reach(Anim.TOTAL), 0.0)  # back home
	assert_almost(Anim.strike_reach(Anim.TOTAL + 1.0), 0.0)
	var mid := Anim.strike_reach(Anim.DASH * 0.5)
	assert_true(mid > 0.0 and mid < 1.0)


func test_sword_swing_goes_from_raised_to_follow_through() -> void:
	assert_almost(Anim.swing_angle(0.0), Anim.SWING_FROM)
	assert_almost(Anim.swing_angle(Anim.DASH + Anim.HOLD), Anim.SWING_TO)
	assert_almost(Anim.swing_angle(Anim.TOTAL + 1.0), 0.0, 0.001, "rest pose after the strike")


func test_slash_visible_only_around_impact() -> void:
	assert_false(Anim.slash_visible(0.0))
	assert_true(Anim.slash_visible(Anim.DASH + 0.02))
	assert_false(Anim.slash_visible(Anim.TOTAL))


func test_strike_frame_follows_the_dash() -> void:
	# 5 strike frames: wind-up, thrust, full reach, recover, rest.
	assert_eq(Anim.strike_frame(-1.0, 5), -1, "not striking")
	assert_eq(Anim.strike_frame(0.0, 5), 0, "wind-up while dashing in")
	assert_eq(Anim.strike_frame(Anim.DASH + 0.01, 5), 1, "thrust as the blow lands")
	assert_eq(Anim.strike_frame(Anim.DASH + Anim.HOLD * 0.75, 5), 2, "full reach")
	assert_eq(Anim.strike_frame(Anim.DASH + Anim.HOLD + 0.05, 5), 3, "recover on the way back")
	assert_eq(Anim.strike_frame(Anim.TOTAL - 0.01, 5), 4, "rest pose before home")
	assert_eq(Anim.strike_frame(Anim.TOTAL + 0.1, 5), -1)


func test_idle_frame_cycles() -> void:
	var seen := {}
	for i in 40:
		seen[Anim.idle_frame(i * 0.1, 0.0, 4)] = true
	assert_eq(seen.size(), 4)
