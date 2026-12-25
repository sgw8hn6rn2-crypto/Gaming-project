extends Control
## Action menu: Attack, Skill, Item, Swap, with sub-menus for targets.
## Up/down to move, action or accept to confirm, cancel to go back.

signal attack_chosen
signal skill_chosen(skill: SkillData, target: Battler)
signal item_chosen(item_id: String, target: Battler)
signal swap_chosen(active_idx: int, bench_idx: int)
## The highlighted entry's description, for the battle dialogue box.
signal described(text: String)

enum Mode { MAIN, SKILL, ITEM, TARGET, SWAP_OUT, SWAP_IN }

const ITEM_NAMES := { "potion": "Potion", "revive": "Revive Tonic" }
const ITEM_DESCRIPTIONS := {
	"potion": "Potion: restores 40% of one ally's max HP. Uses the turn.",
	"revive": "Revive Tonic: brings a knocked-out ally back with 25% HP. Uses the turn.",
}
const MAIN_DESCRIPTIONS := {
	"attack": "A basic attack. Press as the ring closes for bonus damage. +1 SP.",
	"skill": "Use a skill. Skills cost SP.",
	"item": "Use an item from the party's bag.",
	"swap": "Swap an active member with the bench. Free, once per turn.",
}

var ctrl: BattleController
var mode: Mode = Mode.MAIN
var cursor := 0
var _entries: Array = []  # [{ "label": String, "enabled": bool, "value": Variant }]
var _pending_skill: SkillData
var _pending_item := ""
var _swap_out_idx := -1
var _active := false


func open(controller: BattleController) -> void:
	ctrl = controller
	_active = true
	_set_mode(Mode.MAIN)
	show()


func close() -> void:
	_active = false
	hide()


func _unhandled_input(event: InputEvent) -> void:
	if not _active or not visible:
		return
	if event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("ui_down"):
		_move(1)
	elif event.is_action_pressed("action") or event.is_action_pressed("ui_accept"):
		_confirm()
	elif event.is_action_pressed("cancel"):
		_back()
	else:
		return
	get_viewport().set_input_as_handled()


func _move(d: int) -> void:
	if _entries.is_empty():
		return
	cursor = wrapi(cursor + d, 0, _entries.size())
	_describe()
	queue_redraw()


func current_description() -> String:
	if _entries.is_empty() or cursor >= _entries.size():
		return ""
	return _entries[cursor].get("desc", "")


func _describe() -> void:
	described.emit(current_description())


func _back() -> void:
	match mode:
		Mode.SKILL, Mode.ITEM, Mode.SWAP_OUT:
			_set_mode(Mode.MAIN)
		Mode.TARGET:
			_set_mode(Mode.SKILL if _pending_skill else Mode.ITEM)
		Mode.SWAP_IN:
			_set_mode(Mode.SWAP_OUT)


func _confirm() -> void:
	if _entries.is_empty():
		return
	var e: Dictionary = _entries[cursor]
	if not e["enabled"]:
		return
	match mode:
		Mode.MAIN:
			match e["value"]:
				"attack":
					close()
					attack_chosen.emit()
				"skill":
					_set_mode(Mode.SKILL)
				"item":
					_set_mode(Mode.ITEM)
				"swap":
					_set_mode(Mode.SWAP_OUT)
		Mode.SKILL:
			_pending_skill = e["value"]
			_pending_item = ""
			match _pending_skill.target:
				SkillData.Target.ENEMY:
					close()
					skill_chosen.emit(_pending_skill, ctrl.boss)
				SkillData.Target.ALL_ALLIES:
					close()
					skill_chosen.emit(_pending_skill, ctrl.actor)
				_:
					_set_mode(Mode.TARGET)
		Mode.ITEM:
			_pending_item = e["value"]
			_pending_skill = null
			_set_mode(Mode.TARGET)
		Mode.TARGET:
			close()
			if _pending_skill:
				skill_chosen.emit(_pending_skill, e["value"])
			else:
				item_chosen.emit(_pending_item, e["value"])
		Mode.SWAP_OUT:
			_swap_out_idx = e["value"]
			_set_mode(Mode.SWAP_IN)
		Mode.SWAP_IN:
			swap_chosen.emit(_swap_out_idx, e["value"])
			_set_mode(Mode.MAIN)


func _set_mode(m: Mode) -> void:
	mode = m
	cursor = 0
	_entries = []
	var actor := ctrl.actor
	match m:
		Mode.MAIN:
			_entries = [
				{ "label": "Attack", "enabled": true, "value": "attack", "desc": MAIN_DESCRIPTIONS["attack"] },
				{ "label": "Skill", "enabled": not actor.data.skills.is_empty(), "value": "skill", "desc": MAIN_DESCRIPTIONS["skill"] },
				{ "label": "Item", "enabled": true, "value": "item", "desc": MAIN_DESCRIPTIONS["item"] },
				{ "label": "Swap", "enabled": not ctrl.party.swap_used, "value": "swap", "desc": MAIN_DESCRIPTIONS["swap"] if not ctrl.party.swap_used else "Already swapped this turn." },
			]
		Mode.SKILL:
			for s in actor.data.skills:
				var no_sword: bool = s.requires_sword and actor.weapon == null
				_entries.append({ "label": "%s (%d SP)" % [s.display_name, s.sp_cost], "enabled": actor.sp >= s.sp_cost and not no_sword, "value": s, "desc": "Needs a sword." if no_sword else s.description })
		Mode.ITEM:
			for id in ctrl.items:
				_entries.append({ "label": "%s x%d" % [ITEM_NAMES.get(id, id), ctrl.items[id]], "enabled": ctrl.items[id] > 0, "value": id, "desc": ITEM_DESCRIPTIONS.get(id, "") })
		Mode.TARGET:
			var want_ko := (_pending_skill and _pending_skill.target == SkillData.Target.ALLY_KO) or _pending_item == "revive"
			for b in ctrl.party.active:
				_entries.append({ "label": "%s %d/%d" % [b.data.display_name, b.hp, b.data.max_hp], "enabled": b.is_ko() == want_ko, "value": b, "desc": "Target %s (%d/%d HP)." % [b.data.display_name, b.hp, b.data.max_hp] })
		Mode.SWAP_OUT:
			for i in ctrl.party.active.size():
				var b := ctrl.party.active[i]
				_entries.append({ "label": "Out: %s" % b.data.display_name, "enabled": b != actor, "value": i, "desc": ("%s cannot swap out on their own turn." % b.data.display_name) if b == actor else "Send %s to the bench (%d/%d HP)." % [b.data.display_name, b.hp, b.data.max_hp] })
		Mode.SWAP_IN:
			for i in ctrl.party.bench.size():
				var b := ctrl.party.bench[i]
				_entries.append({ "label": "In: %s %d" % [b.data.display_name, b.hp], "enabled": not b.is_ko(), "value": i, "desc": "Bring in %s (%d/%d HP, %d SP)." % [b.data.display_name, b.hp, b.data.max_hp, b.sp] })
	_describe()
	queue_redraw()


func _draw() -> void:
	if ctrl == null:
		return
	var font := get_theme_default_font()
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.08, 0.08, 0.12, 0.9))
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.6, 0.6, 0.7), false, 1.0)
	var first := maxi(0, cursor - 4)
	for i in range(first, mini(_entries.size(), first + 5)):
		var e: Dictionary = _entries[i]
		var y := 3.0 + (i - first) * 10.0
		var col := Color.WHITE if e["enabled"] else Color(0.45, 0.45, 0.5)
		if i == cursor:
			draw_string(font, Vector2(3, y + 8), ">", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.YELLOW)
		draw_string(font, Vector2(11, y + 8), e["label"], HORIZONTAL_ALIGNMENT_LEFT, size.x - 13, 8, col)
