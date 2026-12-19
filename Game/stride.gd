extends RefCounted
## Human input expressed in metres, seconds and radians. The same integrator
## drives regular play, replay tests and the trailer. Positive aim X looks right.

const Dock := preload("res://dock.gd")
const FIRE := 1
const RETURN := 2
const USE := 4
const JUMP := 8
const DASH := 16
const EYE := 1.64
const RECHARGE := 1.27
const HOP := 7.12
const SPEED := 6.32

var dock: Dock
var boots := Vector3.ZERO
var velocity := Vector3.ZERO
var yaw := 0.0
var pitch := 0.0
var on_ground := true
var coyote := 0.0
var buffer := 0.0
var drift := Vector3.ZERO
var boost := 0.0
var rest := 0.0
var landing := 0.0
var gait := 0.0
var tread := 0.0
var last_keys := 0
var distance := 0.0
var sway := 0.0
var lean := 0.0
var soften := 0.0
var reduced := false
var events: Array = []

func foot(at: Vector3) -> void:
	boots = at
	velocity = Vector3.ZERO
	drift = Vector3.ZERO
	yaw = 0.0
	pitch = 0.0
	on_ground = true
	coyote = 0.0
	buffer = 0.0
	boost = 0.0
	rest = 0.0
	landing = 0.0
	gait = 0.0
	tread = 0.0
	last_keys = 0
	sway = 0.0
	lean = 0.0
	soften = 0.0

func sound(what: String, where := Vector3.INF) -> void:
	events.append(["sound", what, where])

func look() -> Vector3:
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch))

func right() -> Vector3:
	return Vector3(cos(yaw), 0, sin(yaw))

func eye() -> Vector3:
	return boots + Vector3.UP * (EYE - soften)

func shift_axis(offset: Vector3, open: bool) -> void:
	var target := dock.boundary(boots + offset, open)
	var floor_y := dock.floor_at(target)
	if floor_y > boots.y + (Dock.STEP if on_ground else 0.001):
		# Slide on the remaining axis, without adding energy on corners.
		if offset.x != 0:
			velocity.x = 0
		if offset.z != 0:
			velocity.z = 0
		return
	if floor_y > target.y:
		soften += floor_y - target.y
		target.y = floor_y
	boots = target

func walk(dt: float, stick: Vector2, camera_delta: Vector2, keys: int, open: bool, guard: bool) -> void:
	var pressed := keys & ~last_keys
	last_keys = keys
	yaw = wrapf(yaw + camera_delta.x, -PI, PI)
	pitch = clampf(pitch - camera_delta.y, -1.32, 1.32)
	var fwd := Vector3(sin(yaw), 0, -cos(yaw))
	var wish := (right() * stick.x - fwd * stick.y).limit_length(1.0)
	var speed := SPEED * (0.8 if guard else 1.0)
	var plan := Vector3(velocity.x, 0, velocity.z)
	var change := 46.0 if on_ground else 18.0
	if wish.is_zero_approx():
		change = 50.0 if on_ground else 6.4
	plan = plan.move_toward(wish * speed, change * dt)
	rest = maxf(0, rest - dt)
	boost = maxf(0, boost - dt)
	landing = maxf(0, landing - dt)
	soften = move_toward(soften, 0.0, dt * 4.65)
	if pressed & DASH and rest == 0.0:
		drift = fwd if wish.length() < 0.2 else wish.normalized()
		boost = 0.191
		rest = RECHARGE
		sound("dash")
	if boost > 0:
		plan = drift * 16.25
	elif plan.length() > SPEED:
		plan = plan.limit_length(SPEED)
	velocity.x = plan.x
	velocity.z = plan.z
	coyote = 0.109 if on_ground else maxf(0, coyote - dt)
	buffer = 0.148 if pressed & JUMP else maxf(0, buffer - dt)
	if buffer > 0 and coyote > 0:
		velocity.y = HOP
		on_ground = false
		coyote = 0.0
		buffer = 0.0
		sound("hop")
	if not on_ground:
		velocity.y = maxf(velocity.y - 20.25 * dt, -18.0)
	var was := boots
	shift_axis(Vector3(velocity.x * dt, 0, 0), open)
	shift_axis(Vector3(0, 0, velocity.z * dt), open)
	var floor_y := dock.floor_at(boots)
	boots.y += velocity.y * dt
	if boots.y <= floor_y or (on_ground and boots.y - floor_y <= Dock.STEP):
		if not on_ground and velocity.y < -3.2:
			landing = minf(0.22, -velocity.y * 0.022)
			sound("land")
		if on_ground and boots.y > floor_y:
			soften -= boots.y - floor_y
		boots.y = floor_y
		velocity.y = 0
		on_ground = true
	else:
		on_ground = false
	soften = clampf(soften, -0.29, 0.29)
	var length := Vector2(boots.x - was.x, boots.z - was.z).length()
	distance += length
	sway = lerpf(sway, clampf(length / (dt * SPEED), 0, 1) if on_ground else 0.0, 1.0 - exp(-10.0 * dt))
	lean = lerpf(lean, stick.x, 1.0 - exp(-8.1 * dt))
	if on_ground:
		gait += length * 1.89
		tread += length
		if tread >= 1.69:
			tread -= 1.69
			sound("metal" if boots.z < Dock.SOUTH and boots.z > Dock.NORTH else "step")
