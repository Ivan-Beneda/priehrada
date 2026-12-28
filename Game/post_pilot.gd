extends RefCounted
## Deterministic playthrough driver. It only supplies the same input channels
## available to a player. It is not on the input path of regular sessions.

const P := preload("res://post_runner.gd")
const STEP := 1.0 / 60.0
var branch := P.MAIL
var collect := true
var reflect := false
var patient := false
var motion := Vector2.ZERO
var camera := Vector2.ZERO
var keys := 0
var min_armour := 100.0
var last_room := -1
var timer := 0
var last_change := 0
var ticks := 0
var aim := Vector3.ZERO
var what := ""
var desired := Vector3.ZERO
var read := 0
var compared := 0

func move(p: P, at: Vector3, factor: float = 1.0) -> void:
	var v := (at - p.boots).slide(Vector3.UP)
	var relative := Vector2(v.dot(p.right()), v.dot(Vector3(sin(p.yaw), 0, -cos(p.yaw))))
	motion = Vector2(relative.x, -relative.y).limit_length() * factor

func focus(p: P, at: Vector3, speed: float = 1.0) -> bool:
	aim = at
	var delta := p.eye().direction_to(at)
	var angle := Vector2(wrapf(atan2(delta.x, -delta.z) - p.yaw, -PI, PI),
		p.pitch - asin(clampf(delta.y, -1.0, 1.0)))
	var pace := 0.044 if patient else 0.103
	var zoom := 0.217 if patient else 0.574
	camera = (angle * zoom).limit_length(pace * speed)
	return angle.length() <= (0.036 if patient else 0.017)

func act(p: P, point: Vector3, action: int, role: String) -> void:
	what = role
	if not focus(p, point):
		return
	if action == P.USE and (p.last_keys & P.USE or p.spool > 0):
		return
	keys |= action

func anticipate(p: P) -> bool:
	if not reflect:
		return false
	for bolt in p.bolts:
		if bolt.returning or bolt.left <= 0 or bolt.pos.distance_to(p.boots + Vector3.UP) > 5.4:
			continue
		var point := bolt.pos
		if point.distance_to(p.eye()) < 2.45:
			point -= bolt.dir
		focus(p, point)
		keys |= P.RETURN
		what = "return"
		return true
	return false

func view_during_flight(p: P) -> void:
	var look_at := p.finish + Vector3(0, 2.25, -10)
	match p.destination:
		P.SORT: look_at += Vector3(-2, 1.84, -1.6)
		P.RAIL: look_at += Vector3(0, 0.29, 0)
		P.OFFICE: look_at = P.Plan.socket(branch)
		P.BOAT: look_at = Vector3(9 * branch, 14.93, -57.44)
		P.TALONS: look_at = Vector3(0, 35.8, -82)
		P.TOWERS: look_at = Vector3(8.55 * p.next_bank, 41.36, -85.8)
		P.EYELET: look_at = Vector3(0, 46.7, -94.29)
	focus(p, look_at, 0.61)
	what = "line"

func pilot(p: P) -> void:
	keys = 0
	motion = Vector2.ZERO
	camera = Vector2.ZERO
	min_armour = minf(min_armour, p.armour)
	ticks += 1
	if p.state != P.DEFEND:
		return
	if p.yard != last_room:
		last_room = p.yard
		last_change = ticks
	timer = ticks - last_change
	if p.travel_time > 0:
		view_during_flight(p)
		return
	if p.sweep_age > 0 and p.sweep_age < 0.427 and p.on_ground:
		keys |= P.JUMP
	if patient and timer < (119 if p.yard in [P.GATE,P.OFFICE] else 36):
		return
	if not p.awakened:
		motion.y = -1
	if p.card() >= 0 and collect and p.yard != P.SORT:
		desired = P.Plan.STAMPS[p.card()]
		if p.yard == P.GATE and p.boots.z > 13:
			desired = Vector3(0.7, 0, 11)
		move(p, desired)
		focus(p, desired)
		what = "stamp"
		return
	if anticipate(p):
		return
	for bot in p.bots:
		if bot.health > 0 and p.dock.sight(p.eye(), bot.pos):
			var heavy := bot.role == P.Machine.SHIELD and bot.open <= 0
			act(p, bot.pos, P.USE if heavy else P.FIRE, "rip" if heavy else "fire")
			return
	if p.card() >= 0 and collect:
		desired = P.Plan.STAMPS[p.card()]
		if p.yard == P.SORT and p.boots.z > -3.49:
			desired = Vector3(-8.1, 0, -4.5)
		move(p, desired)
		focus(p, desired)
		what = "stamp"
		return
	if p.yard == P.OFFICE and patient and not p.confirmed:
		# Step back from the third card so both labels can be read before
		# aiming at either switch. Wait between selecting and confirming.
		if compared<54:
			var midpoint := Vector3(1.4,18.55,-34.42)
			var compare := Vector3(1.968,16.9,-27.64)
			focus(p,midpoint)
			if p.boots.distance_to(compare)>0.334:
				move(p,compare)
			else:
				compared+=1
			what = "compare"
			return
		if p.selected==branch and read<67:
			read+=1
			what = "read"
			return
	if p.yard == P.EYELET and reflect and p.iris > 0 and p.overload_time <= 0 and timer < 785:
		focus(p, p.pupil())
		what = "wait"
		return
	var candidate: P.Mark
	for m in p.marks:
		if m.kind == P.CHOOSE and m.which != branch:
			continue
		if m.kind == P.HOOK and p.yard == P.TALONS and m.which != branch:
			continue
		if not p.dock.sight(p.eye(), m.at):
			continue
		if not candidate or m.shoots():
			candidate = m
	if candidate:
		if patient and candidate.kind == P.HOOK and p.yard == P.GATE and timer < 395:
			return
		act(p, candidate.at, P.FIRE if candidate.shoots() else P.USE, str(candidate.kind))
		return
	if p.yard == P.TALONS and not p.completed and p.marks.is_empty():
		focus(p, p.boss())
		what = "bait"
		return
	if p.yard == P.TOWERS and p.completed and p.crown<1:
		focus(p,P.Plan.arrival(P.EYELET,0,true)+Vector3.UP*(1-p.crown)*3.25)
		what = "lift"
		return
	if p.yard == P.TOWERS and not p.completed and p.marks.is_empty():
		focus(p, p.drum(p.site()))
		what = "bait"
		return
	if p.yard in [P.RAIL, P.BOAT] and p.seals < 3 and not p.locking():
		focus(p, p.lamp(p.seals))
		what = "riding"
		return
	if p.yard == P.GATE and p.gate_opens > 0:
		focus(p, Vector3.ZERO + Vector3(0, 6, -12))
		return
	# Walk past the obstruction instead of shooting through it.
	desired = p.plan.centre + Vector3(2.84 * (1 if p.yard != P.TOWERS else -p.balcony), 0, 1.82)
	if p.yard == P.OFFICE:
		desired = Vector3(2.3, 0, -32)
	if p.yard == P.SORT:
		desired = Vector3(-8.1, 0, -4.5)
	move(p, desired)
	what = "clear"

func advance(p: P) -> void:
	pilot(p)
	p.step(STEP, motion, camera, keys)
