extends Node
## Global state that survives scene changes: the party, items, which field
## enemies are defeated, where the player stood, and the pending battle.

const DEFAULT_ITEMS := { "potion": 3, "revive": 2 }

var loss_assist := LossAssist.new()
## Boss HP to start the next fight with. -1 means full HP.
var pending_boss_start_hp: int = -1
var last_boss_id: StringName = &""

var party: Party
## Character id of the one walking in the field (also makes first strikes).
var field_leader_id: StringName = &""
var items: Dictionary = DEFAULT_ITEMS.duplicate()
## Enemy instance id -> true for enemies beaten since the last rest.
var defeated: Dictionary = {}
## Where the player stood when the battle began. INF means the save point.
var player_position := Vector2.INF

var encounter: Encounter
## Swords the Swordsman owns. He starts with the Longsword.
var owned_swords: Array[StringName] = [&"longsword"]
## Chest id -> true once opened. Survives resting; only a new game closes them.
var opened_chests: Dictionary = {}
## Sword won by the last battle (shown on the victory screen), or &"".
var last_reward: StringName = &""
var encounter_enemy_id: StringName = &""
## BattleController.Advantage for the pending battle.
var advantage: int = 0


func get_party() -> Party:
	if party == null:
		party = Content.build_party()
		var s := swordsman()
		if s and owned_swords.has(&"longsword"):
			s.weapon = Content.sword(&"longsword")
	return party


## The party member who uses swords, active or on the bench (null if none).
func swordsman() -> Battler:
	for b in get_party().all_members():
		if b.data.uses_swords:
			return b
	return null


## Equip an owned sword, or &"" for unarmed. Returns false if not owned.
func equip_sword(id: StringName) -> bool:
	var s := swordsman()
	if s == null:
		return false
	if id == &"":
		s.weapon = null
		return true
	if not owned_swords.has(id):
		return false
	s.weapon = Content.sword(id)
	return true


## Adds a sword. Returns false if it was already owned.
func grant_sword(id: StringName) -> bool:
	if owned_swords.has(id):
		return false
	owned_swords.append(id)
	return true


## Opens a chest once and takes its sword. Returns false if already opened.
func open_chest(chest_id: StringName, sword_id: StringName) -> bool:
	if opened_chests.has(chest_id):
		return false
	opened_chests[chest_id] = true
	grant_sword(sword_id)
	return true


## The character walking in the field: the chosen one if active and standing,
## otherwise the first living active member.
func field_leader() -> Battler:
	var p := get_party()
	for b in p.active:
		if b.data.id == field_leader_id and not b.is_ko():
			return b
	for b in p.active:
		if not b.is_ko():
			return b
	return p.active[0]


## Next living active member takes the lead.
func cycle_field_leader() -> void:
	var p := get_party()
	var i := p.active.find(field_leader())
	for k in range(1, p.active.size() + 1):
		var b: Battler = p.active[(i + k) % p.active.size()]
		if not b.is_ko():
			field_leader_id = b.data.id
			return


func start_encounter(enc: Encounter, enemy_id: StringName, adv: int, at: Vector2) -> void:
	encounter = enc
	encounter_enemy_id = enemy_id
	advantage = adv
	player_position = at
	if enc.is_boss:
		last_boss_id = enc.id


## Victory: a regular enemy stays defeated until the next rest. Defeat keeps
## the encounter so a retry fights the same enemy.
func finish_battle(victory: bool) -> void:
	last_reward = &""
	if not victory or encounter == null:
		return
	if encounter.id == &"warden" and grant_sword(&"wardens_edge"):
		last_reward = &"wardens_edge"
	if not encounter.is_boss:
		defeated[encounter_enemy_id] = true
	encounter = null
	advantage = BattleController.Advantage.NONE


func is_defeated(enemy_id: StringName) -> bool:
	return defeated.has(enemy_id)


## Fresh start from the title: new party (order, HP, SP), loss history cleared.
func new_game() -> void:
	party = null
	field_leader_id = &""
	owned_swords = [&"longsword"]
	opened_chests = {}
	last_reward = &""
	loss_assist = LossAssist.new()
	last_boss_id = &""
	rest()


## Save point: full heal, items refilled, every enemy back.
func rest() -> void:
	get_party().full_restore_all()
	items = DEFAULT_ITEMS.duplicate()
	defeated.clear()
	player_position = Vector2.INF
	encounter = null
	encounter_enemy_id = &""
	advantage = BattleController.Advantage.NONE
	pending_boss_start_hp = -1
