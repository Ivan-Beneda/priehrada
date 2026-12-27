extends "res://stride.gd"
## Pulse tool, active return field and machinery. Beam hits use a finite ray.
## Each orange shot has a real path and can be intercepted in flight.

const Watch := preload("res://watch.gd")
const Machine := preload("res://machine.gd")
const HOLD := 0.148
const VENT := 1.24
const FIELD := 2.25
const HIT := [12.0, 10.0, 14.0, 12.0, 11.0, 18.0, 12.0]
const SHOT_SPEED := [9.4, 11.6, 10.3, 10.4, 10.1, 0.0, 10.9]
const DAMAGE := [0.55, 1.0, 1.35]

class Bolt:
	var id := 0
	var pos: Vector3
	var dir: Vector3
	var owner: int
	var damage: float
	var left := 4.12
	var returning := false
	var ring := false
	var range_m := 0.0
	var spent := false
	var fuse := 0.0
	var radius := 0.0

var watch := Watch.new()
var circuit := 0
var arc_time := 0.0
var arc_from := Vector3.ZERO
var arc_to := Vector3.ZERO
var wave_time := 0.0
var wave_from := Vector3.ZERO
var sector := 0
var yard := 0
var level := 1
var dynamo := 0.0
var overload := 0.0
var assist := 1
var armour := 100.0
var heat := 0.0
var hot := 0.0
var trigger := 0.0
var quiet := 0.0
var guard := false
var strength := 100.0
var lock := 0.0
var shield_time := 0.0
var recovery := 0.0
var hit_time := 0.0
var hurt_time := 0.0
var saved := 0.0
var blocked := 0.0
var damage_from := Vector3.ZERO
var sequence := 0
var launched := 0
var shots := 0
var struck := 0
var returned := 0
var fallen := 0
var total := 0
var bots: Array[Machine] = []
var bolts: Array[Bolt] = []
var captain: Machine

func upstream() -> bool:
	return sector >= 4

func reload_tool() -> void:
	circuit = 0
	arc_time = 0
	wave_time = 0
	armour = 100.0
	dynamo = 76.0 if sector == 1 else 0.0
	overload = 0
	heat = 0.0
	hot = 0.0
	trigger = 0
	quiet = 0
	guard = false
	strength = 100.0
	lock = 0.0
	shield_time = 0.0
	recovery = 0.0
	hit_time = 0.0
	hurt_time = 0.0
	saved = 0.0
	blocked = 0.0
	bolts.clear()
	bots.clear()
	captain = null

func spawn(role: int, spot: Vector3, training := false) -> Machine:
	sequence += 1
	var machine := Machine.new(sequence, role, spot, level, training)
	if machine.boss():
		captain = machine
	bots.append(machine)
	return machine

func by_id(code: int) -> Machine:
	for part in bots:
		if part.id == code and part.health > 0:
			return part
	return null

func closest(direction: Vector3) -> Machine:
	var best: Machine
	var least := 52.0
	var start := eye()
	for piece in bots:
		if piece.health <= 0:
			continue
		var delta := piece.pos - start
		var along := direction.dot(delta)
		if along < 0 or along >= least:
			continue
		var tolerance := piece.radius + minf(along, 24.0) * (0.023 if assist == 1 else 0.055 if assist == 2 else 0.0)
		var distance := (delta - direction * along).length()
		if distance <= tolerance and dock.sight(start, piece.pos):
			best = piece
			least = along
	return best

func impact(point: Vector3, effect: String, force: float) -> void:
	events.append(["sparks", point, effect, force])

func source() -> Vector3:
	return Dock.TURBINES[yard]

func linked() -> bool:
	return captain != null and captain.phase > 0 and bots.size() > 1

func coil_target(direction: Vector3) -> bool:
	if dynamo <= 0.0:
		return false
	var delta := source() - eye()
	var along := direction.dot(delta)
	if along < 0 or along >= 42:
		return false
	var tolerance := 0.711 + minf(along, 24.0) * (0.024 * assist)
	return (delta - direction * along).length() <= tolerance and dock.sight(eye(), source())

func trip_dynamo(amount: float) -> void:
	dynamo = maxf(0, dynamo - amount)
	overload = 0.14
	hit_time = 0.129
	impact(source(), "field", 0.82 if dynamo > 0 else 1.76)
	sound("strike" if dynamo > 0 else "break", source())
	if dynamo <= 0:
		total += 170
		events.append(["offline"])
		for bot in bots:
			bot.interrupt(1.16)

func damage(machine: Machine, power: float, bounce: bool) -> void:
	if machine.health <= 0:
		return
	if dynamo > 0:
		trip_dynamo(76.0 if bounce else 2.0)
		if not bounce:
			blocked = 0.72
			return
	if machine.boss() and linked() and not bounce:
		impact(machine.pos, "shell", 0.84)
		sound("clang", machine.pos)
		blocked = 0.72
		return
	if machine.armoured() and not bounce:
		power *= 0.135
		blocked = 0.52
		impact(machine.pos, "shell", 0.68)
		sound("clang", machine.pos)
	else:
		machine.hurt = 0.132
		impact(machine.pos, "direct", 1.15 if bounce else 0.71)
		hit_time = 0.137
		sound("strike", machine.pos)
	if bounce:
		if machine.boss():
			machine.open = 0.86
			# Recover between volleys so the final patrol remains active.
			power *= 0.43
		else:
			machine.interrupt(1.37)
	machine.health -= power
	if machine.boss() and machine.cap() > 0:
		var threshold := machine.maximum * machine.cap() / 3.0
		if machine.health <= threshold:
			machine.health = threshold
			machine.phase += 1
			machine.interrupt(0.9)
			machine.cycle = 1
			machine.turn += 1.0
			sound("join", machine.pos)
			events.append(["phase", machine.phase])
			var x := 9.4 if machine.phase == 1 else -9.4
			if machine.role == Machine.LOCK:
				spawn(Machine.MENDER if machine.phase == 1 else Machine.HERON, Vector3(x, 3.69, -44.31))
				spawn(Machine.DIVER if machine.phase == 1 else Machine.SHIELD, Vector3(-x, 3.23, -42.1))
			else:
				spawn(Machine.SCOUT if machine.phase == 1 else Machine.DIVER, Vector3(x, 3.6, -45.6))
	if machine.health > 0:
		return
	impact(machine.pos, "break", 2.49 if machine.boss() else 1.31)
	fallen += 1
	total += [140, 180, 240, 1250, 225, 260, 1670][machine.role]
	strength = minf(100, strength + 16)
	heat = maxf(0, heat - 12.6)
	sound("crash", machine.pos)

func arc_hit(origin: Machine) -> void:
	# Conductive kit. Every fourth connected shot jumps to one visible peer.
	# Without a second conductor it discharges on the original target.
	circuit += 1
	if circuit < 4:
		return
	circuit = 0
	var peer: Machine
	var reach := 11.5
	for candidate in bots:
		if candidate == origin or candidate.health <= 0 or (candidate == captain and linked()):
			continue
		var distance := candidate.pos.distance_to(origin.pos)
		if distance <= reach and dock.sight(candidate.pos, origin.pos):
			reach = distance
			peer = candidate
	if not peer:
		if origin.health > 0 and not (origin == captain and linked()):
			damage(origin, 14.0, false)
		return
	arc_from = origin.pos
	arc_to = peer.pos
	arc_time = 0.21
	damage(peer, 39.0, false)
	sound("shield", peer.pos)

func relief() -> void:
	# The pressure valve is driven by the existing dash, including its cooldown.
	wave_time = 0.32
	wave_from = boots + Vector3.UP * 0.12
	heat = maxf(0, heat - 43)
	if heat <= 0:
		hot = 0
	var freed := 0
	for bolt in bolts:
		if not bolt.returning and not bolt.ring and bolt.pos.distance_to(eye()) < 4.92:
			bolt.left = 0
			freed += 1
			impact(bolt.pos, "field", 0.45)
	for machine in bots:
		if not machine.boss() and machine.pos.distance_to(eye()) < 6.14 and dock.sight(eye(), machine.pos):
			machine.interrupt(1.11)
	armour = minf(100, armour + freed * 3)
	sound("parry")

func beam() -> void:
	var direction := look()
	var target := closest(direction)
	var endpoint := dock.strike(eye(), eye() + direction * 46.0)
	var lamp := watch.visible_lamp(eye(), direction, dock, yard, assist)
	if lamp >= 0:
		struck += 1
		endpoint = watch.relay(lamp, yard) - direction * 0.63
		if watch.tune(lamp):
			hit_time = 0.132
			total += 80
			impact(endpoint, "field", 0.69)
			sound("buoy" if not watch.tuning else "strike", endpoint)
		else:
			impact(endpoint, "shell", 0.48)
			sound("clang", endpoint)
	elif coil_target(direction) and (not target or eye().distance_to(source()) <= eye().distance_to(target.pos)):
		struck += 1
		endpoint = source() - direction * 0.41
		trip_dynamo(19)
	elif target:
		struck += 1
		endpoint = target.pos - direction * target.radius * 0.71
		damage(target, 20.0 if level == 0 else 19.0, false)
		if upstream() and watch.kit == Watch.ARC:
			arc_hit(target)
	elif endpoint.distance_to(eye()) < 45:
		impact(endpoint, "shell", 0.41)
	events.append(["beam", endpoint])
	sound("pulse")
	shots += 1
	trigger = HOLD * (1.36 if watch.tuning else 1.0)
	quiet = 0.273
	heat = minf(100.0, heat + 10.34)
	if heat >= 100:
		sound("vent")
		hot = VENT

func prep_tool(dt: float, keys: int) -> void:
	watch.mistake = maxf(0, watch.mistake - dt)
	watch.confirmed = maxf(0, watch.confirmed - dt)
	arc_time = maxf(0, arc_time - dt)
	wave_time = maxf(0, wave_time - dt)
	hot = maxf(0, hot - dt)
	trigger = maxf(0, trigger - dt)
	quiet = maxf(0, quiet - dt)
	blocked = maxf(0, blocked - dt)
	overload = maxf(0, overload - dt)
	lock = maxf(0, lock - dt)
	hurt_time = maxf(0, hurt_time - dt)
	hit_time = maxf(0, hit_time - dt)
	saved = maxf(0, saved - dt)
	recovery = maxf(0, recovery - dt)
	if hot > 0:
		heat = minf(heat, hot * 100.0 / VENT)
	elif quiet <= 0:
		heat = maxf(0, heat - dt * 33.0)
	var was := guard
	guard = (keys & RETURN) != 0 and lock <= 0
	if guard:
		shield_time += dt
		strength = maxf(0, strength - dt * (20.6 + 4.2 * level))
		if not was:
			sound("shield")
		if strength <= 0:
			lock = 1.66
			guard = false
			sound("empty")
	else:
		shield_time = 0.0
		strength = minf(100, strength + dt * 27.0)
	if keys & FIRE and not guard and trigger <= 0.0 and hot <= 0.0:
		beam()
	if recovery <= 0 and level < 2:
		var floor_health := 60.0 if level == 0 else 37.0
		if armour < floor_health:
			armour = minf(floor_health, armour + 9.0 * dt)

func volley(owner: Machine, count: int) -> void:
	var ray := (owner.aim - owner.pos).normalized()
	var tip: Vector3 = owner.pos + ray * float(Machine.SOCKET[owner.role])
	sound("blast", owner.pos)
	for i in count:
		launched += 1
		var b := Bolt.new()
		b.id = launched
		b.pos = tip
		b.damage = HIT[owner.role]
		b.owner = owner.id
		var spread := 0.0
		if count > 1:
			spread = (i - (count - 1) * 0.5) * (0.125 if count > 2 else 0.078)
		var pace: float = SHOT_SPEED[owner.role] * (0.81 + level * 0.19)
		b.dir = ray.rotated(Vector3.UP, spread) * pace
		bolts.append(b)

func barrage(owner: Machine) -> void:
	var boss := owner.role == Machine.LOCK
	var count := 1 + owner.phase if boss else 1
	var focus := owner.aim
	for i in count:
		var b := Bolt.new()
		launched += 1
		b.id = launched
		b.owner = owner.id
		b.fuse = 1.93 - 0.21 * level + 0.19 * i
		b.left = b.fuse
		b.radius = 2.67 if boss else 2.39
		var x := focus.x + (0.0 if i == 0 else -4.17 if i == 1 else 4.17)
		b.pos = Vector3(clampf(x, -13.1, 13.1), 0.061, clampf(focus.z, -55.32, 4.03))
		b.pos.y += dock.floor_at(b.pos)
		b.damage = 21 if boss else 18
		bolts.append(b)
	sound("blast", owner.pos)

func detonate(b: Bolt) -> void:
	if b.left > 0:
		return
	impact(b.pos + Vector3.UP * 0.12, "break", 1.45)
	sound("wave", b.pos)
	var gap := Vector2(boots.x - b.pos.x, boots.z - b.pos.z).length()
	if gap <= b.radius and absf(boots.y - b.pos.y) < 0.73:
		receive(b.pos - Vector3.FORWARD, b.damage)

func surge(origin: Vector3, source: int) -> void:
	var b := Bolt.new()
	launched += 1
	b.id = launched
	b.pos = Vector3(origin.x, 0.11, origin.z)
	b.dir = Vector3.ZERO
	b.owner = source
	b.damage = 17
	b.ring = true
	sound("wave", origin)
	bolts.append(b)

func receive(origin: Vector3, amount: float) -> void:
	if hurt_time > 0.205 or boost > 0 or armour <= 0:
		return
	damage_from = origin
	armour = maxf(0, armour - amount * DAMAGE[level])
	recovery = 4.5
	hurt_time = 0.57
	sound("damage")

func ripple(b: Bolt, dt: float) -> void:
	b.range_m += dt * (6.7 + 1.5 * level)
	var radius := Vector2(boots.x - b.pos.x, boots.z - b.pos.z).length()
	if absf(radius - b.range_m) <= 0.43 and not b.spent:
		b.spent = true
		if boots.y < 0.46:
			receive(b.pos, b.damage)
	if b.range_m > 34:
		b.left = 0

func intercept(b: Bolt, from: Vector3) -> void:
	b.returning = true
	b.left = 1.92
	saved = 0.51
	returned += 1
	var timed := shield_time <= 0.45
	total += 80 if timed else 45
	strength = minf(100, strength + (19.0 if timed else 7.0))
	heat = maxf(0, heat - (24 if timed else 13))
	if heat <= 0:
		hot = 0.0
	sound("parry")
	impact(from, "field", 0.52)

func flight(b: Bolt, dt: float) -> void:
	var old := b.pos
	if b.returning:
		var owner := by_id(b.owner)
		if not owner:
			b.left = 0.0
			impact(old, "field", 0.33)
			return
		b.dir = old.direction_to(owner.pos) * 34.0
		b.pos = old.move_toward(owner.pos, dt * 34.0)
		if not dock.sight(old, b.pos):
			impact(old, "field", 0.52)
			b.left = 0.0
			return
		if b.pos.distance_to(owner.pos) < owner.radius + 0.11:
			damage(owner, 86.0, true)
			b.left = 0.0
		return
	b.pos += b.dir * dt
	if b.pos.y < 0.05 or not dock.sight(old, b.pos):
		impact(old, "shell", 0.5)
		b.left = 0.0
		return
	var mid := boots + Vector3.UP * 1.05
	var direction := b.pos - mid
	if guard and direction.length() <= FIELD and look().dot(direction.normalized()) > 0.212:
		intercept(b, b.pos)
		return
	var touch := Vector3(boots.x, clampf(b.pos.y, boots.y + 0.32, boots.y + 1.55), boots.z)
	if b.pos.distance_squared_to(touch) < 0.278:
		receive(old - b.dir * 0.4, b.damage)
		b.left = 0.0

func combat(dt: float, keys: int) -> void:
	prep_tool(dt, keys)
	for part in bots:
		if part.health > 0.0:
			part.tick(self, dt)
	for i in range(bolts.size() - 1, -1, -1):
		var b := bolts[i]
		if b.left <= 0:
			bolts.remove_at(i)
			continue
		b.left -= dt
		if b.fuse > 0:
			detonate(b)
		elif b.ring:
			ripple(b, dt)
		else:
			flight(b, dt)
		if b.left <= 0:
			bolts.remove_at(i)
	for i in range(bots.size() - 1, -1, -1):
		if bots[i].health <= 0:
			bots.remove_at(i)
	if captain and captain.health <= 0:
		captain = null
