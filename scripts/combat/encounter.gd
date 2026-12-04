class_name Encounter
extends RefCounted
## What a battle is against: the enemy, its attacks and whether it is a boss.

var id: StringName
var enemy: BattlerData
var attacks: Array[BossAttack] = []
var is_boss := false


static func make(enc_id: StringName, enemy_data: BattlerData, enemy_attacks: Array[BossAttack], boss: bool) -> Encounter:
	var e := Encounter.new()
	e.id = enc_id
	e.enemy = enemy_data
	e.attacks = enemy_attacks
	e.is_boss = boss
	return e
