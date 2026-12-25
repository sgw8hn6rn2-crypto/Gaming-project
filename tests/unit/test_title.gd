extends TestCase


func test_title_instantiates() -> void:
	var s: PackedScene = load("res://scenes/title/title.tscn")
	assert_true(s != null)
	if s:
		var n := s.instantiate()
		assert_true(n != null)
		assert_eq(n.options, ["Start", "Quit"])
		n.free()


func test_main_scene_is_title() -> void:
	assert_eq(ProjectSettings.get_setting("application/run/main_scene"), "res://scenes/title/title.tscn")


func test_title_ignores_input_right_after_opening() -> void:
	var root: Window = (Engine.get_main_loop() as SceneTree).root
	var n = load("res://scenes/title/title.tscn").instantiate()
	root.add_child(n)
	assert_false(n.accepts_input())
	root.remove_child(n)
	n.free()
