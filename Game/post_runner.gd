extends "res://post_drive.gd"
## Eight landings, two payloads, one set of interlocked caissons.
## The moving trolley, locks, opponents and final hoist share a fixed clock.

func begin(difficulty: int) -> void:
	side = 0
	balcony = 0
	last_letter = -1
	voyage(difficulty)

func restore(point: Array) -> void:
	sequence = point[0]
	launched = point[1]
	shots = point[2]
	returned = point[3]
	fallen = point[4]
	total = point[5]
	struck = point[6]
	mask = point[7]
	hauled = point[8]
	valves = point[9]
	perfect = point[10]
	side = MAIL if valves in [1,3] else BELL if valves in [2,4] else 0
	balcony = -side if valves>2 else side
	last_letter = -1
	for i in 3:
		if mask & (1 << i):
			last_letter = i

func enter(_area: int, station: int, retry := false) -> void:
	var carry := awakened and not retry and station > 0
	var last_armour := armour
	sector = 8
	yard = station
	if retry:
		attempts += 1
		restore(backup)
	else:
		checkpoint()
	reload_tool()
	if carry:
		armour = minf(100, maxf(54.0, last_armour + (24.0 if station >= TALONS else 35.0)))
	if yard == TOWERS and balcony == 0:
		balcony = side
	else:
		if yard != TOWERS:
			balcony = 0
	dock = plan
	plan.berth(yard, deck_side())
	foot(Plan.arrival(yard, deck_side()))
	awakened = carry
	state = DEFEND
	pristine = true
	yard_time = 0.0
	stage_intro = 4.65
	ending_time = 0.0
	selected = side
	confirmed = side != 0
	completed = false
	destination = -1
	travel_time = 0.0
	tug = 0
	spool = 0
	seals = 0
	hits = 0
	wave = 0
	position = 0.0
	trolley = 1.0 if yard > RAIL else 0.0
	rise = 1.0 if yard > BOAT else 0.0
	gate_opens = 1.0 if yard > GATE else 0.0
	crown = 1.0 if yard == EYELET else 0.0
	bells = 4.9
	resonance = 0
	charge = 0
	burst = 0
	muzzle = 0
	salvo = Vector3.ZERO
	cool = 2.67
	sweep = 6.72 if yard == TALONS else 5.84
	sweep_age = 0
	wash = 0
	bait = 0
	counter = [false, false]
	talon_time = [0.0, 0.0]
	cuffs = [JAW, JAW] if yard <= TALONS else [0, 0]
	open = [0.0, 0.0]
	rotor = [RING_HP, RING_HP]
	iris = EYE_HP
	overload_time = 0
	return_lock = 0
	stripped.clear()
	marks.clear()
	match yard:
		SORT:
			patrol_bot(Machine.SHIELD, -1.85, 3.64, -8.7, 2.15)
		TALONS:
			cool = 3.28
		TOWERS:
			sweep = 1.86
			cool = 1.03
		EYELET:
			cool = 1.53
			sweep = 8.18
	say("leg" + str(yard), 6.0)
	events.append(["enter", sector, yard, retry])
	tag()

func patrol_bot(shape: int, x: float, y: float, z: float, delay: float) -> void:
	var local := Vector3(x, y, z)
	var m := spawn(shape, local)
	m.pos = plan.centre + local
	m.reload = delay
	m.facing = m.pos.direction_to(eye()).slide(Vector3.UP).normalized()
	if shape == Machine.SHIELD:
		m.maximum = [109.0, 132.0, 151.0][level]
		m.health = m.maximum
		m.radius = 1.02

func fleet(dt: float) -> void:
	for m in bots:
		if m.health <= 0.0:
			continue
		m.age += dt
		m.turn += dt * (2.31 + m.wind)
		m.open = maxf(0, m.open - dt)
		m.hurt = maxf(0, m.hurt - dt)
		m.stagger = maxf(0, m.stagger - dt)
		var suit := m.role == Machine.SHIELD
		var point := plan.centre + m.home
		var angle := m.age * (0.66 if suit else 1.18) + m.id * 1.06
		point.x += sin(angle) * (1.4 if suit else 3.34)
		point.y += cos(angle * 1.45) * 0.62 - (0.54 if m.stagger > 0 else 0.0)
		point.z += cos(angle * 0.64) * 0.86
		if m.wind > 0:
			point = m.pos
		m.velocity = (point - m.pos) * (2.55 if suit else 3.64)
		m.pos = m.pos.lerp(point, 1.0 - exp(-dt * (2.55 if suit else 3.64)))
		var aim := m.pos.direction_to(eye())
		m.facing = aim.slide(Vector3.UP).normalized()
		m.slope = asin(clampf(aim.y, -1.0, 1.0))
		if m.stagger > 0:
			continue
		if m.wind > 0:
			m.wind = maxf(0, m.wind - dt)
			if m.wind > 0.59:
				m.aim = boots + Vector3.UP
			if m.wind == 0.0:
				volley(m, 3 if suit else 2 if m.role == Machine.DIVER else 1)
				m.cycle += 1
				m.reload = (2.29 if suit else 1.91) - 0.24 * level
		else:
			m.reload = maxf(0, m.reload - dt)
			if m.reload <= 0 and dock.sight(m.pos, eye()):
				m.wind = Machine.WARNING[m.role]
				m.aim = boots + Vector3.UP
				sound("warning", m.pos)

func wash_time() -> float:
	if yard == TOWERS:
		return [6.25, 4.7, 3.35][level]
	return 2.1 if level == 0 else 1.82 if level == 1 else 1.53

func spray(dt: float) -> void:
	wash = maxf(0, wash - dt)
	if wash > 0:
		return
	if sweep_age > 0:
		sweep_age = maxf(0, sweep_age - dt)
		if sweep_age <= 0:
			wash = 0.84
			foam = Vector3(plan.centre.x, plan.centre.y, plan.centre.z - plan.radius.y)
			sound("wash")
			if boots.y < plan.centre.y + 0.48 and boost == 0:
				receive(foam, 15.0)
			else:
				total += 45
			sweep = [8.14, 6.88, 6.17][level]
		return
	sweep = maxf(0.0, sweep - dt)
	if sweep <= 0:
		sweep_age = wash_time()
		sound("whistle")

func drop_hammer(dt: float) -> void:
	# Bait the hoist. A miss pulls the protective shoe off the pulley
	# on the FAR side of the same line. A hit never permanently blocks it.
	wash = maxf(0, wash - dt)
	if wash > 0:
		return
	if sweep_age > 0:
		sweep_age = maxf(0, sweep_age - dt)
		if sweep_age <= 0:
			wash = 1.02
			foam = Plan.deck(TOWERS, bait)
			sound("wash")
			impact(foam + Vector3.UP, "break", 2.26)
			if balcony == bait:
				receive(foam, 24.0)
				say("evade", 4.2)
			else:
				counter[site()] = true
				impact(drum(site()), "field", 1.69)
				sound("crash", drum(site()))
				total += 105
				say("tricked", 3.85)
			sweep = 2.25
		return
	if counter[site()] and rotor[site()] > 0:
		return
	sweep = maxf(0, sweep - dt)
	if sweep <= 0:
		bait = balcony
		sweep_age = wash_time()
		sound("whistle")

func hoist(dt: float) -> void:
	for i in 2:
		open[i] = maxf(0, float(open[i]) - dt)
		talon_time[i] = maxf(0, float(talon_time[i]) - dt)
	overload_time = maxf(0, overload_time - dt)
	return_lock = maxf(0, return_lock - dt)
	if completed or (yard == EYELET and iris == 0):
		charge = 0
		sweep_age = 0
		wash = 0
		return
	if yard == TOWERS:
		drop_hammer(dt)
	elif yard != EYELET or rotor[0] > 0 or rotor[1] > 0:
		spray(dt)
	if yard == TOWERS and rotor[site()] == 0:
		charge = 0
		return
	if charge > 0:
		charge = maxf(0, charge - dt)
		if charge > 0.51:
			salvo = boots + Vector3.UP
		if charge <= 0:
			cast(muzzle, 5 if yard == TOWERS else 3 if yard == TALONS else 1)
			if yard != TALONS:
				burst += 1
			cool = (1.19 if yard == EYELET else 1.63) - 0.21 * level
		return
	cool = maxf(0, cool - dt)
	if cool > 0 or return_lock > 0 or (yard == EYELET and overload_time > 0):
		return
	match yard:
		TALONS:
			muzzle = burst % 2
			if cuffs[muzzle] == 0 or open[muzzle] > 0:
				muzzle = 1 - muzzle
			if cuffs[muzzle] == 0 or open[muzzle] > 0:
				return
		TOWERS:
			muzzle = site()
		EYELET:
			muzzle = 2
	salvo = boots + Vector3.UP
	charge = (1.61 if yard == EYELET else 1.39) - 0.13 * level
	if yard == TALONS:
		talon_time[muzzle] = charge + (2.31 if level == 0 else 1.54)
		# Alternate the vulnerable jaw even if the previous cast is reeled away.
		burst += 1
	sound("warning", hardpoint(muzzle))

func locking() -> bool:
	return seals < 3 and position >= float(seals) / 3.0 - 0.00001

func travel_car(dt: float) -> void:
	# Two mechanisms use the same ratchet. The car cannot overshoot the
	# next stop even if the display rendered fewer frames during the climb.
	var last := position
	var limit := float(seals) / 3.0
	position = minf(limit, position + dt / (MOTION if yard == RAIL else 11.84))
	if last == position:
		return
	if last == float(seals - 1) / 3.0:
		sound("ratchet")
	var fraction := smoothstep(0, 1, position)
	boots += plan.travel(fraction)
	if yard == RAIL:
		trolley = fraction
		if wave == 0 and position >= 0.12:
			wave = 1
			patrol_bot(Machine.SCOUT, 5.6, 3.72, -8.41, 1.74)
		if wave == 1 and position >= 0.48:
			wave = 2
			patrol_bot(Machine.DIVER, -4.58, 2.73, -7.52, 1.98)
	else:
		rise = fraction
		if wave == 0 and position >= 0.08:
			wave = 1
			patrol_bot(Machine.SHIELD, -side * 3.1, 4.13, -12.2, 1.7)
		if wave == 1 and position >= 0.48:
			wave = 2
			patrol_bot(Machine.DIVER, side * 4.67, 3.32, -11.2, 1.48)
			patrol_bot(Machine.SCOUT, -side * 4.89, 3.87, -13.1, 2.14)
	if position == limit:
		sound("join")

func unlock() -> void:
	if completed:
		return
	completed = true
	charge = 0
	sweep_age = 0
	wash = 0
	bolts.clear()
	sound("clear")
	if radio_time < 2.0:
		say("out" + str(yard), 5.5)

func progress(dt: float) -> void:
	match yard:
		GATE:
			if seals > 0:
				if gate_opens == 0:
					sound("ratchet")
					say("gate", 6.2)
				gate_opens = minf(1, gate_opens + dt * 0.515)
				if gate_opens >= 1:
					unlock()
		SORT:
			if bots.is_empty() and not completed:
				if wave == 0:
					wave = 1
					patrol_bot(Machine.SCOUT, -3.64, 3.19, -10.47, 2.1)
					patrol_bot(Machine.SHIELD, 4.44, 3.52, -10.81, 2.7)
					say("twins", 4.8)
				else:
					unlock()
		RAIL, BOAT:
			travel_car(dt)
			if position >= 1.0 and bots.is_empty():
				unlock()
		OFFICE:
			completed = confirmed
		TALONS:
			if cuffs[0] + cuffs[1] == 0:
				unlock()
		TOWERS:
			if rotor[0] + rotor[1] == 0:
				if not completed:
					sound("ratchet")
				unlock()
				var before := crown
				crown = 1.0 if reduced else minf(1.0,crown+dt/1.12)
				if before<1.0 and crown>=1.0:
					sound("join")
		EYELET:
			if iris <= 0:
				unlock()

func tag() -> void:
	marks.clear()
	if state != DEFEND or travel_time > 0:
		return
	for m in bots:
		if m.health > 0 and m.role == Machine.SHIELD and m.open <= 0:
			label(PLATE, m.pos, m.id, 1.17)
	if yard == OFFICE:
		if confirmed:
			next_hook(selected)
		for bank in SIDES:
			if not confirmed or selected != bank:
				label(CHOOSE, Plan.socket(bank), bank, 0.93)
		return
	if completed:
		match yard:
			TOWERS:
				if crown>=1.0:
					next_hook(side)
			TALONS:
				next_hook(side)
				next_hook(-side)
			EYELET:
				label(EXTRACT, pupil(), 2, 1.73)
			_:
				next_hook(side)
		return
	match yard:
		GATE:
			if seals == 0:
				label(SHOT, lamp(0))
		RAIL, BOAT:
			if locking():
				label(SHOT, lamp(seals), seals, 0.89)
		TALONS:
			for i in 2:
				if cuffs[i] > 0 and (open[i] > 0 or talon_time[i] > 0):
					label(DRUM if open[i] > 0 else CLAW, jaw(i), i, 1.54)
		TOWERS:
			var i := site()
			if rotor[i] > 0 and counter[i]:
				label(DRUM, drum(i), i, 1.68)
			elif sweep_age > 0 and bait == balcony:
				next_hook(-balcony, TOWERS)
		EYELET:
			if overload_time > 0 or (rotor[0] == 0 and rotor[1] == 0):
				label(CORE, pupil(), 2, 1.46)
			else:
				for i in 2:
					if rotor[i] > 0:
						label(DRUM, drum(i), i, 1.42)

func step(dt: float, stick: Vector2, camera_delta: Vector2, keys: int) -> void:
	events.clear()
	if state == DEAD or state == WON:
		return
	var edge := keys & ~last_keys
	if state == ARRIVAL:
		var before := ending_time
		ending_time = minf(POST_TIME, ending_time + dt)
		for beat in [1.32, 4.5, 6.35, 9.18]:
			if before < beat and ending_time >= beat:
				sound("ratchet" if beat < 2 else "bell" if side == BELL else "paper" if beat > 5 else "wash")
		if ending_time >= POST_TIME or (ending_time > 1.0 and edge & USE):
			state = WON
			sound("finish")
		last_keys = keys
		return
	if stick.length_squared() > 0.01 or keys != 0:
		awakened = true
	if awakened:
		tick_time += dt
		stage_intro = maxf(0, stage_intro - dt)
		radio_time = maxf(0, radio_time - dt)
	tug = maxf(0, tug - dt)
	spool = maxf(0, spool - dt)
	if travel_time > 0:
		fly(dt, camera_delta, keys)
		tag()
		return
	walk(dt, stick, camera_delta, keys, false, guard)
	if not awakened:
		return
	yard_time += dt
	var old := armour
	if edge & USE and (spool <= 0 or yard == OFFICE):
		var pick := trace(false, look())
		if pick:
			pull(pick)
			if state == ARRIVAL or travel_time > 0:
				marks.clear()
				return
		else:
			sound("empty")
			blocked = 0.47
			spool = 0.14
	take_stamp()
	prep_tool(dt, keys)
	fleet(dt)
	if yard >= TALONS:
		hoist(dt)
	if yard >= BOAT and side == BELL and not completed:
		bells = maxf(0, bells - dt)
		if bells == 0:
			ring_bell()
	resonance = maxf(0, resonance - dt)
	for i in range(bolts.size() - 1, -1, -1):
		var b := bolts[i]
		b.left -= dt
		if b.left > 0:
			flight(b, dt)
		if b.left <= 0:
			bolts.remove_at(i)
	for i in range(bots.size() - 1, -1, -1):
		if bots[i].health <= 0.0:
			bots.remove_at(i)
	if armour < old:
		pristine = false
	if defeated():
		marks.clear()
		return
	progress(dt)
	tag()
