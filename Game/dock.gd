extends RefCounted
## Survey and collision data, shared by the renderer and fixed-step patrol.
## In metres. The ramp to the north leads towards negative Z.

const EDGE := 13.9
const FOYER := 4.8
const SOUTH := -22.0
const NORTH := -30.0
const END := -56.0
const WIDTH := 2.6
const RADIUS := 0.39
const STEP := 0.29
const GATES := [4.1, -6.0, 1.41, 0.0]
const LOOP := 8.44
const SPAN := 2.37
const HEIGHT := 3.15
const JETTY := 5.18
const TURBINES := [Vector3(-3.84, 3.65, -5.8), Vector3(3.45, 3.89, -43.2)]
const LEVERS := [
	[Vector3(-6, 0, -18.0), Vector3(7, 0, -52.0)],
	[Vector3(8, 0, -18.7), Vector3(-7, 0, -51.6)],
	[Vector3(-LOOP, HEIGHT, -17.9), Vector3(LOOP, HEIGHT, -50.9)],
	[Vector3(6, 0, -18.5), Vector3(-8.1, 0, -51.5)],
]
const BUOYS := [
	[Vector3(11.6, 2.67, -12.6), Vector3(-11.6, 2.67, -45.6)],
	[Vector3(-11.6, 2.67, -12.6), Vector3(11.6, 2.67, -45.6)],
	[Vector3(LOOP, 1.01, -10.73), Vector3(-LOOP, 1.01, -43.73)],
	[Vector3(-11.6, 1.01, -11.2), Vector3(11.6, 1.01, -39.4)],
]

class Plinth:
	var style: String
	var bounds: AABB
	var top: float
	var centre: Vector3
	var span: Vector3
	func _init(kind: String, mid: Vector3, size: Vector3) -> void:
		style = kind
		centre = mid
		span = size
		top = mid.y + size.y * 0.5
		bounds = AABB(mid - size * 0.5, size)

var sector: int
var gap_x: float
var stations: Array
var beacons: Array
var solid: Array[Plinth] = []

func _init(number: int = 0) -> void:
	sector = number
	gap_x = GATES[number]
	stations = LEVERS[number]
	beacons = BUOYS[number]
	for i in 2:
		var z := -33.0 * i
		var side := signf(beacons[i].x)
		if sector < 2:
			# Reach these galleries from either the stairs or the crate.
			add("deck", 11.6 * side, z - 11.7, 4.1, 8.0, 1.8)
			for j in 8:
				add("step", 11.6 * side, z - 4.1 - j * 0.48, 3.2, 0.48, 0.225 * (j + 1))
			add("crate", 11.6 * side, z - 16.4, 1.65, 1.4, 0.9)
		add("station", stations[i].x, stations[i].z, 1.79, 1.14, 2.10, stations[i].y)
		# Each yard keeps a clear northern lane between the lever and crossing.
		match i + 2 * sector:
			0:
				add("drum", -6.7, z - 5.2, 3.3, 3.3, 2.6)
				add("block", 3.7, z - 6, 4.4, 1.28, 1.1)
				add("crate", -3.2, z - 11.9, 1.62, 1.62, 1.4)
				add("pump", 5.7, z - 14.3, 3.1, 2.8, 2.15)
			1:
				add("block", -3.7, z - 3.5, 3.25, 1.12, 1.08)
				add("pump", 7.3, z - 4.8, 3.3, 3.3, 2.35)
				add("crate", 2.1, z - 8.6, 1.8, 1.8, 1.7)
				add("drum", -5.7, z - 12.1, 3.4, 3.4, 2.6)
				add("block", 4.1, z - 14.8, 4.9, 1.38, 1.1)
			2:
				add("dynamo", -3.84, z - 5.8, 4.17, 4.17, 2.77)
				add("drum", 3.84, z - 5.8, 4.17, 4.17, 2.77)
				add("drum", -3.84, z - 14.19, 4.17, 4.17, 2.77)
				add("drum", 3.84, z - 14.19, 4.17, 4.17, 2.77)
				add("block", 10.1, z - 8.7, 1.6, 4.82, 1.28)
			3:
				add("block", -5.43, z - 3.98, 3.91, 1.17, 1.01)
				add("dynamo", 3.45, z - 10.2, 5.43, 5.43, 3.01)
				add("drum", -5.09, z - 10.2, 5.43, 5.43, 3.01)
				add("crate", 6.4, z - 4.7, 2.05, 2.05, 1.4)
				add("block", 5.7, z - 15.8, 4.2, 1.07, 1.19)
			4, 5:
				# Twin suspended crossings. The signal cabin stands on the upper route.
				for j in 14:
					add("step", -side * LOOP, z - 1.25 - j * 0.5, 2 * SPAN, 0.5, 0.225 * (j + 1))
				add("loft", -side * LOOP, z - 13.42, 2 * SPAN, 10.84, 0.412, HEIGHT - 0.412)
				add("crate", -side * 3.47, z - 16.3, 1.8, 2.07, 1.05)
				add("crate", -side * 5.22, z - 16.3, 1.7, 2.07, 2.10)
				add("block", side * 4.31, z - 4.28, 2.66, 1.13, 1.14)
				add("pump", side * 7.84, z - 16.8, 3.79, 3.2, 2.08)
				add("crate", 0.28, z - 6.07, 2.1, 1.34, 1.23)
			6:
				add("crate", -3.54, z - 3.21, 1.84, 1.45, 1.05)
				add("block", 3.81, z - 4.91, 1.82, 1.61, 1.18)
				add("pump", 6.82, z - 9.16, 3.42, 3.42, 2.63)
				add("pump", -6.82, z - 9.16, 3.42, 3.42, 2.63)
				add("crate", -2.91, z - 14.4, 2.38, 2.21, 1.46)
				add("block", 2.1, z - 14.4, 2.84, 1.21, 1.06)
			7:
				add("drum", -6.6, z - 7.5, 2.98, 2.98, 2.78)
				add("drum", 6.6, z - 7.5, 2.98, 2.98, 2.78)
				add("block", -8.9, z - 14.7, 3.78, 1.18, 1.12)
				add("crate", 7.1, z - 16.7, 2.03, 1.94, 1.28)

func add(kind: String, x: float, z: float, width: float, length: float, height: float, base := 0.0) -> void:
	solid.append(Plinth.new(kind, Vector3(x, base + height * 0.5, z), Vector3(width, height, length)))

func gate(z: float) -> Vector3:
	return Vector3(gap_x, 0, z)

func boundary(at: Vector3, opened: bool) -> Vector3:
	at.x = clampf(at.x, -EDGE + RADIUS, EDGE - RADIUS)
	at.z = clampf(at.z, END + RADIUS, FOYER - RADIUS)
	# The top of the ferry bridge is flush with both yards once raised.
	if at.z < SOUTH + RADIUS and at.z > NORTH - RADIUS:
		if opened and absf(at.x - gap_x) <= WIDTH:
			at.x = clampf(at.x, gap_x - WIDTH + RADIUS, gap_x + WIDTH - RADIUS)
		else:
			at.z = SOUTH + RADIUS if at.z > (NORTH + SOUTH) * 0.5 else NORTH - RADIUS
	if sector == 2:
		var y := 0.0 if at.z > -26 else -33.0
		if at.z < y - 8.0 + RADIUS and at.z > y - 13.5 - RADIUS:
			var lane := signf(at.x) * LOOP
			if absf(absf(at.x) - LOOP) <= SPAN:
				at.x = clampf(at.x, lane - SPAN + RADIUS, lane + SPAN - RADIUS)
			else:
				at.z = y - 8.0 + RADIUS if at.z > y - 10.75 else y - 13.5 - RADIUS
	if sector == 3 and at.z > -5.98 - RADIUS:
		if absf(at.x) <= JETTY:
			at.x = clampf(at.x, -JETTY + RADIUS, JETTY - RADIUS)
		else:
			at.z = -5.98 - RADIUS
	return at

func footprint(at: Vector3, box: Plinth) -> bool:
	var a := box.bounds.position
	var b := box.bounds.end
	var dx := at.x - clampf(at.x, a.x, b.x)
	var dz := at.z - clampf(at.z, a.z, b.z)
	return dx * dx + dz * dz < RADIUS * RADIUS

func floor_at(at: Vector3) -> float:
	var result := 0.0
	for part in solid:
		if part.top > result and footprint(at, part):
			result = part.top
	return result

func sight(from: Vector3, to: Vector3) -> bool:
	for part in solid:
		if part.top >= minf(from.y, to.y) and part.bounds.intersects_segment(from, to) != null:
			return false
	return true

func strike(from: Vector3, to: Vector3) -> Vector3:
	var hit := to
	for part in solid:
		if part.top >= minf(from.y, hit.y):
			var point: Variant = part.bounds.intersects_segment(from, hit)
			if point != null:
				hit = point
	if hit.y < 0:
		hit = from.lerp(hit, from.y / (from.y - hit.y))
	return hit
