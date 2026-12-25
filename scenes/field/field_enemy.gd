extends CharacterBody2D
## Field enemy: patrols near home, chases a nearby player, turns at ledges.
## Struck by the player = battle with first strike. Touches the player = battle.

const PATROL_RANGE := 40.0
const PATROL_SPEED := 30.0
const CHASE_SPEED := 55.0
const CHASE_X := 90.0
const CHASE_Y := 24.0
const GRAVITY := 700.0
const SIZE := Vector2(14, 18)

var enemy_id: StringName
var field: Node
var home_x := 0.0
var dir := 1
var color := Color("#5b3f7a")
var sprite := ""
var _t := 0.0


func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = SIZE
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -SIZE.y / 2)
	add_child(cs)


func _physics_process(delta: float) -> void:
	if field == null or not is_inside_tree() or field.is_menu_open():
		return
	_t += delta
	velocity.y += GRAVITY * delta
	var p = field.player
	var dx: float = p.position.x - position.x
	var dy: float = p.position.y - position.y
	if absf(dx) < CHASE_X and absf(dy) < CHASE_Y:
		dir = 1 if dx > 0.0 else -1
		velocity.x = dir * CHASE_SPEED
	else:
		if position.x > home_x + PATROL_RANGE:
			dir = -1
		elif position.x < home_x - PATROL_RANGE:
			dir = 1
		velocity.x = dir * PATROL_SPEED
	if is_on_floor() and _ledge_ahead():
		dir = -dir
		velocity.x = 0.0
	move_and_slide()
	if is_on_wall():
		dir = -dir
	_check_contact(p)
	queue_redraw()


func _ledge_ahead() -> bool:
	var m: LevelMap = field.map
	var ahead_x := position.x + dir * (SIZE.x / 2 + 2)
	var cx := int(floor(ahead_x / LevelMap.TILE))
	var cy := int(floor((position.y + 1) / LevelMap.TILE))
	return not m.is_solid(cx, cy)


func body_rect() -> Rect2:
	return Rect2(position + Vector2(-SIZE.x / 2, -SIZE.y), SIZE)


func _check_contact(p) -> void:
	var r := body_rect()
	var s: Rect2 = p.strike_rect()
	if s.has_area() and s.intersects(r):
		field.begin_encounter(enemy_id, true)
	elif p.body_rect().intersects(r):
		field.begin_encounter(enemy_id, false)


func _draw() -> void:
	var bob := sin(_t * 6.0) * 1.0
	var tex := Content.sprite_texture(sprite, "south-east" if dir > 0 else "south-west")
	if tex:
		draw_texture(tex, Vector2(-tex.get_width() / 2.0, 2 - tex.get_height() + bob).round())
		return
	draw_rect(Rect2(Vector2(-SIZE.x / 2, -SIZE.y + bob), SIZE), color)
	draw_rect(Rect2(Vector2(-4, -SIZE.y + 4 + bob), Vector2(2, 2)), Color("#ff5252"))
	draw_rect(Rect2(Vector2(2, -SIZE.y + 4 + bob), Vector2(2, 2)), Color("#ff5252"))
