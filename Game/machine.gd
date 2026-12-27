extends RefCounted
## Predictable attack cycles. The warning locks in a point before a volley.
## A missed line of sight prompts relocation instead of shooting through a pump.

const SCOUT := 0
const DIVER := 1
const SHIELD := 2
const CROWN := 3
const MENDER := 4
const HERON := 5
const LOCK := 6
const BODIES := ["vazka", "raja", "rak", "karusel", "ihla", "volavka", "stavidlo"]
const HEALTH := [66.0, 93.0, 164.0, 1008.0, 101.0, 135.0, 1330.0]
const HULL := [0.58, 0.62, 0.89, 2.0, 0.72, 0.78, 2.13]
const WARNING := [0.88, 0.96, 1.18, 1.29, 0.94, 1.04, 1.21]
const CADENCE := [2.12, 1.82, 2.76, 1.389, 2.54, 2.12, 1.19]
const SAIL := [2.9, 4.4, 1.83, 2.27, 3.8, 2.31, 2.54]
const SALVOS := [1, 2, 3, 5, 1, 0, 5]
const SOCKET := [0.51, 0.61, 0.79, 1.27, 0.68, 0.42, 1.58]

var id: int
var role: int
var health: float
var maximum: float
var radius: float
var pos: Vector3
var home: Vector3
var velocity := Vector3.ZERO
var facing := Vector3.BACK
var slope := 0.0
var aim := Vector3.ZERO
var age := 0.0
var wind := 0.0
var reload := 0.0
var open := 0.0
var stagger := 0.0
var hurt := 0.0
var turn := 0.0
var cycle := 0
var phase := 0
var scout := false
var blind := 0.0
var arc := false
var tint := 0.0
var glide := 0.0
var flank := Vector3.ZERO
var tether := -1
var mortar := false

func _init(sequence: int, shape: int, spot: Vector3, difficulty: int, training := false) -> void:
	id = sequence
	role = shape
	home = spot
	pos = spot if training else spot + Vector3.UP * 1.24
	maximum = HEALTH[role] * ([0.86, 1.0, 1.09][difficulty] as float)
	health = maximum
	radius = HULL[role]
	reload = 0.81 + 0.249 * ((sequence * 7) % 5)
	scout = training
	if boss():
		reload = 0.83
	if training:
		reload = 4.6
		maximum = 52.0
		health = maximum

func boss() -> bool:
	return role == CROWN or role == LOCK

func weld(game, dt: float) -> void:
	tether = -1
	if wind > 0.0 or stagger > 0.0 or hurt > 0.0:
		return
	var patient: RefCounted
	var urgency := 0.0
	for other in game.bots:
		if other.role == MENDER or other.boss() or other.health <= 0 or other.health >= other.maximum:
			continue
		var distance := pos.distance_to(other.pos)
		var deficit: float = 1.0 - other.health / other.maximum
		if deficit > urgency and distance < 14.0 and game.dock.sight(pos, other.pos):
			patient = other
			urgency = deficit
	if patient:
		tether = patient.id
		patient.health = minf(patient.maximum, patient.health + dt * (10.0 + 5.2 * game.level))

func armoured() -> bool:
	return role == SHIELD and open <= 0 and stagger <= 0 and wind < 0.72

func warning() -> bool:
	return wind > 0.0

func cap() -> int:
	if not boss() or phase >= 2:
		return 0
	return 2 - phase

func interrupt(seconds: float) -> void:
	stagger = maxf(stagger, seconds)
	wind = 0.0
	arc = false
	mortar = false
	tether = -1
	reload = maxf(reload, 0.95)
	open = maxf(open, seconds + 0.42)

func tick(game, dt: float) -> void:
	age += dt
	hurt = maxf(0.0, hurt - dt)
	stagger = maxf(0.0, stagger - dt)
	open = maxf(0.0, open - dt)
	glide = maxf(0.0, glide - dt)
	var focus: Vector3 = game.eye() - Vector3.UP * 0.46
	var line := (focus - pos).normalized()
	facing = facing.lerp(line, minf(dt * 6.0, 1.0)).normalized()
	if facing.length_squared() < 0.5:
		facing = Vector3.BACK
	var visible: bool = game.dock.sight(pos, focus)
	blind = 0.0 if visible else minf(1.0, blind + dt * 0.81)
	steer(game, focus, dt)
	if role == MENDER:
		weld(game, dt)
	turn += dt * (5.0 + wind * 5.0 + phase * 1.7)
	tint = move_toward(tint, 1.0 if armoured() else 0.0, dt * 5.5)
	if stagger > 0:
		return
	if wind > 0:
		var delay: float = WARNING[role] * (1.29 - 0.22 * game.level)
		wind += dt / delay
		# Last part is locked. Strafe away and the volley will go wide.
		if wind < 0.67:
			var lead: Vector3 = game.velocity * 0.094
			lead.y = 0
			aim = focus + lead
		if wind >= 1.0:
			wind = 0.0
			cycle += 1
			open = 1.386 if role == SHIELD else 0.8
			reload = maxf(0.69, CADENCE[role] * (1.18 - game.level * 0.18) - phase * 0.21)
			if mortar:
				game.barrage(self)
			elif arc:
				game.surge(pos, id)
			else:
				game.volley(self, SALVOS[role] + (phase * 2 if boss() else 0))
			arc = false
			mortar = false
			if role == DIVER:
				glide = 1.47
				var offset := 4.31 if (cycle + id) % 2 else -4.31
				flank = Vector3(clampf(aim.x + offset, -11.2, 11.2), 2.8, clampf(aim.z - 2.2, home.z - 5.3, home.z + 7.7))
		return
	reload -= dt
	if reload <= 0 and visible and pos.distance_to(focus) < 33.0:
		wind = 0.001
		aim = focus
		arc = role == CROWN and cycle % 2 == 1
		if role == LOCK:
			arc = cycle % 3 == 2
		mortar = role == HERON or (role == LOCK and cycle % 3 == 1)
		game.sound("crest" if arc or mortar else "warning", pos)

func steer(game, focus: Vector3, dt: float) -> void:
	var t := age * (0.72 + (id % 3) * 0.13) + 2.3 * id
	var wave := sin(t) * 0.41
	var goal := home + Vector3(sin(t * 0.78) * 3.62, wave, cos(t) * 2.78)
	if role == DIVER:
		goal += Vector3(1.94 * cos(t * 0.83), cos(t * 0.62) * 0.51, 1.5)
		if glide > 0.0:
			goal = flank
	elif role == SHIELD:
		goal = home + Vector3(cos(t * 0.48) * 2.65, wave * 0.6, sin(t) * 1.96)
	elif role == MENDER:
		goal = home + Vector3(cos(t) * 3.69, 0.7 + wave, sin(t * 0.72) * 2.93)
		if tether > 0:
			var host = game.by_id(tether)
			if host:
				goal = host.pos + Vector3(3.21 * cos(t), 1.19, 3.21 * sin(t))
				goal.y = minf(goal.y, 5.51)
	elif role == HERON:
		goal = home + Vector3(sin(t * 0.62) * 4.7, 1.51 + wave * 1.64, cos(t) * 1.92)
	elif role == LOCK:
		goal = home + Vector3(sin(age * 0.54) * 6.51, 0.47 + sin(age * 1.1) * 0.7, cos(age * 0.63) * 2.56)
	elif role == CROWN:
		goal = home + Vector3(sin(age * 0.49) * 5.6, cos(age * 0.81) * 0.72, sin(age * 0.78) * 1.88)
	if scout:
		goal = home + Vector3(wave, wave * 0.26, 0)
	if blind > 0.3 and not boss():
		goal.x = lerpf(goal.x, focus.x, 0.69)
		goal.z = lerpf(goal.z, focus.z - 3.6, 0.51)
		goal.y += blind * 1.67
		# A player tight against a drum can block every firing angle from
		# across it. Commit to an overflight into the player's lane.
		if blind > 0.79:
			goal = focus + Vector3(1.33 if id % 2 else -1.33, 3.17, 1.34)
	if wind > 0 or stagger > 0:
		goal = pos if wind > 0 else pos - Vector3.UP * 0.23
	var margin := 3.56 if role == LOCK else 2.4 if boss() else 1.35
	goal.x = clampf(goal.x, -13.6 + margin, 13.6 - margin)
	var north := -54.7 if game.yard == 1 else -20.6
	var south := -31.8 if game.yard == 1 else 2.5
	goal.z = clampf(goal.z, north, south)
	var speed: float = 10.1 if glide > 0.0 else SAIL[role]
	var desired := ((goal - pos) * 2.65).limit_length(speed)
	for peer in game.bots:
		if peer == self or peer.health <= 0:
			continue
		var distance := pos.distance_to(peer.pos)
		var gap: float = radius + peer.radius + 1.01
		if distance < gap and distance > 0.001:
			desired += (pos - peer.pos).normalized() * (gap - distance) * 4.1
	velocity = velocity.move_toward(desired.limit_length(speed), dt * (28 if glide > 0 else 10))
	pos += velocity * dt
	pos.x = clampf(pos.x, -13.6 + margin, 13.6 - margin)
	pos.z = clampf(pos.z, north, south)
	# Cruise over machinery before the wing tips reach a solid edge.
	var clearance := 3.4 if boss() else 1.56
	for part in game.dock.solid:
		if absf(pos.x - part.centre.x) < part.span.x * 0.5 + radius and absf(pos.z - part.centre.z) < part.span.z * 0.5 + radius:
			clearance = maxf(clearance, part.top + radius + 0.14)
	pos.y = maxf(clearance, pos.y)
	slope = lerpf(slope, clampf(velocity.x * 0.073, -0.5, 0.5), 1.0 - exp(-7 * dt))
