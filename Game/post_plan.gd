extends "res://dock.gd"
## Launch, elevation and solid cover use the same local metres as the rendered
## boat lift. Positive X is the bell side. The upper pool lies to the north.
## A lift carries the rails and the person together, including during a jump.

const OPENING := Vector3(0, 1.64, 6.4)
const TROLLEY := 16.0
const STROKE := 20.8
const LOWER := 11.3
const UPPER := LOWER + STROKE
const SIDES := [-1, 1]
const STAMPS := [
	Vector3(4.25, 1.0, 10.1),
	Vector3(-13.2, 7.6, -6.79),
	Vector3(11.0, 17.9, -31.1),
]
const ORIGINS := [
	Vector3(0, 0, 13),
	Vector3(-9.8, 6.6, -2.5),
	Vector3(-6, 13.2, -17),
	Vector3(3.2, 16.9, -31),
	Vector3(0, LOWER, -47),
	Vector3(0, UPPER, -66),
	Vector3(0, 39.4, -74.8),
	Vector3(0, 44.5, -79.3),
]
const FOOTPRINTS := [
	Vector2(12, 12), Vector2(12.6, 12.6), Vector2(7.8, 7.8), Vector2(20, 8.6),
	Vector2(7.8, 19), Vector2(21, 14), Vector2(7.7, 7.7), Vector2(10.3, 7.6),
]
const START := [
	Vector3(0, 0, 3.2), Vector3(1.8, 0, 4.3), Vector3(0, 0, 2.45), Vector3(3.6, 0, 2.7),
	Vector3(0, 0, 7.2), Vector3(0, 0, 4.9), Vector3(0, 0, 2.35), Vector3(0, 0, 2.25),
]
const ANCHOR := [
	Vector3.ZERO, Vector3(1.8, 2.2, 5.94), Vector3(0, 2.3, 3.6), Vector3(3.6, 2.25, 3.98),
	Vector3(0, 2.25, 9.16), Vector3(0, 2.5, 6.71), Vector3(0, 2.37, 3.54), Vector3(0, 2.47, 3.59),
]
const MAIL := -1
const BELL := 1
const CAB := 2
const TANK := 4
const BALCONY := 6

var room := 0
var side := 0
var centre := Vector3.ZERO
var radius := Vector2.ZERO
var origin := Vector3.ZERO
var ascent := 0.0

func _init() -> void:
	super(0)
	solid.clear()
	stations = []
	beacons = []
	sector = 8

static func deck(place: int, bank := 0, fraction := 0.0) -> Vector3:
	var zero: Vector3 = ORIGINS[place]
	match place:
		CAB:
			zero.x += TROLLEY * fraction
		TANK:
			zero.x = bank * 8.0
			zero.y += STROKE * fraction
		BALCONY:
			zero.x = bank * 14.0
	return zero

static func arrival(place: int, bank := 0, hook := false) -> Vector3:
	var point := deck(place, bank)
	point += ANCHOR[place] if hook else START[place]
	if place == 5:
		point.x += bank * 4.25
	return point

static func socket(bank: int) -> Vector3:
	return Vector3(1.4 + bank * 5.3, 18.55, -34.42)

static func card(place: int) -> int:
	match place:
		0: return 0
		1: return 1
		3: return 2
	return -1

func cover(kind: String, x: float, z: float, w: float, d: float, h: float) -> void:
	add(kind, centre.x + x, centre.z + z, w, d, h, centre.y)

func berth(place: int, bank: int) -> void:
	room = place
	side = bank
	ascent = 0.0
	solid.clear()
	centre = deck(room, side)
	origin = centre
	radius = FOOTPRINTS[place] * 0.5
	match place:
		0:
			cover("letters", -3.2, 0, 2.6, 2.7, 1.09)
			cover("iron", 3.3, 1.6, 1.9, 2.2, 1.89)
		1:
			cover("letters", -1.32, 1.2, 2.6, 1.52, 1.96)
			cover("iron", 4.42, -1.91, 2.43, 2.14, 1.08)
		CAB:
			cover("iron", -2.33, -0.02, 1.71, 1.77, 1.46)
		3:
			cover("letters", -3.2, 1.8, 2.6, 1.4, 1.09)
			for lane: int in SIDES:
				var at := socket(lane)
				add("selector",at.x,at.z-0.372,2.952,0.43,3.841,centre.y)
		TANK:
			if side == MAIL:
				cover("letters", -1.42, 0, 3.15, 2.19, 2.26)
			else:
				cover("iron", 2.08, 0, 1.92, 1.37, 1.02)
		5:
			cover("iron", -7.33, -0.23, 2.23, 2.92, 1.72)
			cover("iron", 7.33, -0.23, 2.23, 2.92, 1.72)
			if side == MAIL:
				cover("letters", 0, -0.71, 3.6, 1.42, 2.23)
		BALCONY:
			cover("iron", side * 2.37, -0.52, 1.63, 1.57, 1.39)
		7:
			if side == MAIL:
				cover("letters", -2.65, -1.3, 2.26, 1.57, 2.03)

func travel(fraction: float) -> Vector3:
	var before := centre
	ascent = clampf(fraction, 0, 1)
	centre = deck(room, side, ascent)
	var delta := centre - before
	for part in solid:
		part.centre += delta
		part.bounds.position = part.centre - part.span * 0.5
		part.top = part.centre.y + part.span.y * 0.5
	return delta

func boundary(point: Vector3, _opened: bool) -> Vector3:
	point.x = clampf(point.x, centre.x - radius.x + RADIUS, centre.x + radius.x - RADIUS)
	point.z = clampf(point.z, centre.z - radius.y + RADIUS, centre.z + radius.y - RADIUS)
	return point

func floor_at(point: Vector3) -> float:
	var floor_y := centre.y
	for part in solid:
		if part.top > floor_y and footprint(point, part):
			floor_y = part.top
	return floor_y
