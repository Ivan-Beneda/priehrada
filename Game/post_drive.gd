extends "res://patrol.gd"
## V-9 line thrower, interception, moving decks and reversible travel.
## A single press can only act on a visible physical socket.
## Signature of step() and the original trigger/return controls are unchanged.

const Plan := preload("res://post_plan.gd")
const GATE := 0
const SORT := 1
const RAIL := 2
const OFFICE := 3
const BOAT := 4
const TALONS := 5
const TOWERS := 6
const EYELET := 7
const HOIST := -3
const MAIL := Plan.MAIL
const BELL := Plan.BELL
const MOTION := 8.8
const JAW := 8
const EYE_HP := 4
const RING_HP := 5
const STUN := 2.44
const POST_TIME := 11.6
const SIDES := Plan.SIDES

enum { SHOT, PLATE, HOOK, CHOOSE, CLAW, DRUM, CORE, EXTRACT }

class Mark:
	var kind: int
	var at: Vector3
	var which: int
	var radius: float
	func _init(type: int, point: Vector3, slot: int, reach: float) -> void:
		kind = type
		at = point
		which = slot
		radius = reach
	func shoots() -> bool:
		return kind in [SHOT, DRUM, CORE]

var plan := Plan.new()
var marks: Array[Mark] = []
var stripped := {}
var selected := 0
var side := 0
var balcony := 0
var completed := false
var seals := 0
var hits := 0
var position := 0.0
var trolley := 0.0
var rise := 0.0
var gate_opens := 0.0
var crown := 0.0
var spool := 0.0
var tug := 0.0
var target := Vector3.ZERO
var origin := Vector3.ZERO
var finish := Vector3.ZERO
var destination := -1
var next_bank := 0
var travel_time := 0.0
var travel_total := 0.0
var bells := 0.0
var resonance := 0.0
var confirmed := false
var cuffs := [JAW, JAW]
var open := [0.0, 0.0]
var rotor := [RING_HP, RING_HP]
var iris := EYE_HP
var overload_time := 0.0
var return_lock := 0.0
var charge := 0.0
var muzzle := 0
var burst := 0
var salvo := Vector3.ZERO
var cool := 0.0
var sweep := 0.0
var sweep_age := 0.0
var wash := 0.0
var bait := 0
var counter := [false, false]
var talon_time := [0.0, 0.0]
var foam := Vector3.ZERO
var last_letter := -1

func upstream() -> bool:
	return false

func deck_side() -> int:
	return balcony if yard == TOWERS else side

func checkpoint() -> void:
	valves = 1 if side == MAIL else 2 if side == BELL else 0
	# On the twin balconies either entry is valid. Keep the chosen entry
	# in the existing route integer, including when it differs from cargo.
	if yard==TOWERS and balcony!=0 and balcony!=side:
		valves += 2
	super()

func card() -> int:
	var i := Plan.card(yard)
	return i if i >= 0 and not mask & (1 << i) else -1

func take_stamp() -> void:
	var i := card()
	if i < 0:
		return
	var point: Vector3 = Plan.STAMPS[i]
	if (boots + Vector3.UP).distance_to(point) > 1.53:
		return
	mask |= 1 << i
	last_letter = i
	hauled += 1
	total += 320
	armour = minf(100, armour + 36)
	strength = 100
	lock = 0
	sound("paper")
	impact(point, "field", 1.13)
	say("card" + str(i), 6.3)

func site() -> int:
	return 0 if balcony == MAIL else 1

func hand(index_: int) -> int:
	return -1 if index_ == 0 else 1

func boss() -> Vector3:
	# Two outriggers on a transverse rail. They then rise to the central crown.
	match yard:
		TOWERS:
			return Vector3(0, 40.94, -88)
		EYELET:
			return Vector3(0, 46.7, -96.4)
	return Vector3(2.42 * sin(yard_time * 0.52), 36.06 + 0.58 * sin(yard_time * 0.78), -84)

func jaw(i: int) -> Vector3:
	var curve := 0.0
	if yard == TALONS:
		curve = 0.72 * sin(yard_time * 1.3 + i * PI)
	return boss() + Vector3(hand(i) * (5.82 + 0.37 * curve), -0.75 + curve, 2.38)

func drum(i: int) -> Vector3:
	return boss() + Vector3(hand(i) * (8.55 if yard == TOWERS else 4.65), 0.42, 2.2)

func pupil() -> Vector3:
	return boss() + Vector3(0, 0, 2.11)

func hardpoint(index_: int) -> Vector3:
	if index_ == 2:
		return pupil()
	return jaw(index_) if yard == TALONS else drum(index_)

func lamp(i: int) -> Vector3:
	return lamp_for(yard,i,side)

func lamp_for(room: int, i: int, bank: int) -> Vector3:
	if room == RAIL:
		return [Vector3(-6, 15.58, -22.22), Vector3(0.9, 17.45, -24.4), Vector3(9.63, 15.21, -22.78)][i]
	if room == BOAT:
		return Vector3(bank * (10.97 if i != 1 else 5.51), [14.93, 23.88, 32.2][i], -57.44)
	return Plan.OPENING

func label(kind: int, point: Vector3, index_ := 0, radius_ := 0.95) -> void:
	marks.append(Mark.new(kind, point, index_, radius_))

func next_hook(bank: int, next: int = -1) -> void:
	var place := next if next >= 0 else yard + 1
	label(HOOK, Plan.arrival(place, bank, true), bank, 1.2)

func trace(shooting: bool, ray: Vector3) -> Mark:
	var result: Mark
	var best := INF
	var start := eye()
	for m in marks:
		if m.shoots() != shooting:
			continue
		var distance := start.distance_to(m.at)
		if distance < 0.001 or distance > 47:
			continue
		var axis := start.direction_to(m.at)
		if axis.dot(ray) <= 0.0:
			continue
		var angle := axis.cross(ray).length()
		var cone := (0.0 if assist == 0 else 0.044 if assist == 1 else 0.095)
		if not shooting:
			cone += 0.048 if assist == 0 else 0.087
		if angle <= cone + m.radius / distance and angle < best and plan.sight(start, m.at):
			result = m
			best = angle
	# A visible route cursor is also a direct selection when a crossing
	# has one safe destination. No enforced 180 degree turn on a phone.
	if not result and not shooting and marks.size() == 1 and marks[0].kind == HOOK and yard == TOWERS and not completed:
		result = marks[0]
	return result

func projectile(mark: Mark, point: Vector3) -> void:
	impact(point, "direct", 0.78)
	hit_time = 0.145
	sound("strike", point)
	total += 12
	var slot := mark.which
	match mark.kind:
		SHOT:
			hits += 1
			if hits < (3 if yard == GATE else 2):
				return
			hits = 0
			seals += 1
		DRUM:
			if yard == TALONS:
				cuffs[slot] = maxi(0, cuffs[slot] - 1)
				if cuffs[slot] != 0:
					return
			else:
				rotor[slot] = maxi(0, rotor[slot] - 1)
				if rotor[slot] != 0:
					return
		CORE:
			iris = maxi(0, iris - 1)
			if iris != 0:
				return
	impact(mark.at, "break", 2.14 if yard >= TALONS else 1.12)
	sound("crash", mark.at)
	if yard >= TALONS:
		total += 250
		strength = minf(100.0, strength + 22)
		if yard == EYELET and iris == 0:
			say("exposed", 5.0)
		elif yard == TOWERS:
			say("change" if rotor[1 - slot] > 0 else "climb", 4.85)

func unpin(slot: int) -> void:
	if cuffs[slot] <= 0:
		return
	open[slot] = 3.8 - level * 0.47
	if muzzle == slot:
		charge = 0.0
		cool = 1.52
	impact(jaw(slot), "field", 1.24)
	sound("clang", jaw(slot))

func damage(machine: Machine, power: float, bounce: bool) -> void:
	# Postal clasps never open voluntarily. Rip a plate or send their own
	# bolt back. Their timing and model are separate from the Rak guards.
	if machine.role == Machine.SHIELD:
		if not bounce and machine.open <= 0.0:
			impact(machine.pos, "shell", 0.67)
			blocked = 0.66
			sound("clang", machine.pos)
			return
		if bounce:
			machine.interrupt(STUN)
	super(machine, power, bounce)

func beam() -> void:
	var ray := look()
	var m := trace(true, ray)
	var drone := closest(ray)
	var end := dock.strike(eye(), eye() + ray * 46.0)
	if drone and (not m or eye().distance_to(drone.pos) < eye().distance_to(m.at)):
		struck += 1
		end = drone.pos - ray * drone.radius * 0.78
		damage(drone, 24.0 if level == 0 else 22.0, false)
	elif m:
		struck += 1
		end = m.at - ray * m.radius * 0.42
		projectile(m, end)
	elif end.distance_to(eye()) < 45:
		impact(end, "shell", 0.41)
	else:
		var lock_on := trace(false, ray)
		if lock_on:
			blocked = 0.64
			end = lock_on.at
			impact(end, "shell", 0.41)
			sound("clang", end)
	events.append(["beam", end])
	sound("rivet")
	shots += 1
	trigger = 0.164
	quiet = 0.25
	heat = minf(100, heat + 11.73)
	if heat >= 100:
		sound("vent")
		hot = VENT

func ring_bell() -> void:
	if side != BELL or yard < BOAT:
		return
	resonance = 1.25
	bells = 7.15
	for b in bolts:
		if not b.returning and b.left > 0:
			impact(b.pos, "field", 0.55)
			b.left = 0
	for m in bots:
		m.interrupt(1.37)
	sound("bell")
	impact(plan.centre, "field", 1.47)

func reflect_socket(slot: int) -> void:
	var at := hardpoint(slot)
	impact(at, "field", 1.04)
	sound("join", at)
	match yard:
		TALONS:
			unpin(slot)
		TOWERS:
			if slot == site() and counter[slot] and rotor[slot] > 0:
				projectile(Mark.new(DRUM, at, slot, 1), at)
		EYELET:
			overload_time = maxf(overload_time, 4.16)
			return_lock = 0.93
			if iris > 0:
				say("reflected", 3.8)

func flight(b: Bolt, dt: float) -> void:
	if b.owner <= HOIST and b.returning:
		var slot := HOIST - b.owner
		var point := hardpoint(slot)
		var prev := b.pos
		b.pos = b.pos.move_toward(point, dt * 38.0)
		if not dock.sight(prev, b.pos):
			b.left = 0
			impact(prev, "field", 0.54)
		elif point.distance_to(b.pos) < 0.96:
			b.left = 0
			reflect_socket(slot)
		return
	super(b, dt)

func cast(slot: int, spread: int) -> void:
	var at := hardpoint(slot)
	var ray := at.direction_to(salvo)
	for i in spread:
		var b := Bolt.new()
		launched += 1
		b.id = launched
		b.pos = at + ray * 0.95
		b.owner = HOIST - slot
		b.damage = 16.0 if slot == 2 else 12.0
		b.dir = ray.rotated(Vector3.UP, (i - 0.5 * (spread - 1)) * 0.124) * (11.57 + level * 2.12)
		bolts.append(b)
	sound("blast", at)
	impact(at, "shell", 1.13)

func pull(mark: Mark) -> void:
	tug = 0.43
	target = mark.at
	sound("hook")
	match mark.kind:
		PLATE:
			var bot := by_id(mark.which)
			if bot:
				bot.interrupt(STUN + 0.55)
				impact(bot.pos, "field", 1.13)
				# Armour regenerates. Award skill points once per machine.
				if not stripped.has(mark.which):
					stripped[mark.which] = true
					total += 28
		CLAW:
			unpin(mark.which)
		CHOOSE:
			# It takes a second release and press. Neither a held button nor an
			# accidental brush past the switch can commit the route.
			if selected == mark.which:
				confirmed = true
				say("takeboat" if selected == MAIL else "takebell", 5.6)
			else:
				selected = mark.which
				confirmed = false
				say("mail" if selected == MAIL else "bell", 7.2)
			sound("join")
		EXTRACT:
			state = ARRIVAL
			ending_time = 0
			guard = false
			charge = 0
			bolts.clear()
			impact(pupil(), "break", 3.9)
			sound("crest")
			total += 1600
			if pristine:
				perfect += 1
		HOOK:
			next_bank = mark.which
			destination = TOWERS if yard == TOWERS and not completed else yard + 1
			origin = boots
			finish = Plan.arrival(destination, next_bank)
			travel_total = 0.24 if reduced else clampf(0.62 + origin.distance_to(finish) * 0.041, 0.95, 1.86)
			travel_time = travel_total
			guard = false
			bolts.clear()
			sound("haul")
	spool = 0.64 if mark.kind != CHOOSE else 0.22

func fly(dt: float, look_delta: Vector2, keys: int) -> void:
	yaw = wrapf(yaw + look_delta.x, -PI, PI)
	pitch = clampf(pitch - look_delta.y, -1.32, 1.32)
	travel_time = maxf(0, travel_time - dt)
	var t := 1.0 - travel_time / travel_total
	boots = origin.lerp(finish, smoothstep(0, 1, t))
	boots.y += sin(PI * t) * (3.53 if destination == TOWERS else 2.52)
	if reduced:
		boots = origin if t < 0.5 else finish
	if travel_time <= 0:
		var heading := yaw
		var elevation := pitch
		if destination == yard:
			balcony = next_bank
			plan.berth(yard, balcony)
			foot(finish)
			destination = -1
			cool = maxf(1.44, cool)
			charge = 0.0
			sweep_age = minf(0.57, sweep_age)
		else:
			if pristine:
				perfect += 1
			if destination == BOAT:
				side = next_bank
			if destination == TOWERS:
				balcony = next_bank
			total += 210
			enter(8, destination)
		# No forced change of view even with reduced motion enabled.
		yaw = heading
		pitch = elevation
		landing = 0.105
		sound("land")
	last_keys = keys
