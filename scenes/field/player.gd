extends CharacterBody2D
## Field player: walk, variable-height jump, short strike in front.
## Origin is at the feet.

const SPEED := 90.0
const GRAVITY := 700.0
const JUMP_VELOCITY := -280.0  # about 3.5 tiles high
const JUMP_CUT := 0.5          # releasing jump early cuts upward speed
const STRIKE_TIME := 0.15
const STRIKE_COOLDOWN := 0.35
const SIZE := Vector2(12, 22)
const STRIKE_SIZE := Vector2(16, 14)

var facing := 1
var color := Color("#4a7bd1")
## Sprite id of the walking character ("" = coloured box).
var sprite := ""
## Sword drawn in the walker's right hand (Swordsman only), or null.
var weapon: WeaponData
## True while a menu is open: no walking, jumping or striking.
var frozen := false
var _t := 0.0
## Seconds since the strike started, or -1 when not striking (drives Anim).
var _strike_e := -1.0
var _strike_t := 0.0
var _cooldown := 0.0


func _ready() -> void:
	collision_layer = 4  # enemies do not collide with the player body
	collision_mask = 1
	var shape := RectangleShape2D.new()
	shape.size = SIZE
	var cs := CollisionShape2D.new()
	cs.shape = shape
	cs.position = Vector2(0, -SIZE.y / 2)
	add_child(cs)


func _physics_process(delta: float) -> void:
	if not is_inside_tree():
		return
	velocity.y += GRAVITY * delta
	var dir := 0.0 if frozen else Input.get_axis("ui_left", "ui_right")
	velocity.x = dir * SPEED
	if dir != 0.0:
		facing = 1 if dir > 0.0 else -1
	if not frozen and Input.is_action_just_pressed("action") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	if Input.is_action_just_released("action") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT
	if not frozen and Input.is_action_just_pressed("strike") and _cooldown <= 0.0:
		_strike_t = STRIKE_TIME
		_cooldown = STRIKE_COOLDOWN
		_strike_e = 0.0
	_strike_t = maxf(_strike_t - delta, 0.0)
	_t += delta
	if _strike_e >= 0.0:
		_strike_e += delta
		if _strike_e > Anim.TOTAL:
			_strike_e = -1.0
	_cooldown = maxf(_cooldown - delta, 0.0)
	move_and_slide()
	queue_redraw()


## World-space rect of the body.
func body_rect() -> Rect2:
	return Rect2(position + Vector2(-SIZE.x / 2, -SIZE.y), SIZE)


## World-space rect of the strike while it is active, otherwise empty.
func strike_rect() -> Rect2:
	if _strike_t <= 0.0:
		return Rect2()
	var x := SIZE.x / 2 if facing > 0 else -SIZE.x / 2 - STRIKE_SIZE.x
	return Rect2(position + Vector2(x, -SIZE.y + 4), STRIKE_SIZE)


func _draw() -> void:
	var view := "south-east" if facing > 0 else "south-west"
	var tex := Content.sprite_texture(sprite, view)
	if tex:
		# The field strike skips the dash: it starts at the swing.
		var e := _strike_e + Anim.DASH if _strike_e >= 0.0 else -1.0
		var striking := Anim.slash_visible(e)
		var still := is_on_floor() and is_zero_approx(velocity.x)
		# Cut-out animation frames when the character has them. They face
		# left, so facing right draws them mirrored.
		var idle_frames := Content.anim_frames(sprite, "idle")
		var strike_frames := Content.anim_frames(sprite, "strike")
		var frame_tex: Texture2D = null
		var sf := Anim.strike_frame(e, strike_frames.size())
		if sf >= 0:
			frame_tex = strike_frames[sf]
		elif still and not idle_frames.is_empty():
			frame_tex = idle_frames[Anim.idle_frame(_t, 0.0, idle_frames.size())]
		var draw_tex: Texture2D = frame_tex if frame_tex else tex
		var pos := Vector2(-draw_tex.get_width() / 2.0, 2 - draw_tex.get_height()).round()
		if striking and strike_frames.is_empty():
			pos.x += facing * 3  # lean into the blow
		elif still and idle_frames.is_empty():
			pos.y += Anim.idle_bob(_t, 0.0)
		# The 48 px sprite's top-left (frames carry padding on both sides).
		var origin := pos + Vector2((draw_tex.get_width() - 48) / 2.0, 0)
		var swing := Anim.swing_angle(e)
		if weapon and SwordArt.behind_body(view):
			SwordArt.draw_in_hand(self, weapon.id, view, origin, Color.WHITE, swing)
		if frame_tex and facing > 0:
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1, 1))
			draw_texture(draw_tex, pos)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		else:
			draw_texture(draw_tex, pos)
		if weapon and not SwordArt.behind_body(view):
			SwordArt.draw_in_hand(self, weapon.id, view, origin, Color.WHITE, swing)
		if striking:
			Anim.draw_slash(self, Vector2(facing * 20, -22), facing < 0, (e - Anim.DASH) / Anim.HOLD, 14.0)
	else:
		draw_rect(Rect2(Vector2(-SIZE.x / 2, -SIZE.y), SIZE), color)
		draw_rect(Rect2(Vector2(-4 + facing * 2, -SIZE.y + 4), Vector2(3, 3)), Color.WHITE)
