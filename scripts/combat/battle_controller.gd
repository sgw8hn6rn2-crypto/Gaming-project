class_name BattleController
extends RefCounted
## The fight's state machine. Has no nodes: the view measures button timing
## and passes press deltas in seconds (INF = no press).

## STARTING: before start() (for example while the battle intro plays).
enum Phase { PLAYER_CHOOSE, PLAYER_TIMING, ENEMY_DEFENSE, VICTORY, DEFEAT, STARTING }
## Who got the jump in the field. PARTY: struck the enemy first (opening
## damage and half-full gauges). ENEMY: the enemy ran into the party (it acts
## first).
enum Advantage { NONE, PARTY, ENEMY }

signal phase_changed(phase: Phase)
signal actor_changed(actor: Battler)
signal damage_dealt(target: Battler, amount: int, result_label: String)
signal healed(target: Battler, amount: int)
signal enemy_attack_started(attack: BossAttack, targets: Array)
signal swapped(outgoing: Battler, incoming: Battler)
signal battle_ended(victory: bool)
## A party-wide attack was perfectly parried. hits: [{ "attacker": Battler,
## "damage": int }], one per character who parried.
signal chain_parry(hits: Array)

const ATTACK_LABELS := {
	TimingJudge.AttackResult.PERFECT: "PERFECT!",
	TimingJudge.AttackResult.GOOD: "GOOD",
	TimingJudge.AttackResult.NORMAL: "",
}
const DEFENSE_LABELS := {
	TimingJudge.DefenseResult.PERFECT_PARRY: "PARRY!",
	TimingJudge.DefenseResult.DODGE: "DODGE",
	TimingJudge.DefenseResult.BLOCK: "BLOCK",
	TimingJudge.DefenseResult.GRAZE: "GRAZE",
	TimingJudge.DefenseResult.MISS: "",
	TimingJudge.DefenseResult.BROKEN: "BROKEN!",
}

var party: Party
var boss: Battler
var brain: BossBrain
var timeline: TurnTimeline
var phase: Phase = Phase.STARTING
var actor: Battler
var pending_attack: BossAttack
var pending_targets: Array = []
const DEFAULT_ITEMS := { "potion": 3, "revive": 2 }

## Shared with the caller when passed in, so items spent here stay spent.
var items: Dictionary

var _pending_power := 1.0
var _pending_is_basic := false
## Damage the party's first strike dealt before the battle began.
var opening_damage := 0
## The view sets this so a chain parry waits for its animation: the view calls
## chain_hit(i) for each hit and then resume(). Off: hits land at once.
var hold_for_chain := false
var _chain: Array = []
var _awaiting_resume := false
var _resolved_hits: Dictionary = {}


func _init(p: Party, b: Battler, attacks: Array[BossAttack], seed_value: int, boss_start_hp: int = -1, advantage: int = Advantage.NONE, shared_items: Dictionary = {}, striker: Battler = null) -> void:
	party = p
	items = shared_items if not shared_items.is_empty() else DEFAULT_ITEMS.duplicate()
	boss = b
	brain = BossBrain.new(attacks, seed_value)
	if boss_start_hp > 0:
		boss.hp = clampi(boss_start_hp, 1, boss.data.max_hp)
	match advantage:
		Advantage.PARTY:
			for m in party.active:
				m.gauge = Tuning.GAUGE_FULL * 0.5
			_apply_first_strike(striker)
		Advantage.ENEMY:
			boss.gauge = Tuning.GAUGE_FULL
	var order: Array[Battler] = party.active.duplicate()
	order.append(boss)
	timeline = TurnTimeline.new(order)


## The striker's (default: front living character's) normal attack lands
## before the battle. It never finishes the enemy, so there is always a fight.
func _apply_first_strike(striker: Battler) -> void:
	if striker == null or striker.is_ko():
		striker = null
		for m in party.active:
			if not m.is_ko():
				striker = m
				break
	if striker == null:
		return
	var dmg := DamageCalc.damage(striker.attack_power(), 1.0, 1.0, boss.data.def)
	opening_damage = mini(dmg, boss.hp - 1)
	boss.take_damage(opening_damage)


func start() -> void:
	_next_turn()


func is_over() -> bool:
	return phase == Phase.VICTORY or phase == Phase.DEFEAT


# --- Player side -----------------------------------------------------------

func choose_attack() -> void:
	if phase != Phase.PLAYER_CHOOSE:
		return
	_pending_power = 1.0
	_pending_is_basic = true
	_set_phase(Phase.PLAYER_TIMING)


func choose_skill(skill: SkillData, target: Battler) -> bool:
	if phase != Phase.PLAYER_CHOOSE or skill == null:
		return false
	if skill.requires_sword and actor.weapon == null:
		return false
	if actor.sp < skill.sp_cost or not _valid_skill_target(skill, target):
		return false
	actor.add_sp(-skill.sp_cost)
	match skill.effect:
		SkillData.Effect.DAMAGE:
			_pending_power = skill.power
			_pending_is_basic = false
			if skill.timed:
				_set_phase(Phase.PLAYER_TIMING)
			else:
				_hit_boss(TimingJudge.AttackResult.NORMAL)
				_end_party_turn()
		SkillData.Effect.HEAL:
			var targets: Array = party.living_active() if skill.target == SkillData.Target.ALL_ALLIES else [target]
			for t in targets:
				_heal(t, DamageCalc.heal_amount(t.data.max_hp, skill.power))
			_end_party_turn()
		SkillData.Effect.REVIVE:
			if target.revive(skill.power):
				healed.emit(target, target.hp)
			_end_party_turn()
	return true


func choose_item(item_id: String, target: Battler) -> bool:
	if phase != Phase.PLAYER_CHOOSE or items.get(item_id, 0) <= 0:
		return false
	if target == null or not party.active.has(target):
		return false
	match item_id:
		"potion":
			if target.is_ko():
				return false
			_heal(target, DamageCalc.heal_amount(target.data.max_hp, Tuning.POTION_HEAL_PCT))
		"revive":
			if not target.revive(Tuning.REVIVE_PCT):
				return false
			healed.emit(target, target.hp)
		_:
			return false
	items[item_id] -= 1
	_end_party_turn()
	return true


## Free swap. Stays in PLAYER_CHOOSE. The current actor cannot be swapped out,
## so a fresh bench character never acts the moment they come in.
func swap(active_idx: int, bench_idx: int) -> bool:
	if phase != Phase.PLAYER_CHOOSE:
		return false
	if active_idx >= 0 and active_idx < party.active.size() and party.active[active_idx] == actor:
		return false
	if not party.can_swap(active_idx, bench_idx):
		return false
	var outgoing := party.active[active_idx]
	var incoming := party.bench[bench_idx]
	party.swap(active_idx, bench_idx)
	timeline.replace(outgoing, incoming)
	swapped.emit(outgoing, incoming)
	return true


func resolve_player_timing(press_delta: float) -> void:
	if phase != Phase.PLAYER_TIMING:
		return
	var window := actor.weapon.window_mult if actor.weapon else 1.0
	_hit_boss(TimingJudge.judge_attack(press_delta, window))
	_end_party_turn()


# --- Enemy side ------------------------------------------------------------

## One judgment from the player's move and timing applies to every target.
func resolve_enemy_hit(hit_index: int, move: TimingJudge.Move, press_delta: float, held_at_hit: bool, carried_hold := false) -> void:
	if phase != Phase.ENEMY_DEFENSE or pending_attack == null:
		return
	if hit_index < 0 or hit_index >= pending_attack.hit_times.size():
		return
	if _resolved_hits.has(hit_index):
		return
	_resolved_hits[hit_index] = true
	var r := TimingJudge.judge_defense(move, press_delta, held_at_hit, carried_hold)
	# Party-wide + perfect parry = chain parry (every parrying character hits
	# back). Single-target perfect parry = one counter.
	var chain := pending_attack.party_wide and r == TimingJudge.DefenseResult.PERFECT_PARRY
	var countered := false
	var hits: Array = []
	for t in pending_targets:
		var target: Battler = t
		if target.is_ko():
			continue
		var dmg := DamageCalc.damage(boss.data.atk, pending_attack.power, TimingJudge.defense_mult(r), target.data.def)
		target.take_damage(dmg)
		damage_dealt.emit(target, dmg, DEFENSE_LABELS[r])
		if TimingJudge.grants_counter(r):
			target.add_sp(Tuning.SP_PER_PERFECT_PARRY)
			if chain:
				hits.append({ "attacker": target, "damage": DamageCalc.damage(target.attack_power(), 1.0, 1.0, boss.data.def) })
			elif not countered:
				countered = true
				var counter_mult := target.weapon.counter_mult if target.weapon else 1.0
				var c := DamageCalc.damage(target.attack_power(), 1.0, Tuning.COUNTER_MULT * counter_mult, boss.data.def)
				boss.take_damage(c)
				damage_dealt.emit(boss, c, "COUNTER")
	if not hits.is_empty():
		chain_parry.emit(hits)
		if hold_for_chain:
			_chain = hits
			_awaiting_resume = true
			return
		for i in hits.size():
			_land_chain_hit(hits[i])
	_after_damage()
	if is_over():
		return
	_advance_after_hit()


## Lands chain hit i (the view calls this as each attacker reaches the enemy).
func chain_hit(i: int) -> void:
	if i < 0 or i >= _chain.size() or is_over():
		return
	_land_chain_hit(_chain[i])
	_after_damage()


## Continues the battle after the chain animation.
func resume() -> void:
	if not _awaiting_resume:
		return
	_awaiting_resume = false
	_chain = []
	_after_damage()
	if not is_over():
		_advance_after_hit()


func _land_chain_hit(h: Dictionary) -> void:
	var dmg: int = h["damage"]
	boss.take_damage(dmg)
	damage_dealt.emit(boss, dmg, "CHAIN")


func _advance_after_hit() -> void:
	if pending_attack != null and _resolved_hits.size() >= pending_attack.hit_times.size():
		pending_attack = null
		pending_targets = []
		_next_turn()


# --- Internals -------------------------------------------------------------

func _next_turn() -> void:
	if is_over():
		return
	actor = timeline.next_actor()
	if actor == null:
		return
	actor_changed.emit(actor)
	if actor == boss:
		_begin_enemy_turn()
	else:
		party.begin_turn()
		_set_phase(Phase.PLAYER_CHOOSE)


func _begin_enemy_turn() -> void:
	var choice := brain.choose(party.active)
	pending_attack = choice["attack"]
	pending_targets = choice["targets"]
	_resolved_hits = {}
	if pending_targets.is_empty():
		pending_attack = null
		_next_turn()
		return
	_set_phase(Phase.ENEMY_DEFENSE)
	enemy_attack_started.emit(pending_attack, pending_targets)


func _hit_boss(r: TimingJudge.AttackResult) -> void:
	var perfect := actor.weapon.perfect_mult if actor.weapon else Tuning.ATTACK_PERFECT_MULT
	var dmg := DamageCalc.damage(actor.attack_power(), _pending_power, TimingJudge.attack_mult(r, perfect), boss.data.def)
	boss.take_damage(dmg)
	damage_dealt.emit(boss, dmg, ATTACK_LABELS[r])
	if _pending_is_basic:
		actor.add_sp(Tuning.SP_PER_ATTACK)


func _heal(target: Battler, amount: int) -> void:
	var done := target.heal(amount)
	healed.emit(target, done)


func _end_party_turn() -> void:
	party.bench_recover()
	_after_damage()
	if not is_over():
		_next_turn()


func _after_damage() -> void:
	if is_over():
		return  # the battle already ended; announce it only once
	if boss.is_ko():
		_set_phase(Phase.VICTORY)
		battle_ended.emit(true)
		return
	for pair in party.auto_fill():
		timeline.replace(pair[0], pair[1])
		swapped.emit(pair[0], pair[1])
	if party.is_wiped():
		_set_phase(Phase.DEFEAT)
		battle_ended.emit(false)


func _valid_skill_target(skill: SkillData, target: Battler) -> bool:
	match skill.target:
		SkillData.Target.ENEMY:
			return target == boss
		SkillData.Target.ALLY:
			return target != null and party.active.has(target) and not target.is_ko()
		SkillData.Target.ALL_ALLIES:
			return true
		SkillData.Target.ALLY_KO:
			return target != null and party.active.has(target) and target.is_ko()
	return false


func _set_phase(p: Phase) -> void:
	phase = p
	phase_changed.emit(p)
