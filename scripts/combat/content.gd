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
		for direction in ["west", "east", "south"]:
			sprite_texture(id, direction)


## Character art for a sprite id and direction ("west", "east", "south"),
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
