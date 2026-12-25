class_name Content
extends RefCounted
## Paths and loaders for the slice's placeholder content.

const CHARACTER_IDS := ["kael", "mira", "ren", "tess", "oda", "vey"]
const WARDEN := "res://data/bosses/warden.tres"
const SHADE := "res://data/bosses/shade.tres"
const SHADE_ATTACKS := [
	"res://data/bosses/shade_attacks/shade_lunge.tres",
	"res://data/bosses/shade_attacks/shade_twin_slash.tres",
]
const WARDEN_ATTACKS := [
	"res://data/bosses/warden_attacks/crushing_swing.tres",
	"res://data/bosses/warden_attacks/flurry.tres",
	"res://data/bosses/warden_attacks/shockwave.tres",
]


static func character(id: String) -> BattlerData:
	return load("res://data/characters/%s.tres" % id)


## Fresh party at full HP. kael, mira, ren, tess active; oda, vey on the bench.
static func build_party() -> Party:
	var members: Array[Battler] = []
	for id in CHARACTER_IDS:
		members.append(Battler.new(character(id)))
	return Party.new(members)


static func warden() -> BattlerData:
	return load(WARDEN)


static func warden_attacks() -> Array[BossAttack]:
	var out: Array[BossAttack] = []
	for p in WARDEN_ATTACKS:
		out.append(load(p))
	return out


static func shade() -> BattlerData:
	return load(SHADE)


static func shade_attacks() -> Array[BossAttack]:
	var out: Array[BossAttack] = []
	for p in SHADE_ATTACKS:
		out.append(load(p))
	return out


## &"warden" (boss) or &"shade" (regular enemy).
static func encounter(id: StringName) -> Encounter:
	match id:
		&"shade":
			return Encounter.make(&"shade", shade(), shade_attacks(), false)
	return Encounter.make(&"warden", warden(), warden_attacks(), true)


static var _sprite_cache: Dictionary = {}


## Loads every direction of these sprites now. Call it while a scene is being
## set up: a texture loaded for the first time inside _draw() renders as a
## white box in the Compatibility renderer.
static func warm_sprites(sprite_ids: Array) -> void:
	for id in sprite_ids:
		for direction in ["south-west", "south-east", "south"]:
			sprite_texture(id, direction)
		anim_frames(id, "idle")
		anim_frames(id, "strike")


## Character art for a sprite id and direction ("south-west", "south-east",
## "south"; "west"/"east" side views also exist),
## or null when there is no art yet.
static func sprite_texture(sprite_id: String, direction: String) -> Texture2D:
	if sprite_id == "":
		return null
	var path := "res://art/characters/%s_%s.png" % [sprite_id, direction]
	if _sprite_cache.has(path):
		return _sprite_cache[path]
	var tex: Texture2D = load(path) if ResourceLoader.exists(path) else null
	_sprite_cache[path] = tex  # held for the whole game so it is never reloaded mid-draw
	return tex


const SWORD_IDS: Array[StringName] = [&"longsword", &"sabre", &"greatsword", &"rapier", &"wardens_edge"]


## The Swordsman's swords. null for an unknown id.
static func sword(id: StringName) -> WeaponData:
	match id:
		&"longsword":
			return WeaponData.make(id, "Longsword", "A straight, balanced blade. +3 attack.", 3, 1.0, 1.5, 1.0, Color("#c9d3e0"))
		&"sabre":
			return WeaponData.make(id, "Sabre", "A curved, light blade. +1 attack, timing windows 50% wider.", 1, 1.5, 1.5, 1.0, Color("#e0c97a"))
		&"greatsword":
			return WeaponData.make(id, "Greatsword", "A huge, heavy blade. +8 attack, timing windows 40% tighter.", 8, 0.6, 1.5, 1.0, Color("#9aa6b4"))
		&"rapier":
			return WeaponData.make(id, "Rapier", "A thin, precise blade. PERFECT hits deal x2 damage.", 0, 1.0, 2.0, 1.0, Color("#e8eef6"))
		&"wardens_edge":
			return WeaponData.make(id, "Warden's Edge", "The Warden's dark blade. +5 attack, perfect-parry counters deal double.", 5, 1.0, 1.5, 2.0, Color("#ff4a4a"))
	return null


static var _anim_cache: Dictionary = {}


## Cut-out animation frames (art/characters/anim/<sprite>_<anim>_<i>.png, made by
## tools/anim/cutout_anim.py), drawn facing left. Empty when there are none.
static func anim_frames(sprite_id: String, anim: String) -> Array[Texture2D]:
	var key := "%s_%s" % [sprite_id, anim]
	if _anim_cache.has(key):
		return _anim_cache[key]
	var out: Array[Texture2D] = []
	if sprite_id != "":
		var i := 0
		while true:
			var path := "res://art/characters/anim/%s_%s_%d.png" % [sprite_id, anim, i]
			if not ResourceLoader.exists(path):
				break
			out.append(load(path))
			i += 1
	_anim_cache[key] = out  # held for the whole game (see warm_sprites)
	return out
