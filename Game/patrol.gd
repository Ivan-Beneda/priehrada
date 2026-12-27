extends "res://pulse.gd"
## Two campaigns with four pairs of yards each. Save only completed work.
## Restarting a defence restores its previous score, buoys and precision.

enum { DEFEND, REPAIR, CROSS, EXIT, ARRIVAL, WON, DEAD, RELAY, REROUTE }

const TARGET := 2.67
const TASK_TIME := 1.28
const BRIDGE_TIME := 2.32
const EXIT_POINT := Vector3(0, 0, -55.01)
const FORMATIONS := [
	[[0], [0, 0]],
	[[0, 1], [1, 0, 0]],
	[[2], [0, 2, 0]],
	[[1, 0, 1], [2, 1, 0]],
	[[1, 1, 0], [2, 0, 2]],
	[[2, 1, 1], [1, 2, 0, 1]],
	[[0, 2, 1], [2, 1, 2, 0]],
	[[3]],
	[[0, 4], [4, 1, 0]],
	[[5, 0], [1, 0, 5]],
	[[0, 1], [1, 4, 0], [5, 1]],
	[[2, 4, 0], [5, 1, 4]],
	[[1, 0], [5, 4, 0], [1, 2, 5]],
	[[4, 1, 2], [1, 5, 0, 4]],
	[[5, 0], [1, 4, 1], [2, 5, 4, 0]],
	[[6]],
]
const POSTS := [
	Vector3(-5.4, 2.51, -11.2),
	Vector3(6.7, 3.17, -14.6),
	Vector3(1.6, 2.79, -16.9),
	Vector3(-8.8, 3.73, -7.3),
]

var state := DEFEND
var awakened := false
var nearby := false
var servicing := false
var automatic := false
var dial := 0.0
var bridge := 0.0
var door := 0.0
var wave := 0
var pause_wave := 0.0
var tick_time := 0.0
var ending_time := 0.0
var yard_time := 0.0
var attempts := 0
var mask := 0
var hauled := 0
var valves := 0
var perfect := 0
var pristine := true
var pressure := 0.0
var primed := false
var stage_intro := 0.0
var radio := ""
var radio_time := 0.0
var backup := []

func voyage(difficulty: int = 1, night := false, kit := Watch.ARC) -> void:
	watch = Watch.new()
	watch.kit = clampi(kit, Watch.ARC, Watch.RELIEF)
	level = clampi(difficulty, 0, 2)
	sequence = 0
	launched = 0
	shots = 0
	returned = 0
	fallen = 0
	total = 0
	struck = 0
	tick_time = 0.0
	ending_time = 0
	attempts = 0
	mask = 0
	hauled = 0
	valves = 0
	perfect = 0
	distance = 0.0
	events.clear()
	enter(4 if night else 0, 0)

func checkpoint() -> void:
	backup = [sequence, launched, shots, returned, fallen, total, struck, mask, hauled, valves, perfect]

func enter(area: int, station: int, retry := false) -> void:
	sector = area
	yard = station
	watch.enter(index())
	if not dock or dock.sector != area:
		dock = Dock.new(area)
	if retry:
		attempts += 1
		sequence = backup[0]
		launched = backup[1]
		shots = backup[2]
		returned = backup[3]
		fallen = backup[4]
		total = backup[5]
		struck = backup[6]
		mask = backup[7]
		hauled = backup[8]
		valves = backup[9]
		perfect = backup[10]
	else:
		checkpoint()
	reload_tool()
	if retry or yard == 0:
		foot(Vector3(0, 0, 3.91) if yard == 0 else dock.gate(-31.45))
	# Keep velocity, heading and camera through the middle checkpoint.
	state = DEFEND
	awakened = yard != 0 and not retry
	nearby = false
	servicing = false
	pristine = true
	pressure = 3.72
	primed = false
	wave = 0
	pause_wave = 0.0
	yard_time = 0
	dial = 0
	bridge = float(yard)
	door = 0
	stage_intro = 4.25 if yard == 0 else 0.0
	say("begin" + str(index()), 5.2)
	events.append(["enter", area, station, retry])
	reinforce()

func index() -> int:
	return sector * 2 + yard

func restart() -> void:
	events.clear()
	enter(sector, yard, true)

func say(key: String, seconds := 3.76) -> void:
	radio = key
	radio_time = seconds

func reinforce() -> void:
	pause_wave = 0.0
	var roles: Array = FORMATIONS[index()][wave]
	for i in roles.size():
		var marker: Vector3 = POSTS[i]
		var training := index() == 0 and wave == 0
		if training:
			marker = Vector3(0, 1.89, -8.97)
		elif roles.size() == 1:
			marker = Vector3(0, 2.73, -13.1)
		if roles[i] in [Machine.CROWN, Machine.LOCK]:
			marker = Vector3(0, 4.36, -14.8)
		if (index() + wave) % 2:
			marker.x = -marker.x
		marker.z -= yard * 33.0
		spawn(roles[i], marker, training)
	if wave > 0:
		sound("join")
		say("second" if index() == 0 else "help", 2.7)

func pressing() -> bool:
	return index() == 6 or (index() in [12, 13, 14] and watch.route == Watch.SIREN)

func rescued(i: int) -> bool:
	return (mask & (1 << (sector * 2 + i))) != 0

func buoy() -> void:
	for i in 2:
		if i > yard or rescued(i):
			continue
		var point: Vector3 = dock.beacons[i]
		if (boots + Vector3.UP).distance_to(point) > 1.65 or boots.y < point.y - 1.69:
			continue
		mask |= 1 << (sector * 2 + i)
		hauled += 1
		total += 320
		armour = minf(100, armour + 36)
		strength = 100
		lock = 0
		sound("buoy")
		impact(point, "field", 1.13)
		say("buoy" + str(sector * 2 + i))

func defeated() -> bool:
	if armour > 0.0:
		return false
	state = DEAD
	guard = false
	sound("fail")
	return true

func defence(dt: float, keys: int) -> void:
	var waves: int = FORMATIONS[index()].size()
	if watch.active():
		var limit := float(wave + 1) / waves
		watch.follow(dt, boots + Vector3.UP, limit)
	if pressing():
		pressure -= dt
		if pressure <= 1.4 and not primed:
			primed = true
			sound("crest")
		elif pressure <= 0:
			surge(Vector3(0, 0, -20.9 - 33.0 * yard), -1)
			pressure = 4.93
			primed = false
	var before := armour
	combat(dt, keys)
	for effect in events:
		if effect[0] == "offline":
			say("offline", 2.43)
		if effect[0] == "phase":
			say("escort" if upstream() else "phase", 3.29)
	if armour < before:
		pristine = false
	if defeated() or not bots.is_empty():
		return
	if watch.active() and watch.ratio() < float(wave + 1) / waves:
		return
	if wave + 1 < waves:
		if pause_wave == 0:
			pause_wave = 1.92
			say("incoming" if wave == 0 else "last_wave", 1.92)
		pause_wave = maxf(0, pause_wave - dt)
		if pause_wave == 0:
			wave += 1
			reinforce()
		return
	primed = false
	bolts.clear()
	guard = false
	sound("clear")
	if watch.sequence.is_empty():
		clearance()
	else:
		state = RELAY
		watch.tuning = true
		hot = 0.0
		heat = 0.0
		trigger = 0.23
		say("retune", 6.03)

func clearance() -> void:
	if index() == 11 and watch.route == 0:
		state = REROUTE
		say("reroute", 8.86)
		return
	state = REPAIR
	say("dock" if index() in [7,15] else "ready", 4.2)

func transfer_power(dt: float, keys: int) -> void:
	var chosen := watch.route_power(dt, boots, automatic or bool(keys & USE))
	if chosen == 0:
		return
	sound("pump")
	impact(Watch.SWITCHES[watch.spot] + Vector3.UP * 1.48, "field", 1.29)
	state = REPAIR
	say("siren" if chosen == Watch.SIREN else "gates", 5.34)

func service(dt: float, keys: int) -> void:
	nearby = boots.distance_to(dock.stations[yard]) <= TARGET
	if not nearby:
		servicing = false
		dial = maxf(0.0, dial - dt * 0.72)
		return
	if not servicing and (automatic or keys & USE):
		servicing = true
		sound("wheel")
	if not servicing:
		return
	dial = minf(1, dial + dt / TASK_TIME)
	if dial < 1:
		return
	nearby = false
	servicing = false
	valves += 1
	if pristine:
		perfect += 1
		total += 210
	total += 420
	sound("pump")
	impact(dock.stations[yard] + Vector3.UP * 1.87, "field", 1.16)
	if yard == 0:
		state = CROSS
		say("bridge", 4.57)
	elif sector == 3 or sector == 7:
		state = ARRIVAL
		ending_time = 0.0
		sound("horn")
	else:
		state = EXIT
		say("exit" + str(sector))

func objective() -> Vector3:
	if state == DEFEND and watch.active():
		return watch.lantern + Vector3.UP * 0.78
	if state == RELAY and watch.tuning:
		return watch.relay(watch.sequence[watch.pointer], yard) + Vector3.UP * 1.36
	if state == DEFEND and dynamo > 0:
		return source() + Vector3.UP * 1.0
	match state:
		REPAIR:
			return dock.stations[yard] + Vector3.UP * 2.53
		CROSS:
			return dock.gate(-22.0 if boots.z > -19.0 else -32.1) + Vector3.UP * 1.26
		EXIT:
			return EXIT_POINT + Vector3.UP * 1.63
	return Vector3.INF

func step(dt: float, stick: Vector2, camera_delta: Vector2, keys: int) -> void:
	events.clear()
	if state == DEAD or state == WON:
		return
	if state == ARRIVAL:
		ending_time = minf(5.5, ending_time + dt)
		if ending_time >= 5.5 or (ending_time > 0.6 and keys & USE and not last_keys & USE):
			state = WON
			sound("finish")
		last_keys = keys
		return
	if stick.length_squared() > 0.01 or keys != 0:
		awakened = true
	if awakened:
		tick_time += dt
		yard_time += dt
		stage_intro = maxf(0, stage_intro - dt)
		radio_time = maxf(0.0, radio_time - dt)
	var boosting := boost > 0.0
	walk(dt, stick, camera_delta, keys, bridge >= 1, guard)
	if not boosting and boost > 0.0 and upstream() and watch.kit == Watch.RELIEF and state == DEFEND:
		relief()
	if not awakened:
		return
	buoy()
	if state == DEFEND:
		defence(dt, keys)
		return
	prep_tool(dt, keys & FIRE)
	match state:
		RELAY:
			if not watch.tuning:
				clearance()
		REROUTE:
			transfer_power(dt, keys)
		REPAIR:
			service(dt, keys)
		CROSS:
			bridge = minf(1, bridge + dt / BRIDGE_TIME)
			if boots.z <= -31.45:
				enter(sector, 1)
		EXIT:
			door = minf(1, door + dt / 1.7)
			if door >= 1 and boots.distance_to(EXIT_POINT) < 2.1:
				enter(sector + 1, 0)
