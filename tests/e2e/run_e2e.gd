extends SceneTree
## End-to-end flow tests: drive the real scenes with injected input and fail
## on any script/engine error or a scenario that does not reach its goal.
## Run with ./tools/run_tests.sh (after the unit tests).

const TIMEOUT := 45.0
const FIELD := "res://scenes/field/field.tscn"

var _errors
var _scenarios: Array[String] = ["boss_door", "save_point", "shade_victory", "defeat_to_save_point", "defeat_retry_boss", "chain_parry", "chest_and_equip"]
var _i := -1
var _t := 0.0
var _step := 0
var _errors_before := 0
var _failed: Array[String] = []
var _passed := 0
var _wait := 0.0


func _initialize() -> void:
	_errors = load("res://tests/error_counter.gd").new()
	OS.add_logger(_errors)


func _process(delta: float) -> bool:
	if _i < 0 or _step < 0:
		_next()
		return false
	_t += delta
	_wait = maxf(_wait - delta, 0.0)
	if _t > TIMEOUT:
		_finish(false, "timed out at step %d in %s" % [_step, _scene_path()])
		return false
	if _wait <= 0.0:
		call(_scenarios[_i])
	return false


func _next() -> void:
	_i += 1
	if _i >= _scenarios.size():
		print("%d passed, %d failed" % [_passed, _failed.size()])
		quit(1 if not _failed.is_empty() else 0)
		return
	_t = 0.0
	_step = 0
	_wait = 0.0
	_errors_before = _errors.count
	_gs().rest()
	_gs().loss_assist = LossAssist.new()
	_gs().party = null
	change_scene_to_file(FIELD)


func _finish(ok: bool, why := "") -> void:
	var name := _scenarios[_i]
	var errs: int = _errors.count - _errors_before
	if ok and errs == 0:
		print("PASS e2e::%s" % name)
		_passed += 1
	else:
		var msg := why if not ok else ""
		if errs > 0:
			msg += " %d script/engine error(s)" % errs
		print("FAIL e2e::%s: %s" % [name, msg.strip_edges()])
		_failed.append(name)
	for a in ["ui_right", "ui_left", "action", "strike", "block"]:
		_hold(a, false)
	_jump_held = false
	_step = -1


# --- Helpers ---------------------------------------------------------------

## The GameState autoload (looked up at runtime: this script compiles before
## autoloads exist).
func _gs() -> Node:
	return root.get_node("GameState")


func _scene_path() -> String:
	return current_scene.scene_file_path if current_scene else ""


func _in(path_end: String) -> bool:
	return _scene_path().ends_with(path_end)


var _jump_held := false


## Press or release through the real input queue (Input.action_press from a
## SceneTree script can land on the wrong physics frame).
func _hold(action: String, pressed: bool) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = pressed
	Input.parse_input_event(ev)


func _press(action: String) -> void:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := InputEventAction.new()
	up.action = action
	up.pressed = false
	Input.parse_input_event(up)


## Plays a battle by attacking every player turn and never defending.
func _auto_battle() -> void:
	var b = current_scene
	if b.ctrl.phase == BattleController.Phase.PLAYER_CHOOSE:
		b._menu.close()
		b.ctrl.choose_attack()


## Knocks out the whole party mid-battle so the loss path runs.
func _lose_battle() -> void:
	var b = current_scene
	if b.ctrl.is_over():
		return
	for m in b.party.all_members():
		m.hp = 0
	b.ctrl._after_damage()


# --- Scenarios -------------------------------------------------------------

func boss_door() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				current_scene.player.position = current_scene.map.spawns("B")[0]
				_step = 1
				_wait = 0.2
		1:
			_press("ui_up")
			_step = 2
		2:
			if _in("battle.tscn"):
				_finish(current_scene.encounter.id == &"warden", "not a Warden battle")


func save_point() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				_gs().get_party().active[0].take_damage(50)
				_step = 1
				_wait = 0.2
		1:
			_press("ui_up")
			_step = 2
			_wait = 0.3
		2:
			if _in("field.tscn") and current_scene.is_inside_tree():
				var full: bool = _gs().get_party().active[0].hp == _gs().get_party().active[0].data.max_hp
				_finish(full, "party not healed")


func shade_victory() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				_hold("ui_right", true)
				_step = 1
		1:
			if _in("field.tscn"):
				# Jump every 1.2 s through the real input queue: hold 0.3 s, release.
				var held := fmod(_t, 1.2) < 0.3
				if held != _jump_held:
					_jump_held = held
					_hold("action", held)
			elif _in("battle.tscn"):
				_hold("ui_right", false)
				_hold("action", false)
				_jump_held = false
				_step = 2
		2:
			if _in("battle.tscn"):
				_auto_battle()
				if current_scene._victory_wait:
					_step = 3
		3:
			_press("action")
			_step = 4
			_wait = 0.3
		4:
			if _in("field.tscn"):
				_finish(_gs().defeated.size() == 1 and current_scene.enemies.size() == 2, "enemy not removed")


func defeat_to_save_point() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				current_scene.begin_encounter(&"e0", false)
				_step = 1
		1:
			if _in("battle.tscn"):
				_lose_battle()
			elif _in("defeat.tscn"):
				_step = 2
				_wait = 0.7
		2:
			_press("action")  # cursor starts on "Return to save point"
			_step = 3
			_wait = 0.3
		3:
			if _in("field.tscn"):
				var m: Battler = _gs().get_party().active[0]
				_finish(m.hp == m.data.max_hp, "party not healed at save point")


func defeat_retry_boss() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				_gs().loss_assist.debug_set_losses(&"warden", 4)
				current_scene.enter_boss_door()
				_step = 1
		1:
			if _in("battle.tscn"):
				_lose_battle()
			elif _in("defeat.tscn"):
				_step = 2
				_wait = 0.7
		2:
			_press("ui_down")
			_step = 3
		3:
			_press("action")  # "Retry now"
			_step = 4
			_wait = 0.3
		4:
			if _in("battle.tscn"):
				_finish(current_scene.encounter.id == &"warden" and current_scene.boss.hp == current_scene.boss.data.max_hp, "retry is not a full-HP Warden fight")


## Perfectly parry the Warden's Shockwave: the chain animation plays, every
## living active character hits once, then the battle moves on.
var _hp_before := 0
var _expected := 0


func chain_parry() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				current_scene.enter_boss_door()
				_step = 1
		1:
			if _in("battle.tscn") and current_scene.ctrl.phase != BattleController.Phase.STARTING:
				var only: Array[BossAttack] = [load("res://data/bosses/warden_attacks/shockwave.tres")]
				current_scene.ctrl.brain = BossBrain.new(only, 1)
				_step = 2
		2:
			var c = current_scene.ctrl
			if c.phase == BattleController.Phase.PLAYER_CHOOSE:
				_auto_battle()
			elif c.phase == BattleController.Phase.ENEMY_DEFENSE:
				_hp_before = c.boss.hp
				_expected = 0
				for t in c.pending_targets:
					_expected += DamageCalc.damage(t.attack_power(), 1.0, 1.0, c.boss.data.def)
				c.resolve_enemy_hit(0, TimingJudge.Move.PARRY, 0.0, false)
				_step = 3
		3:
			var c = current_scene.ctrl
			if c.phase != BattleController.Phase.ENEMY_DEFENSE or c.pending_attack == null or c._resolved_hits.is_empty():
				_finish(c.boss.hp == _hp_before - _expected, "chain dealt %d, expected %d" % [_hp_before - c.boss.hp, _expected])


## Open the first chest, equip its sword in the menu, then fight a Shade with it.
func chest_and_equip() -> void:
	match _step:
		0:
			if _in("field.tscn"):
				current_scene.player.position = current_scene.map.spawns("C")[2]  # the Sabre chest near the start
				_step = 1
				_wait = 0.2
		1:
			_press("ui_up")
			_step = 2
			_wait = 0.2
		2:
			if not _gs().owned_swords.has(&"sabre"):
				_finish(false, "chest did not give the sabre")
				return
			_press("menu")
			_step = 3
			_wait = 0.2
		3:
			if not _in("field.tscn") or not current_scene.is_menu_open():
				_finish(false, "menu did not open in the field")
				return
			_press("ui_down")  # from the equipped Longsword to the Sabre
			_step = 4
			_wait = 0.1
		4:
			_press("action")
			_press("menu")
			_step = 5
			_wait = 0.2
		5:
			current_scene.begin_encounter(&"e0", true)
			_step = 6
		6:
			if _in("battle.tscn"):
				var s: Battler = _gs().swordsman()
				_finish(s.weapon != null and s.weapon.id == &"sabre", "swordsman holds %s" % (s.weapon.id if s.weapon else "nothing"))
