extends Control
## Battle view. Draws placeholder art, measures button timing against its own
## clock and feeds press deltas to BattleController.

signal finished(victory: bool)

const ATTACK_IMPACT := 0.5           # seconds from prompt start to impact
const ATTACK_LATE_LIMIT := 0.4       # no press by impact + this = no press
const DEFENSE_RESOLVE_AFTER := DefenseInput.RESOLVE_AFTER  # judge each hit this long after it lands
const SQUARE_LEAD := 0.6             # the defense square starts closing this long before each hit
const END_DELAY := 1.6
const DEBUG_LOSS_PRESETS := [0, 4, 11, 21]
const DEFENSE_HINT := "Z parry   X dodge   hold C block"
const FIELD_SCENE := "res://scenes/field/field.tscn"
const TITLE_SCENE := "res://scenes/title/title.tscn"
const DEFEAT_SCENE := "res://scenes/defeat/defeat.tscn"

enum Mode { NONE, ATTACK_TIMING, DEFENSE, ENDED }

# Layout at 480x270: boss on the left, party on the right, a wide gap between.
const FLOOR_Y := 112.0
const FLOOR_H := 26.0
const BOSS_RECT := Rect2(50, 28, 72, 84)
const SLOT_ORIGIN := Vector2(300, 80)
## Box between the stage and the HP/menu panels where battle dialogue shows.
const DIALOGUE_RECT := Rect2(4, 144, 472, 32)
const SLOT_SIZE := Vector2(22, 32)
const SLOT_STEP := 42.0
## The acting character moves to this spot in front of (left of) the line.
const FRONT_X := 252.0
const STEP_SPEED := 420.0  # pixels per second when moving between spots

var ctrl: BattleController
var encounter: Encounter
## Tests turn this off to start the battle immediately.
var play_intro := true
var _intro
## Squares flying to the enemy during a chain parry: [{ "pos": Vector2, "color": Color }]
var _flyers: Array = []
const CHAIN_FLY_TIME := 0.22
const CHAIN_GAP := 0.08
var party: Party
var boss: Battler

var _mode: Mode = Mode.NONE
var _t0 := 0.0
var _attack_press := -1.0
var _defense: DefenseInput
var _hit_sampled: Array[bool] = []
var _hit_resolved: Array[bool] = []
var _flash: Dictionary = {}  # Battler -> seconds left
var _pos_x: Dictionary = {}  # Battler -> drawn x (animates toward its spot)
var _strikes: Dictionary = {}  # Battler -> time its strike dash starts (Anim timing)
var _boss_offset := Vector2.ZERO
var _debug_preset := 0
var _victory_wait := false

var _timeline
var _panel
var _menu
var _prompt
var _message: Label
var _hint: Label


func _ready() -> void:
	var t := Theme.new()
	t.default_font_size = 8
	theme = t

	_timeline = _add_ui("res://scenes/battle/ui/timeline_bar.gd", Rect2(0, 0, Screen.W, 14))
	_panel = _add_ui("res://scenes/battle/ui/party_panel.gd", Rect2(190, 184, 286, 82))
	_menu = _add_ui("res://scenes/battle/ui/action_menu.gd", Rect2(4, 184, 180, 82))
	_prompt = _add_ui("res://scenes/battle/ui/timing_prompt.gd", Rect2(Vector2.ZERO, Screen.SIZE))
	_prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_message = _add_label(Rect2(DIALOGUE_RECT.position + Vector2(6, 4), Vector2(DIALOGUE_RECT.size.x - 12, 24)), HORIZONTAL_ALIGNMENT_CENTER)
	_message.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint = _add_label(Rect2(0, 16, Screen.W - 4, 10), HORIZONTAL_ALIGNMENT_RIGHT)
	_hint.modulate = Color(1, 1, 1, 0.6)
	_menu.hide()
	_menu.attack_chosen.connect(func() -> void: ctrl.choose_attack())
	_menu.skill_chosen.connect(_on_skill_chosen)
	_menu.item_chosen.connect(_on_item_chosen)
	_menu.swap_chosen.connect(_on_swap_chosen)
	_menu.described.connect(func(text: String) -> void: _message.text = text)

	encounter = GameState.encounter if GameState.encounter else Content.encounter(&"warden")
	party = GameState.get_party()
	party.reset_for_battle()
	boss = Battler.new(encounter.enemy)
	var art: Array = party.all_members().map(func(m: Battler) -> String: return m.data.sprite)
	art.append(boss.data.sprite)
	Content.warm_sprites(art)
	SwordArt.warm()
	var start_hp: int = GameState.pending_boss_start_hp if encounter.is_boss else -1
	GameState.pending_boss_start_hp = -1
	var striker: Battler = GameState.field_leader()
	ctrl = BattleController.new(party, boss, encounter.attacks, randi(), start_hp, GameState.advantage, GameState.items, striker)
	ctrl.phase_changed.connect(_on_phase_changed)
	ctrl.actor_changed.connect(func(_a: Battler) -> void: _refresh())
	ctrl.damage_dealt.connect(_on_damage)
	ctrl.healed.connect(_on_healed)
	ctrl.enemy_attack_started.connect(_on_enemy_attack)
	ctrl.swapped.connect(func(_o: Battler, _i: Battler) -> void: _refresh())
	ctrl.battle_ended.connect(_on_battle_ended)
	ctrl.chain_parry.connect(_on_chain_parry)
	ctrl.hold_for_chain = play_intro
	_debug_preset = DEBUG_LOSS_PRESETS.find(GameState.loss_assist.losses(encounter.id))
	_refresh()
	if play_intro:
		_ensure_intro()
		_intro.finished.connect(_begin, CONNECT_ONE_SHOT)
		match GameState.advantage:
			BattleController.Advantage.PARTY:
				_intro.play("first_strike", striker.data, "FIRST STRIKE!")
			BattleController.Advantage.ENEMY:
				_intro.play("ambush", boss.data, "AMBUSH!")
			_:
				_intro.play("battle", boss.data, boss.data.display_name.to_upper())
	else:
		_begin()


func _ensure_intro() -> void:
	if _intro == null:
		_intro = _add_ui("res://scenes/battle/ui/intro_comic.gd", Rect2(Vector2.ZERO, Screen.SIZE))


## Chain parry: comic panel with every parrying character, then each one dashes
## to the enemy in turn and lands a hit, then the battle continues.
func _on_chain_parry(hits: Array) -> void:
	if not ctrl.hold_for_chain:
		return
	_prompt.square_progresses.clear()
	_ensure_intro()
	_intro.sprites = hits.map(func(h: Dictionary) -> BattlerData: return h["attacker"].data)
	move_child(_intro, get_child_count() - 1)  # above floating damage text
	_intro.play("chain_parry", null, "CHAIN PARRY!")
	await _intro.finished
	for i in hits.size():
		if not is_inside_tree() or ctrl.is_over():
			break
		var attacker: Battler = hits[i]["attacker"]
		var flyer := { "pos": _anchor_for(attacker) + Vector2(0, 20), "color": attacker.data.color }
		_flyers.append(flyer)
		var target := BOSS_RECT.get_center()
		var start: Vector2 = flyer["pos"]
		var t := 0.0
		while t < CHAIN_FLY_TIME:
			await get_tree().process_frame
			t += get_process_delta_time()
			flyer["pos"] = start.lerp(target, clampf(t / CHAIN_FLY_TIME, 0.0, 1.0))
		_flyers.erase(flyer)
		ctrl.chain_hit(i)
		await get_tree().create_timer(CHAIN_GAP).timeout
	ctrl.resume()


## Starts the turn order once the intro (if any) is over.
func _begin() -> void:
	ctrl.start()
	if ctrl.opening_damage > 0:
		_float_text(_anchor_for(boss), "FIRST STRIKE! %d" % ctrl.opening_damage, Color.YELLOW)
	elif GameState.advantage == BattleController.Advantage.ENEMY:
		_float_text(Vector2(Screen.W / 2.0, 60), "AMBUSHED!", Color("#ff8a80"))
	_refresh()


func _add_ui(script_path: String, r: Rect2) -> Control:
	var c := Control.new()
	c.set_script(load(script_path))
	c.position = r.position
	c.size = r.size
	add_child(c)
	return c


func _add_label(r: Rect2, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = r.position
	l.size = r.size
	l.horizontal_alignment = align
	add_child(l)
	return l


func _now() -> float:
	return Time.get_ticks_usec() / 1_000_000.0


# --- Controller events -----------------------------------------------------

func _on_phase_changed(p: BattleController.Phase) -> void:
	match p:
		BattleController.Phase.PLAYER_CHOOSE:
			_mode = Mode.NONE
			_message.text = "%s's turn" % ctrl.actor.data.display_name
			_hint.text = ""
			_menu.open(ctrl)
		BattleController.Phase.PLAYER_TIMING:
			_mode = Mode.ATTACK_TIMING
			_t0 = _now()
			# Dash in so the blow lands exactly as the timing ring closes.
			_strikes[ctrl.actor] = _t0 + ATTACK_IMPACT - Anim.DASH
			_attack_press = -1.0
			_message.text = "Press when the ring closes!"
		BattleController.Phase.ENEMY_DEFENSE:
			_menu.close()
	_refresh()


func _on_enemy_attack(attack: BossAttack, targets: Array) -> void:
	_mode = Mode.DEFENSE
	# Hit times count from the end of the warning blink.
	_t0 = _now() + Tuning.DEFENSE_WARNING
	var n := attack.hit_times.size()
	_defense = DefenseInput.new(attack.hit_times)
	_hit_sampled = []
	_hit_resolved = []
	for i in n:
		_hit_sampled.append(false)
		_hit_resolved.append(false)
	_message.text = attack.telegraph_text if attack.telegraph_text != "" else attack.display_name
	_hint.text = DEFENSE_HINT
	_refresh()


func _on_damage(target: Battler, amount: int, label: String) -> void:
	var text := str(amount) if amount > 0 else "0"
	if label != "":
		text = "%s %s" % [label, text] if amount > 0 else label
	_float_text(_anchor_for(target), text, Color.WHITE if target == boss else Color("#ff8a80"))
	_flash[target] = 0.15
	_refresh()


func _on_healed(target: Battler, amount: int) -> void:
	_float_text(_anchor_for(target), "+%d" % amount, Color("#69f0ae"))
	_refresh()


func _on_battle_ended(victory: bool) -> void:
	_mode = Mode.ENDED
	_menu.close()
	_prompt.ring_progress = -1.0
	_prompt.square_progresses.clear()
	_hint.text = ""
	var name := boss.data.display_name
	if victory:
		if encounter.is_boss:
			GameState.loss_assist.record_victory(encounter.id)
		_message.text = "%s is defeated!" % name
	else:
		if encounter.is_boss:
			GameState.loss_assist.record_loss(encounter.id, boss.hp, boss.data.max_hp)
		_message.text = "Your party has fallen..."
	GameState.finish_battle(victory)
	_refresh()
	await get_tree().create_timer(END_DELAY).timeout
	finished.emit(victory)
	if victory:
		var reward := ""
		if GameState.last_reward != &"":
			reward = "  Obtained %s!" % Content.sword(GameState.last_reward).display_name
		_message.text = ("Area cleared!" if encounter.is_boss else "Victory!") + reward + "  Press action."
		_victory_wait = true
	else:
		_change_scene(DEFEAT_SCENE)


func _change_scene(path: String) -> void:
	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file(path)
	else:
		get_tree().reload_current_scene()


# --- Menu events -----------------------------------------------------------

func _on_skill_chosen(skill: SkillData, target: Battler) -> void:
	if not ctrl.choose_skill(skill, target):
		_menu.open(ctrl)


func _on_item_chosen(item_id: String, target: Battler) -> void:
	if not ctrl.choose_item(item_id, target):
		_menu.open(ctrl)


func _on_swap_chosen(active_idx: int, bench_idx: int) -> void:
	ctrl.swap(active_idx, bench_idx)
	_message.text = "%s's turn" % ctrl.actor.data.display_name
	_menu.open(ctrl)
	_refresh()


# --- Input and timing ------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("debug_losses"):
		_debug_preset = (_debug_preset + 1) % DEBUG_LOSS_PRESETS.size()
		var n: int = DEBUG_LOSS_PRESETS[_debug_preset]
		GameState.loss_assist.debug_set_losses(encounter.id, n)
		_float_text(Vector2(Screen.W / 2.0, 24), "DEBUG: %s losses = %d" % [encounter.id, n], Color.ORANGE)
		get_viewport().set_input_as_handled()
		return
	if event.is_action_released("block"):
		if _mode == Mode.DEFENSE and _defense:
			_defense.release()
		return
	if event.is_echo():
		return
	if _mode == Mode.DEFENSE:
		var move := _move_for(event)
		if move >= 0:
			var t := _now()
			if t >= _t0:  # presses during the warning blink are ignored
				_defense.press(t - _t0, move)
			get_viewport().set_input_as_handled()
		return
	if not event.is_action_pressed("action"):
		return
	var now := _now()
	match _mode:
		Mode.ATTACK_TIMING:
			if _attack_press < 0.0:
				_attack_press = now
		Mode.ENDED:
			if _victory_wait:
				_victory_wait = false
				get_viewport().set_input_as_handled()
				_change_scene(TITLE_SCENE if encounter.is_boss else FIELD_SCENE)
				return
	get_viewport().set_input_as_handled()


## Which defense a button press means, or -1 if it is not a defense button.
func _move_for(event: InputEvent) -> int:
	if event.is_action_pressed("action"):
		return TimingJudge.Move.PARRY
	if event.is_action_pressed("dodge"):
		return TimingJudge.Move.DODGE
	if event.is_action_pressed("block"):
		return TimingJudge.Move.BLOCK
	return -1


func _process(delta: float) -> void:
	_update_steps(delta)
	for b in _flash.keys():
		_flash[b] -= delta
		if _flash[b] <= 0.0:
			_flash.erase(b)
	var now := _now()
	match _mode:
		Mode.ATTACK_TIMING:
			_process_attack(now)
		Mode.DEFENSE:
			_process_defense(now)
		_:
			_prompt.ring_progress = -1.0
			_prompt.square_progresses.clear()
			_boss_offset = Vector2.ZERO
	queue_redraw()


func _process_attack(now: float) -> void:
	var impact := _t0 + ATTACK_IMPACT
	_prompt.ring_center = BOSS_RECT.get_center()
	_prompt.ring_progress = (now - _t0) / ATTACK_IMPACT
	if _attack_press >= 0.0 and now >= impact:
		_mode = Mode.NONE
		_prompt.ring_progress = -1.0
		ctrl.resolve_player_timing(_attack_press - impact)
	elif now >= impact + ATTACK_LATE_LIMIT:
		_mode = Mode.NONE
		_prompt.ring_progress = -1.0
		ctrl.resolve_player_timing(INF)


func _process_defense(now: float) -> void:
	var attack := ctrl.pending_attack
	if attack == null:
		return
	var next_hit := INF
	for i in attack.hit_times.size():
		var hit_t := _t0 + attack.hit_times[i]
		if not _hit_sampled[i] and now >= hit_t:
			_hit_sampled[i] = true
			_defense.sample(i)
		if not _hit_resolved[i]:
			if hit_t > now:
				next_hit = minf(next_hit, hit_t)
			if now >= hit_t + DEFENSE_RESOLVE_AFTER:
				_hit_resolved[i] = true
				var r := _defense.result(i)
				ctrl.resolve_enemy_hit(i, r["move"], r["delta"], r["held"], r["carried"])
				return  # the controller may have started a new turn
	# Every upcoming hit gets its own square with the full lead time, so on
	# multi-hit attacks the next square is already closing in.
	_prompt.square_progresses.clear()
	for i in attack.hit_times.size():
		var until := _t0 + attack.hit_times[i] - now
		if until >= 0.0 and until <= SQUARE_LEAD:
			_prompt.square_progresses.append(1.0 - until / SQUARE_LEAD)
	_prompt.square_centers.clear()
	for t in ctrl.pending_targets:
		var i := party.active.find(t)
		if i >= 0 and not (t as Battler).is_ko():
			_prompt.square_centers.append(_drawn_slot_rect(i).get_center())
	# Wind-up: lean back as the next hit approaches, then lunge.
	if is_inf(next_hit):
		_boss_offset = Vector2(10, 0)
	else:
		var k := clampf(1.0 - (next_hit - now) / 0.6, 0.0, 1.0)
		_boss_offset = Vector2(-6.0 * k, -2.0 * k)


# --- Drawing ---------------------------------------------------------------

func _slot_rect(i: int) -> Rect2:
	return Rect2(SLOT_ORIGIN + Vector2(i * SLOT_STEP, 0), SLOT_SIZE)


## Where active member i is drawn, including the move to the front spot.
func _drawn_slot_rect(i: int) -> Rect2:
	var r := _slot_rect(i)
	return Rect2(Vector2(_pos_x.get(party.active[i], r.position.x), r.position.y), r.size)


## On a party member's turn they move to the front spot and the others slide
## over to close the gap. Otherwise everyone returns to their own slot.
func _spot_targets() -> Dictionary:
	var targets := {}
	var player_turn := ctrl.phase == BattleController.Phase.PLAYER_CHOOSE or ctrl.phase == BattleController.Phase.PLAYER_TIMING
	var acting: Battler = ctrl.actor if player_turn and party.active.has(ctrl.actor) else null
	var k := 0
	for i in party.active.size():
		var b := party.active[i]
		if b == acting:
			targets[b] = FRONT_X
		else:
			targets[b] = _slot_rect(k if acting else i).position.x
			k += 1
	return targets


func _update_steps(delta: float) -> void:
	if ctrl == null:
		return
	var targets := _spot_targets()
	for b in targets:
		var target: float = targets[b]
		_pos_x[b] = move_toward(_pos_x.get(b, target), target, STEP_SPEED * delta)


func _anchor_for(b: Battler) -> Vector2:
	if b == boss:
		return BOSS_RECT.get_center() + Vector2(0, -30)
	var i := party.active.find(b)
	if i >= 0:
		var r := _drawn_slot_rect(i)
		return Vector2(r.get_center().x, r.position.y - 4)
	return Vector2(330, 190)


func _refresh() -> void:
	if ctrl == null:
		return
	var current: Battler = ctrl.actor
	_timeline.show_order(ctrl.timeline.preview(6), current)
	_panel.refresh(party, current if current != boss else null)
	queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Screen.SIZE), Color("#1b1b26"))
	draw_rect(Rect2(0, FLOOR_Y, Screen.W, FLOOR_H), Color("#24243a"))
	draw_rect(DIALOGUE_RECT, Color("#11111c"))
	draw_rect(DIALOGUE_RECT, Color(0.6, 0.6, 0.7), false, 1.0)
	if ctrl == null:
		return
	var font := get_theme_default_font()
	# Boss: its art faces east (toward the party), standing on the floor.
	var br := Rect2(BOSS_RECT.position + _boss_offset, BOSS_RECT.size)
	var boss_tex := Content.sprite_texture(boss.data.sprite, "south-east")
	var now := _now()
	if not boss.is_ko():
		if boss_tex:
			var bpos := Vector2(br.get_center().x - boss_tex.get_width() / 2.0, FLOOR_Y + 2 - boss_tex.get_height()) + _boss_offset * Vector2(1, 0)
			# Idle: the Warden heaves slowly, smaller foes float.
			var floaty := 2.0 if boss_tex.get_height() < 64 else 1.0
			bpos.y += Anim.idle_bob(now, 0.3, 1.4) * floaty
			draw_texture(boss_tex, bpos.round(), Color(4, 4, 4) if _flash.has(boss) else Color.WHITE)
		else:
			draw_rect(br, Color.WHITE if _flash.has(boss) else boss.data.color)
			draw_rect(Rect2(br.position + Vector2(10, 14), Vector2(8, 6)), Color("#ff5252"))
			draw_rect(Rect2(br.position + Vector2(36, 14), Vector2(8, 6)), Color("#ff5252"))
	draw_string(font, Vector2(BOSS_RECT.position.x, BOSS_RECT.position.y - 6), boss.data.display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	var pct := float(boss.hp) / boss.data.max_hp
	var hp_y := FLOOR_Y + 6
	draw_rect(Rect2(BOSS_RECT.position.x, hp_y, BOSS_RECT.size.x, 4), Color(0.2, 0.2, 0.2))
	draw_rect(Rect2(BOSS_RECT.position.x, hp_y, BOSS_RECT.size.x * pct, 4), Color("#ef5350"))
	draw_string(font, Vector2(BOSS_RECT.end.x + 4, hp_y + 5), "%d/%d" % [boss.hp, boss.data.max_hp], HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.8, 0.8, 0.8))
	# Party: art faces west (toward the enemy). The slot rect marks the feet.
	for i in party.active.size():
		var b := party.active[i]
		var r := _drawn_slot_rect(i)
		var tex := Content.sprite_texture(b.data.sprite, "south-west")
		var body := Rect2(r.get_center().x - 16, r.end.y - 44, 32, 44) if tex else r
		if tex:
			var mod := Color.WHITE
			if b.is_ko():
				mod = Color(0.35, 0.35, 0.4, 0.6)
			elif _flash.has(b):
				mod = Color(4, 4, 4)
			# Strike: dash to the enemy, swing, spring back. Otherwise breathe.
			var e: float = now - _strikes[b] if _strikes.has(b) else -1.0
			if e > Anim.TOTAL:
				_strikes.erase(b)
			# Cut-out animation frames when the character has them (else the
			# whole sprite bobs).
			var idle_frames := Content.anim_frames(b.data.sprite, "idle")
			var strike_frames := Content.anim_frames(b.data.sprite, "strike")
			var sf := Anim.strike_frame(e, strike_frames.size())
			if sf >= 0:
				tex = strike_frames[sf]
			elif not idle_frames.is_empty() and not b.is_ko():
				tex = idle_frames[Anim.idle_frame(now, i * 0.37, idle_frames.size())]
			var pos := Vector2(r.get_center().x - tex.get_width() / 2.0, r.end.y + 2 - tex.get_height())
			var reach := Anim.strike_reach(e)
			pos.x = lerpf(pos.x, BOSS_RECT.end.x - 4.0, reach)
			if reach == 0.0 and not b.is_ko() and idle_frames.is_empty():
				pos.y += Anim.idle_bob(now, i * 1.7)
			body = Rect2(r.get_center().x - 16 + (pos.x - (r.get_center().x - tex.get_width() / 2.0)), r.end.y - 44, 32, 44)
			var view := "south-west"
			var swing := Anim.swing_angle(e)
			if b.weapon and SwordArt.behind_body(view):
				SwordArt.draw_in_hand(self, b.weapon.id, view, pos + Vector2((tex.get_width() - 48) / 2.0, 0), mod, swing)
			draw_texture(tex, pos.round(), mod)
			if b.weapon and not SwordArt.behind_body(view):
				SwordArt.draw_in_hand(self, b.weapon.id, view, pos + Vector2((tex.get_width() - 48) / 2.0, 0), mod, swing)
			if Anim.slash_visible(e):
				Anim.draw_slash(self, BOSS_RECT.get_center() + Vector2(10, 0), true, (e - Anim.DASH) / Anim.HOLD, 28.0)
		else:
			var col := b.data.color
			if b.is_ko():
				col = Color(0.3, 0.3, 0.3)
				body = Rect2(r.position + Vector2(-4, r.size.y - 8), Vector2(r.size.y, 8))
			if _flash.has(b):
				col = Color.WHITE
			draw_rect(body, col)
		if b == ctrl.actor and ctrl.phase != BattleController.Phase.ENEMY_DEFENSE:
			var top := Vector2(body.get_center().x, body.position.y - 6)
			draw_colored_polygon(PackedVector2Array([top + Vector2(-4, -5), top + Vector2(4, -5), top]), Color.YELLOW)
		if _mode == Mode.DEFENSE and ctrl.pending_targets.has(b):
			var blink := int(Time.get_ticks_msec() / 120) % 2 == 0
			if blink:
				draw_rect(body.grow(3), Color("#ff5252"), false, 1.0)
		draw_string(font, Vector2(r.get_center().x - 30, FLOOR_Y + 12), b.data.display_name, HORIZONTAL_ALIGNMENT_CENTER, 60, 8, Color.WHITE)
	_draw_flyers()


func _draw_flyers() -> void:
	for f in _flyers:
		var r := Rect2(f["pos"] - Vector2(8, 8), Vector2(16, 16))
		draw_rect(r, f["color"])
		draw_rect(r, Color.WHITE, false, 1.0)


func _float_text(pos: Vector2, text: String, col: Color) -> void:
	var l := Label.new()
	l.text = text
	l.modulate = col
	l.size = Vector2(120, 10)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = pos - Vector2(60, 6)
	add_child(l)
	var tw := create_tween()
	tw.tween_property(l, "position:y", l.position.y - 14, 0.8)
	tw.parallel().tween_property(l, "modulate:a", 0.0, 0.8).set_delay(0.3)
	tw.tween_callback(l.queue_free)
