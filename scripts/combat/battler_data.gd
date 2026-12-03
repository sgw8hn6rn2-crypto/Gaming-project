class_name BattlerData
extends Resource
## Static stats for a character or boss.

@export var id: StringName
@export var display_name: String
@export var max_hp: int = 100
@export var atk: int = 10
@export var def: int = 5
@export var speed: int = 10
@export var skills: Array[SkillData] = []
## Placeholder sprite color (used when there is no sprite yet).
@export var color: Color = Color.WHITE
## Sprite id: art/characters/<sprite>_<west|east|south>.png. Empty = no art yet.
@export var sprite: String = ""
## Can equip swords (the Swordsman). Unarmed, they hit with fists (-4 attack).
@export var uses_swords: bool = false
