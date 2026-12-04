extends SceneTree
## Regenerates the placeholder .tres content. Run:
## .godot-bin/godot --headless --path . -s res://tools/generate_content.gd





func _skill(id: String, name: String, cost: int, power: float, target: int, effect: int, timed: bool, desc: String, needs_sword := false) -> SkillData:
	var s := SkillData.new()
	s.requires_sword = needs_sword
	s.id = StringName(id)
	s.display_name = name
	s.description = desc
	s.sp_cost = cost
	s.power = power
	s.target = target
	s.effect = effect
	s.timed = timed
	_save(s, "res://data/skills/%s.tres" % id)
	return load("res://data/skills/%s.tres" % id)


func _char(id: String, name: String, hp: int, atk: int, def: int, spd: int, skills: Array, color: Color, sprite := "") -> void:
	var d := BattlerData.new()
	d.id = StringName(id)
	d.display_name = name
	d.max_hp = hp
	d.atk = atk
	d.def = def
	d.speed = spd
	d.skills.assign(skills)
	d.color = color
	d.sprite = sprite
	d.uses_swords = id == "ren"
	_save(d, "res://data/characters/%s.tres" % id)


func _attack(id: String, name: String, power: float, hits: Array, wide: bool, weight: int, text: String, folder := "warden_attacks") -> void:
	var a := BossAttack.new()
	a.id = StringName(id)
	a.display_name = name
	a.power = power
	a.hit_times = PackedFloat32Array(hits)
	a.party_wide = wide
	a.weight = weight
	a.telegraph_text = text
	_save(a, "res://data/bosses/%s/%s.tres" % [folder, id])


func _save(r: Resource, path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var err := ResourceSaver.save(r, path)
	if err != OK:
		push_error("save failed %s: %d" % [path, err])


func _initialize() -> void:
	var bash := _skill("shield_bash", "Shield Bash", 2, 1.4, SkillData.Target.ENEMY, SkillData.Effect.DAMAGE, true, "Slam the enemy with a shield for 1.4x damage. Timed: press as the ring closes.")
	var mend := _skill("mend", "Mend", 2, 0.35, SkillData.Target.ALLY, SkillData.Effect.HEAL, false, "Heal one ally for 35% of their max HP.")
	var light := _skill("revive_light", "Revive Light", 4, 0.3, SkillData.Target.ALLY_KO, SkillData.Effect.REVIVE, false, "Revive a knocked-out ally with 30% of their max HP.")
	var twin := _skill("twin_cut", "Twin Cut", 3, 1.8, SkillData.Target.ENEMY, SkillData.Effect.DAMAGE, true, "Two quick slashes for 1.8x damage. Timed: press as the ring closes.", true)
	var flare := _skill("flare", "Flare", 3, 2.0, SkillData.Target.ENEMY, SkillData.Effect.DAMAGE, true, "A burst of flame for 2.0x damage. Timed: press as the ring closes.")
	var rally := _skill("rally", "Rally", 3, 0.2, SkillData.Target.ALL_ALLIES, SkillData.Effect.HEAL, false, "Heal every active ally for 20% of their max HP.")
	var pierce := _skill("pierce", "Pierce", 2, 1.5, SkillData.Target.ENEMY, SkillData.Effect.DAMAGE, true, "A precise thrust for 1.5x damage. Timed: press as the ring closes.")

	_char("kael", "Lancer", 140, 18, 14, 9, [bash], Color("#8a6bd1"), "shield_lance")
	_char("mira", "Cook", 95, 16, 8, 12, [mend, light], Color("#e8963a"), "cook")
	_char("ren", "Swordsman", 100, 22, 9, 14, [twin], Color("#4a7bd1"), "swordsman")
	_char("tess", "Gunblade", 90, 24, 7, 10, [flare], Color("#3fb3c8"), "gunblade")
	_char("oda", "Musician", 130, 19, 13, 8, [rally], Color("#3fb36b"))
	_char("vey", "Gambler", 85, 20, 8, 15, [pierce], Color("#d9534f"))

	var w := BattlerData.new()
	w.id = &"warden"
	w.display_name = "The Warden"
	w.max_hp = 600
	w.atk = 26
	w.def = 10
	w.speed = 11
	w.color = Color("#6b6b7a")
	w.sprite = "warden"
	_save(w, "res://data/bosses/warden.tres")

	_attack("crushing_swing", "Crushing Swing", 1.6, [1.2], false, 3, "The Warden raises its hammer...")
	_attack("flurry", "Flurry", 0.6, [0.6, 0.9, 1.2], false, 3, "The Warden readies a flurry!")
	_attack("shockwave", "Shockwave", 1.0, [1.5], true, 2, "The ground trembles...")
	var s := BattlerData.new()
	s.id = &"shade"
	s.display_name = "Shade"
	s.max_hp = 140
	s.atk = 18
	s.def = 6
	s.speed = 10
	s.color = Color("#5b3f7a")
	s.sprite = "shade"
	_save(s, "res://data/bosses/shade.tres")
	_attack("shade_lunge", "Lunge", 1.2, [0.9], false, 3, "The Shade coils to lunge...", "shade_attacks")
	_attack("shade_twin_slash", "Twin Slash", 0.7, [0.7, 1.0], false, 2, "The Shade raises both claws!", "shade_attacks")
	print("content generated")
	quit(0)
