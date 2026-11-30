extends Node
## Global state that survives scene changes: the party, items, which field
## enemies are defeated, where the player stood, and the pending battle.

const DEFAULT_ITEMS := { "potion": 3, "revive": 2 }

var loss_assist := LossAssist.new()
## Boss HP to start the next fight with. -1 means full HP.
var pending_boss_start_hp: int = -1
var last_boss_id: StringName = &""

var party: Party
var items: Dictionary = DEFAULT_ITEMS.duplicate()
## Enemy instance id -> true for enemies beaten since the last rest.
var defeated: Dictionary = {}
## Where the player stood when the battle began. INF means the save point.
var player_position := Vector2.INF

var encounter: Encounter
var encounter_enemy_id: StringName = &""
## BattleController.Advantage for the pending battle.
var advantage: int = 0


func get_party() -> Party:
	if party == null:
		party = Content.build_party()
	return party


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
	if not victory or encounter == null:
		return
	if not encounter.is_boss:
		defeated[encounter_enemy_id] = true
	encounter = null
	advantage = BattleController.Advantage.NONE


func is_defeated(enemy_id: StringName) -> bool:
	return defeated.has(enemy_id)


## Fresh start from the title: new party (order, HP, SP), loss history cleared.
func new_game() -> void:
	party = null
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
