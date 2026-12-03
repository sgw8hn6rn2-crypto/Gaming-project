class_name WeaponData
extends RefCounted
## A sword the Swordsman can equip.

var id: StringName
var display_name: String
var description: String
var atk_bonus := 0
## Multiplies the PERFECT and GOOD attack-timing windows.
var window_mult := 1.0
## Damage multiplier for a PERFECT timed attack (normal is 1.5).
var perfect_mult := 1.5
## Multiplies this character's perfect-parry counter damage.
var counter_mult := 1.0
var color := Color.WHITE


static func make(sword_id: StringName, name: String, desc: String, atk: int, window: float, perfect: float, counter: float, col: Color) -> WeaponData:
	var w := WeaponData.new()
	w.id = sword_id
	w.display_name = name
	w.description = desc
	w.atk_bonus = atk
	w.window_mult = window
	w.perfect_mult = perfect
	w.counter_mult = counter
	w.color = col
	return w
