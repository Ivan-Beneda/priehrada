extends RefCounted
## Reproducible, input-only pilot for the attract reel and package checks.
## A service path is planned in half-metre cells. All collisions and attacks
## still pass through the same patrol step as a player.

const Patrol := preload("res://patrol.gd")
const Tick := 1.0 / 60.0

var collect := true
var field := true
var route_choice := Patrol.Watch.GATES
var walk_combat := true
var last := -1
var next := Vector2.INF
var route := PackedVector2Array()
var stairs := 0
var pinned := 0
var pivot := -1
var actions := 0
var direction := Vector2.ZERO
var rotation := Vector2.ZERO
var age := 0
var min_armour := 100.0
var history := Vector2.ZERO
var stuck := 0
var goal := Vector2.ZERO

func plot(p: Patrol, target: Vector2) -> void:
	var nav := AStarGrid2D.new()
	nav.region = Rect2i(-27, -111, 55, 120)
	nav.cell_size = Vector2(0.5, 0.5)
	nav.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	nav.update()
	for x in range(-27, 28):
		for z in range(-111, 9):
			if p.sector == 3 and z >= -13 and absi(x) >= 9:
				nav.set_point_solid(Vector2i(x, z))
			if z > -62 and z < -42 and (p.bridge < 1 or absf(x * 0.5 - p.dock.gap_x) > 1.94):
				nav.set_point_solid(Vector2i(x, z))
	for part in p.dock.solid:
		var min_pt := Vector2(part.bounds.position.x, part.bounds.position.z) * 2.0
		var max_pt := Vector2(part.bounds.end.x, part.bounds.end.z) * 2.0
		for x in range(maxi(-27, ceili(min_pt.x - 1.4)), mini(28, floori(max_pt.x + 1.4) + 1)):
			for z in range(maxi(-111, ceili(min_pt.y - 1.4)), mini(9, floori(max_pt.y + 1.4) + 1)):
				nav.set_point_solid(Vector2i(x, z))
	var a := Vector2i((Vector2(p.boots.x, p.boots.z) * 2.0).round())
	var b := Vector2i((target * 2.0).round())
	nav.set_point_solid(a, false)
	nav.set_point_solid(b, false)
	route = nav.get_point_path(a, b)
	next = target

func path(p: Patrol, from: Vector2, to: Vector2) -> Vector2:
	if next != to or stuck > 34:
		plot(p, to)
		stuck = 0
	while route.size() > 0 and from.distance_to(route[0]) < 0.49:
		route.remove_at(0)
	if route.is_empty():
		return to
	return route[0]

func gallery(p: Patrol, at: Vector2) -> Vector2:
	# Return via the high bridge after recovering the buoy below.
	var dir := signf(p.dock.beacons[p.yard].x)
	var base := -33.0 * p.yard
	var lower := dir * Patrol.Dock.LOOP
	var upper := -lower
	var points := [
		Vector2(0, base + 0.41),
		Vector2(lower, base + 0.41),
		Vector2(lower, base - 10.63),
		Vector2(lower, base + 0.41),
		Vector2(upper, base + 0.41),
		Vector2(upper, base - 16.11)]
	if not collect and stairs == 1:
		stairs = 4
	var dest: Vector2 = points[stairs]
	if at.distance_to(dest) <= 0.48 and stairs < points.size() - 1:
		stairs += 1
	return dest

func destination(p: Patrol, at: Vector2) -> Vector2:
	if p.state == Patrol.REROUTE:
		var sw: Vector3 = Patrol.Watch.SWITCHES[route_choice - 1]
		return path(p, at, Vector2(sw.x, sw.z + 1.62))
	if p.sector == 2:
		if p.state == Patrol.REPAIR:
			return gallery(p, at)
		if p.boots.y > 0.01:
			var lever: Vector3 = p.dock.stations[p.yard]
			var flank := lever.x - signf(lever.x) * 1.77
			if absf(p.boots.x - flank) > 0.39 and p.boots.z > lever.z:
				return Vector2(flank, lever.z + 1.62)
			return Vector2(flank, -20.4 - 33.0 * p.yard)
	if p.state == Patrol.REPAIR:
		if collect:
			var spot: Vector3 = p.dock.beacons[p.yard]
			if spot.y < 2.0 and not p.rescued(p.yard):
				return path(p, at, Vector2(spot.x, spot.z))
			var stair := Vector2(spot.x, -2.52 - p.yard * 33.0)
			if not p.rescued(p.yard):
				if stairs == 0:
					if at.distance_to(stair) > 0.53:
						return path(p, at, stair)
					stairs = 1
				return Vector2(spot.x, spot.z)
			if stairs == 1:
				if at.distance_to(stair) > 0.51:
					return stair
				stairs = 2
		var valve: Vector3 = p.dock.stations[p.yard]
		return path(p, at, Vector2(valve.x, valve.z + 1.72))
	if p.state == Patrol.CROSS:
		return path(p, at, Vector2(p.dock.gap_x, -32.4 if p.bridge >= 1.0 else -20.6))
	if p.state == Patrol.EXIT:
		return path(p, at, Vector2(0, -55.01))
	return at

func orient(p: Patrol, point: Vector3, pace := 3.2) -> void:
	var ray := p.eye().direction_to(point)
	var heading := atan2(ray.x, -ray.z)
	var rise := asin(clampf(ray.y, -1.0, 1.0))
	rotation = Vector2(wrapf(heading - p.yaw, -PI, PI), p.pitch - rise).limit_length(pace * Tick)

func direct(p: Patrol, toward: Vector2, pace := 1.0) -> void:
	var heading := p.yaw + rotation.x
	var world := Vector2(p.boots.x, p.boots.z).direction_to(toward)
	direction = world.rotated(-heading) * pace

func target(p: Patrol) -> Patrol.Machine:
	var best: Patrol.Machine
	var least := 9999.0
	for part in p.bots:
		if not p.dock.sight(p.eye(), part.pos):
			continue
		if part == p.captain and p.linked():
			continue
		var cost := part.pos.distance_to(p.eye())
		cost -= 17.0 if part.id == pivot else 0.0
		cost += 5.2 if part.armoured() else 0.0
		cost -= 9.0 if part.role == Patrol.Machine.MENDER else 0.0
		cost -= 12.0 if part.role != Patrol.Machine.CROWN and p.captain else 0.0
		if cost < least:
			best = part
			least = cost
	return best

func fight(p: Patrol, at: Vector2) -> void:
	var part := target(p)
	var threat: Patrol.Bolt
	var shortest := 0.53
	var mortar := false
	for b in p.bolts:
		if b.returning:
			continue
		if b.fuse > 0:
			if b.pos.distance_to(p.boots) < b.radius + 0.43 and b.left < 0.32:
				mortar = true
			continue
		if b.ring:
			var range_m := Vector2(p.boots.x - b.pos.x, p.boots.z - b.pos.z).length() - b.range_m
			if range_m < 2.36 and range_m > 0.76 and p.on_ground:
				actions |= Patrol.JUMP
			continue
		var intercept := p.boots + Vector3.UP - b.pos
		var eta := intercept.dot(b.dir) / b.dir.length_squared()
		if eta > 0.0 and eta < shortest and (intercept - eta * b.dir).length() < 1.68:
			shortest = eta
			threat = b
	if mortar and p.on_ground:
		actions |= Patrol.JUMP
	if part:
		pivot = part.id
		orient(p, part.pos, 3.82)
	if field and threat and p.lock <= 0.0:
		orient(p, threat.pos - threat.dir * 0.36, 4.12)
		actions |= Patrol.RETURN
	elif p.dynamo > 0 and p.dock.sight(p.eye(), p.source()):
		orient(p, p.source())
		if rotation.length() < 0.032:
			actions |= Patrol.FIRE
	elif part and rotation.length() < 0.032 and not part.armoured():
		actions |= Patrol.FIRE
	if not part and not p.bots.is_empty():
		pinned += 1
		var b := p.bots[0]
		orient(p, b.pos)
		var search := Vector2(clampf(b.pos.x, -8.8, 8.8), at.y - 1.7)
		if p.index() == 6 and at.y > -6.0:
			search.x = clampf(search.x, -1.61, 1.61)
		direct(p, search)
		if pinned % 98 == 72:
			actions |= Patrol.JUMP
	elif p.watch.active():
		pinned = 0
		var point := Vector2(p.watch.lantern.x, p.watch.lantern.z)
		if not part:
			orient(p, p.watch.lantern)
		if point.distance_to(at) > 2.43:
			direct(p, point, 0.72)
		if p.watch.kit == Patrol.Watch.RELIEF and p.heat > 84.0 and p.rest <= 0.0:
			actions |= Patrol.DASH
			direct(p, point)
	elif walk_combat:
		pinned = 0
		var limit := -2.1 if p.yard == 0 else -34.54
		if p.sector == 2:
			limit = -0.07 - p.yard * 33.0
		if p.index() == 0 and p.wave == 0:
			limit = 2.73
		var x := 0.0 if p.yard == 0 else p.dock.gap_x
		if at.y > limit + 0.26:
			direct(p, Vector2(x, limit), 0.64)
		elif p.captain:
			direct(p, Vector2(3.2 * sin(p.yard_time * 1.38), -35.1), 0.69)

func poll(p: Patrol) -> void:
	age += 1
	actions = 0
	rotation = Vector2.ZERO
	direction = Vector2.ZERO
	min_armour = minf(min_armour, p.armour)
	var at := Vector2(p.boots.x, p.boots.z)
	if last != p.index():
		last = p.index()
		next = Vector2.INF
		stairs = 0
		route.clear()
		stuck = 0
	if history.distance_to(at) < 0.008:
		stuck += 1
	else:
		stuck = 0
	history = at
	if p.state == Patrol.DEFEND:
		fight(p, at)
	elif p.state == Patrol.RELAY:
		var lamp := p.watch.relay(p.watch.sequence[p.watch.pointer], p.yard)
		orient(p, lamp)
		if not p.dock.sight(p.eye(), lamp):
			var stand := Vector2(0.0, lamp.z + 2.85)
			goal = path(p, at, stand)
			direct(p, goal, 0.79)
		elif rotation.length() < 0.021:
			actions |= Patrol.FIRE
	elif p.state in [Patrol.REPAIR, Patrol.EXIT, Patrol.CROSS, Patrol.REROUTE]:
		goal = destination(p, at)
		if at.distance_to(goal) > 0.28:
			var ahead := route[mini(4, route.size() - 1)] if route.size() > 1 else goal
			orient(p, Vector3(ahead.x, p.eye().y - 0.18, ahead.y), 3.1)
			direct(p, goal, 0.86 if route.size() > 2 or at.distance_to(goal) >= 1.2 else 0.48)
		elif p.state == Patrol.REROUTE:
			orient(p, Patrol.Watch.SWITCHES[route_choice-1] + Vector3.UP * 1.62)
			actions |= Patrol.USE
		elif p.state == Patrol.REPAIR and p.nearby:
			orient(p, p.dock.stations[p.yard] + Vector3.UP * 1.24, 2.45)
			actions |= Patrol.USE
		else:
			orient(p, p.objective())

func advance(p: Patrol) -> void:
	poll(p)
	p.step(Tick, direction, rotation, actions)
