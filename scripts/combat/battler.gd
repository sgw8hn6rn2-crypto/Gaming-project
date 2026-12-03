class_name Battler
extends RefCounted
## Runtime state for one combatant.

var data: BattlerData
var hp: int
var sp: int = 0
var gauge: float = 0.0
## Equipped sword, or null (unarmed). Only used by characters with uses_swords.
var weapon: WeaponData


func _init(d: BattlerData) -> void:
	data = d
	hp = d.max_hp


const UNARMED_PENALTY := 4


## Attack including the sword (or the unarmed penalty for sword users).
func attack_power() -> int:
	if not data.uses_swords:
		return data.atk
	if weapon == null:
		return maxi(data.atk - UNARMED_PENALTY, 1)
	return data.atk + weapon.atk_bonus


func is_ko() -> bool:
	return hp <= 0


## Returns the damage actually taken.
func take_damage(n: int) -> int:
	var taken := mini(maxi(n, 0), hp)
	hp -= taken
	return taken


## Returns the HP actually restored. Does nothing while KO.
func heal(n: int) -> int:
	if is_ko():
		return 0
	var healed := mini(maxi(n, 0), data.max_hp - hp)
	hp += healed
	return healed


## Revives from KO with a fraction of max HP. Returns false if not KO.
func revive(pct: float) -> bool:
	if not is_ko():
		return false
	hp = clampi(DamageCalc.ceil_pct(data.max_hp, pct), 1, data.max_hp)
	return true


func add_sp(n: int) -> void:
	sp = clampi(sp + n, 0, Tuning.SP_MAX)


## Full heal (save point, retry). SP is kept: it carries over until a new game.
func full_restore() -> void:
	hp = data.max_hp
	gauge = 0.0
