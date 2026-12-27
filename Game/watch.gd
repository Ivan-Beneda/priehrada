extends RefCounted
## Rules for the upstream yards. Positions are shared by the action,
## sign painters, HUD and navigation tests, in metres in the current yard.

const ARC := 0
const RELIEF := 1
const GATES := 1
const SIREN := 2
const LINK := 4.65
const SOCKET := 2.5
const SWITCHES := [Vector3(-6, 0, -46.6), Vector3(6, 0, -46.6)]
const SEQUENCES := {
	8: [0, 1, 2],
	9: [2, 0, 1, 2],
	11: [1, 0, 2, 1],
	13: [2, 1, 0, 2, 0],
	15: [0, 2, 0, 1, 2, 1],
}
# The rescue lantern must keep a live short-range connection to the operator.
# Pausing out of range never erases a crossing already made.
const TRACKS := {
	10: [Vector3(-1.57, 1.31, 0.62), Vector3(2.4, 1, -3.4), Vector3(2.4, 1, -8.3),
		Vector3(-2.2, 1, -12.0), Vector3(-2.2, 1, -16.3)],
	12: [Vector3(-1.51, 1.34, 0.66), Vector3(-4.6, 1, -2.7), Vector3(-4.6, 1, -8.6),
		Vector3(3.5, 1, -11.2), Vector3(3.5, 1, -16.3)],
	14: [Vector3(-1.46, 1.26, 0.65), Vector3(4.4, 1, -2.9), Vector3(4.4, 1, -7.0),
		Vector3(-4.4, 1, -11.5), Vector3(-4.4, 1, -16.4)],
}

var kit := ARC
var route := 0
var pointer := 0
var sequence: Array = []
var mistake := 0.0
var confirmed := 0.0
var last_lamp := -1
var tuning := false
var spot := -1
var pad := 0.0
var track: Array = []
var lantern := Vector3.ZERO
var bearing := Vector3.FORWARD
var span := 0.0
var covered := 0.0
var nearby := false
var leg := 0

func enter(part: int) -> void:
	if part <= 11:
		route = 0
	pointer = 0
	sequence = SEQUENCES.get(part, [])
	tuning = false
	mistake = 0
	confirmed = 0
	last_lamp = -1
	spot = -1
	pad = 0
	track = TRACKS.get(part, [])
	leg = 0
	nearby = false
	span = 0
	covered = 0
	if not track.is_empty():
		lantern = track[0]
		bearing = lantern.direction_to(track[1])
		for i in range(1, track.size()):
			var vertex: Vector3 = track[i]
			span += vertex.distance_to(track[i-1])
		leg = 1

func active() -> bool:
	return leg > 0 and leg < track.size()

func ratio() -> float:
	return covered / span if active() else 1.0

func follow(dt: float, operator: Vector3, allowed: float) -> void:
	if not active():
		return
	nearby = operator.distance_to(lantern) <= LINK
	if not nearby or covered >= span * allowed:
		return
	var before := lantern
	var next: Vector3 = track[leg]
	lantern = lantern.move_toward(next, dt * 1.58)
	covered += before.distance_to(lantern)
	bearing = bearing.lerp(before.direction_to(next), 1.0 - exp(-dt * 5.0)).normalized()
	if lantern.is_equal_approx(next):
		leg += 1

func relay(i: int, yard: int) -> Vector3:
	return Vector3(7.5 * (i - 1), 4.68 if i == 1 else 3.91, -19.13 - 33.0 * yard)

func visible_lamp(start: Vector3, aim: Vector3, dock, yard: int, assistance: int) -> int:
	if not tuning:
		return -1
	var best := -1
	var length := 52.0
	for i in 3:
		var at := relay(i, yard)
		var heading := at - start
		var distance := heading.dot(aim)
		var radius := 0.77 + minf(distance, 18.0) * (0.023 * assistance)
		if distance <= 0 or distance >= length or (heading - aim * distance).length() > radius:
			continue
		if dock.sight(start, at):
			best = i
			length = distance
	return best

func tune(i: int) -> bool:
	if not tuning or pointer >= sequence.size():
		return false
	last_lamp = i
	if i != sequence[pointer]:
		mistake = 0.38
		confirmed = 0.0
		return false
	mistake = 0.0
	confirmed = 0.36
	pointer += 1
	if pointer == sequence.size():
		tuning = false
	return true

func switch_at(boots: Vector3) -> int:
	for i in SWITCHES.size():
		if boots.distance_to(SWITCHES[i]) <= SOCKET:
			return i
	return -1

func route_power(dt: float, boots: Vector3, using_pad: bool) -> int:
	var current := switch_at(boots)
	if current != spot:
		spot = current
		pad = 0.0
	if spot < 0:
		return 0
	if using_pad:
		pad = minf(1.0, pad + dt / 1.16)
	else:
		pad = maxf(0.0, pad - dt * 0.58)
	if pad >= 1.0:
		route = spot + 1
		return route
	return 0

func ending(hauled: int) -> int:
	# Two radio routes, each with a different recovery if all recordings survived.
	return (2 if route == SIREN else 0) + (1 if hauled == 8 else 0)
