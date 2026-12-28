extends RefCounted
## Device-neutral input. Button edges survive a press and release between
## physics ticks. Touch IDs retain their roles until released or cancelled.

const Wire := preload("res://wire.gd")
const Patrol := preload("res://patrol.gd")
const ACTION := {"fire": Patrol.FIRE, "guard": Patrol.RETURN, "hop": Patrol.JUMP,
	"dash": Patrol.DASH, "use": Patrol.USE}
const PAD := {JOY_BUTTON_A:"hop", JOY_BUTTON_B:"dash", JOY_BUTTON_X:"use",
	JOY_BUTTON_Y:"aim", JOY_BUTTON_RIGHT_SHOULDER:"fire", JOY_BUTTON_LEFT_SHOULDER:"guard"}
const MOUSE := {MOUSE_BUTTON_LEFT:"fire", MOUSE_BUTTON_RIGHT:"guard", MOUSE_BUTTON_MIDDLE:"aim"}

var cfg: Wire
var touch := false
var pad := false
var contacts := {}
var last_points := {}
var buttons := {}
var pad_axes := [0.0, 0.0, 0.0, 0.0]
var down := {}
var pending := 0
var stick := Vector2.ZERO
var centre := Vector2.ZERO
var drag := Vector2.ZERO
var mouse := Vector2.ZERO
var focus := false
var line := false
var gait := Vector2.ZERO
var view := Vector2.ZERO
var keys := 0
var web_locked := false

func _init(options: Wire) -> void:
	cfg = options

func clear() -> void:
	contacts.clear()
	last_points.clear()
	down.clear()
	pending = 0
	keys = 0
	gait = Vector2.ZERO
	view = Vector2.ZERO
	drag = Vector2.ZERO
	mouse = Vector2.ZERO
	pad_axes.fill(0.0)
	stick = Vector2.ZERO
	focus = false

func layout(size: Vector2) -> void:
	var r := clampf(minf(size.x * 0.071, size.y * 0.079), minf(size.y * 0.083, 24), 47)
	if size.x > size.y:
		r = clampf(minf(size.x * 0.043, size.y * 0.078), 20, 42)
	var h := size.y
	var w := size.x
	var margin := r * 0.52
	var a := Vector2(w - 1.65 * r, h - 1.66 * r)
	buttons = {
		"pause": [Vector2(w - margin - r * 0.86, margin + r * 0.86), r * 0.86],
		"fire": [a, r * 1.18],
		"guard": [a - Vector2(2.42, 0) * r, r],
		"hop": [a - Vector2(0, 2.45) * r, r],
		"dash": [a - Vector2(2.12, 2.19) * r, r * 0.87],
		"stick": [Vector2(2.43 * r, h - 2.39 * r), r * 1.77]
	}
	if line:
		# Stack above jump in landscape to keep the weapon dial visible.
		var hook := Vector2(1.02,4.76) if size.x>=0.812*size.y else Vector2(4.66,1.08)
		buttons["use"] = [a-hook*r,1.18*r]
	if not contacts.values().has("stick"):
		centre = buttons.stick[0]

func button_at(pos: Vector2) -> String:
	for name in buttons:
		if pos.distance_to(buttons[name][0]) <= buttons[name][1] + 3.0:
			return name
	return ""

func press(action: String, yes: bool, repeat := false) -> void:
	if action.is_empty() or repeat:
		return
	if (action == "guard" and cfg.fixed_field) or (action == "fire" and cfg.fixed_fire):
		if not yes:
			return
		yes = not down.has(action)
	if yes:
		down[action] = true
		pending |= int(ACTION.get(action, 0))
	else:
		down.erase(action)

func keyboard(code: int, yes: bool) -> void:
	var which: Variant = cfg.bindings.find_key(code)
	if which != null:
		press(which, yes)
	elif code in [KEY_LEFT, KEY_UP, KEY_RIGHT, KEY_DOWN]:
		press(str(code), yes)
	elif code in [KEY_ENTER, KEY_KP_ENTER]:
		press("fire", yes)

func axis(axis_id: int, amount: float) -> void:
	if axis_id in [JOY_AXIS_TRIGGER_LEFT, JOY_AXIS_TRIGGER_RIGHT]:
		var value := "guard" if axis_id == JOY_AXIS_TRIGGER_LEFT else "fire"
		var was := "_trigger" + value
		if down.has(was) != (amount > 0.29):
			press(was, amount > 0.29)
			press(value, amount > 0.29)
	elif axis_id >= 0 and axis_id < 4:
		pad_axes[axis_id] = amount

func active_touch(e: InputEventScreenTouch, size: Vector2) -> bool:
	layout(size)
	if not e.pressed or e.canceled:
		if contacts.has(e.index):
			var old: String = contacts[e.index]
			contacts.erase(e.index)
			last_points.erase(e.index)
			if old == "stick":
				stick = Vector2.ZERO
				centre = buttons.stick[0]
			elif not contacts.values().has(old):
				press(old, false)
		return false
	var role := button_at(e.position)
	if role == "pause":
		return true
	if role == "":
		role = "stick" if e.position.x < size.x * 0.421 and not contacts.values().has("stick") else "look"
	if role == "stick":
		if contacts.values().has(role):
			return false
		centre = e.position
		stick = Vector2.ZERO
	elif role != "look":
		press(role, true)
	contacts[e.index] = role
	last_points[e.index] = e.position
	return false

func motion(e: InputEventScreenDrag, size: Vector2) -> void:
	if not contacts.has(e.index):
		return
	# Browser drag deltas can refer to the previous finger. Retain the
	# origin per contact and ignore a teleport caused by orientation changes.
	var delta: Vector2 = e.position - last_points[e.index]
	last_points[e.index] = e.position
	if contacts[e.index] == "stick":
		var radius: float = buttons.stick[1] * 0.73
		stick = ((e.position - centre) / maxf(radius, 1.0)).limit_length(1.0)
	elif contacts[e.index] in ["fire","guard","look"]:
		var x := maxf(260.0, minf(size.x, size.y))
		if delta.length() < x * 0.48:
			drag += delta * (3.15 / x)

func collect(e: InputEvent, size: Vector2) -> bool:
	if e is InputEventScreenTouch:
		return active_touch(e, size)
	elif e is InputEventScreenDrag:
		motion(e, size)
	elif e is InputEventKey and not e.echo:
		var code: int = e.physical_keycode if e.physical_keycode != 0 else e.keycode
		keyboard(code, e.pressed)
	elif e is InputEventMouseButton and MOUSE.has(e.button_index):
		press(MOUSE[e.button_index], e.pressed)
	elif e is InputEventMouseMotion:
		var captured := web_locked or Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		if captured or e.button_mask != 0:
			mouse += e.screen_relative * 0.00231
	elif e is InputEventJoypadButton and PAD.has(e.button_index):
		press(PAD[e.button_index], e.pressed)
	elif e is InputEventJoypadMotion:
		axis(e.axis, e.axis_value)
	return false

func thumb(x: int) -> Vector2:
	var raw := Vector2(pad_axes[x], pad_axes[x + 1])
	return raw.normalized() * clampf((raw.length() - 0.184) / 0.816, 0, 1)

func poll(p: Patrol, dt: float) -> void:
	gait = Vector2(int(down.has("east")) - int(down.has("west")), int(down.has("south")) - int(down.has("north")))
	gait = (gait + stick + thumb(0)).limit_length(1.0)
	keys = pending
	pending = 0
	for name in ACTION:
		if down.has(name):
			keys |= int(ACTION[name])
	focus = down.has("aim")
	var arrows := Vector2(int(down.has(str(KEY_RIGHT))) - int(down.has(str(KEY_LEFT))),
		int(down.has(str(KEY_DOWN))) - int(down.has(str(KEY_UP))))
	var hand := thumb(2)
	hand *= hand.length()
	var turn := (hand * 2.79 + arrows * 1.71) * dt
	if touch and p.state == Patrol.REPAIR:
		# Once in reach, the same thumb that steers can stay on the stick.
		keys |= Patrol.USE
	view = (drag + mouse + turn) * (0.1 * cfg.turn) * (0.47 if focus else 1.0)
	if cfg.invert:
		view.y = -view.y
	drag = Vector2.ZERO
	mouse = Vector2.ZERO
	if keys & Patrol.FIRE and not keys & Patrol.RETURN and (touch or pad):
		magnet(p, dt)

func magnet(p: Patrol, dt: float) -> void:
	# Bounded analogue aim friction while firing. Never rotates toward
	# something outside the cone or hidden by the concrete.
	if p.assist == 0:
		return
	var targets: Array[Vector3] = []
	if p is Wire.Courier:
		for mark in (p as Wire.Courier).marks:
			if mark.shoots():
				targets.append(mark.at)
	if p.dynamo > 0.0:
		targets.append(p.source())
	if p.state == Patrol.RELAY and p.watch.tuning:
		targets.append(p.watch.relay(p.watch.sequence[p.watch.pointer], p.yard))
	for bot in p.bots:
		if bot != p.captain or not p.linked():
			targets.append(bot.pos)
	var limit := 0.29 if p.assist > 1 else 0.17
	var best := Vector2.ZERO
	for point in targets:
		var dir := p.eye().direction_to(point)
		var heading := wrapf(atan2(dir.x, -dir.z) - p.yaw - view.x, -PI, PI)
		var pitch := p.pitch - view.y - asin(clampf(dir.y, -1.0, 1.0))
		var delta := Vector2(heading, pitch)
		if delta.length() < limit and p.dock.sight(p.eye(), point):
			limit = delta.length()
			best = delta
	view += best.limit_length(dt * (1.89 if p.assist > 1 else 0.89))
