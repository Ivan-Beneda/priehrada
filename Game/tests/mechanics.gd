extends SceneTree

const Patrol := preload("res://patrol.gd")
const Tick := 1.0 / 60.0

var checks := 0
var failed := 0

func expect(result: bool, label: String) -> void:
	checks += 1
	if not result:
		print("PRIEHRADA FAIL ", label)
		failed += 1

func _initialize() -> void:
	var p := Patrol.new()
	p.voyage()
	for i in 480:
		p.step(Tick, Vector2.ZERO, Vector2.ZERO, 0)
	expect(p.armour == 100, "still at the briefing")
	expect(p.tick_time == 0 and not p.awakened, "shelter time")
	for i in 26:
		p.step(Tick, Vector2.ZERO, Vector2.ZERO, Patrol.FIRE)
	expect(p.shots == 3 and p.fallen == 1, "first three aimed pulses")
	for i in 18:
		p.step(Tick, Vector2.ZERO, Vector2.ZERO, Patrol.JUMP)
	expect(p.boots.y > 1 and not p.on_ground, "first hop")
	for i in 100:
		p.step(Tick, Vector2.ZERO, Vector2.ZERO, Patrol.JUMP)
	expect(p.boots.y == 0 and p.on_ground, "held jump is a single jump")
	print("PRIEHRADA mechanics ", failed == 0, " ", checks, " checks")
	quit(0 if failed == 0 else 1)
