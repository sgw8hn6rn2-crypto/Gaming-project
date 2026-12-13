class_name Anim
extends RefCounted
## Code-driven sprite animation timing (idle breathing and strikes).
## Times are seconds; a strike's elapsed time starts when the dash begins.

const DASH := 0.15     # run in to the target
const HOLD := 0.15     # at the target: the swing lands
const RETURN := 0.25   # spring back home
const TOTAL := DASH + HOLD + RETURN
## Sword swing (radians, clockwise-positive): raised behind, then follow-through.
const SWING_FROM := -1.2
const SWING_TO := 0.9


## Whole-pixel vertical breathing offset (-1, 0 or 1). phase de-syncs characters.
static func idle_bob(t: float, phase: float, speed := 2.4) -> float:
	return roundf(sin(t * speed + phase) * 0.7)


## 0 = at home, 1 = at the target.
static func strike_reach(e: float) -> float:
	if e <= 0.0 or e >= TOTAL:
		return 0.0
	if e < DASH:
		return ease(e / DASH, 0.4)
	if e < DASH + HOLD:
		return 1.0
	return 1.0 - ease((e - DASH - HOLD) / RETURN, 2.0)


## Sword angle relative to the resting pose.
static func swing_angle(e: float) -> float:
	if e < 0.0 or e >= TOTAL:
		return 0.0
	if e < DASH:
		return SWING_FROM
	if e < DASH + HOLD:
		return lerpf(SWING_FROM, SWING_TO, ease((e - DASH) / HOLD, 0.5))
	return lerpf(SWING_TO, 0.0, (e - DASH - HOLD) / RETURN)


## The white slash arc shows while the blow lands.
static func slash_visible(e: float) -> bool:
	return e >= DASH and e < DASH + HOLD + 0.05


## A white crescent slash at center, cutting toward the left or right.
## p is 0..1 through the HOLD window (the arc sweeps and fades).
static func draw_slash(ci: CanvasItem, center: Vector2, toward_left: bool, p: float, radius := 22.0) -> void:
	var a := clampf(1.0 - p, 0.0, 1.0)
	var start := deg_to_rad(-60.0)
	var sweep := deg_to_rad(120.0) * clampf(p * 2.0, 0.2, 1.0)
	var base := PI if toward_left else 0.0
	var dir := 1.0 if toward_left else -1.0
	for k in 3:
		var r := radius - k * 3.0
		ci.draw_arc(center, r, base + dir * start, base + dir * (start + sweep), 16, Color(1, 1, 1, a * (1.0 - k * 0.25)), 3.0 - k * 0.8)


## Which of n strike frames shows at elapsed e (wind-up, thrust, full reach,
## recover, rest), or -1 when not striking. Frames 1 and 2 split the HOLD.
static func strike_frame(e: float, n: int) -> int:
	if e < 0.0 or e >= TOTAL or n <= 0:
		return -1
	var i: int
	if e < DASH:
		i = 0
	elif e < DASH + HOLD * 0.5:
		i = 1
	elif e < DASH + HOLD:
		i = 2
	elif e < DASH + HOLD + RETURN * 0.6:
		i = 3
	else:
		i = 4
	return mini(i, n - 1)


## Idle frame at time t (fps frames a second), phase in seconds de-syncs characters.
static func idle_frame(t: float, phase: float, n: int, fps := 4.0) -> int:
	if n <= 0:
		return -1
	return int(floor((t + phase) * fps)) % n
