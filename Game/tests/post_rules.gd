extends SceneTree
## Both loads, three difficulty levels and the alternate way to open the eye.
const P := preload("res://post_runner.gd")
const Pilot := preload("res://post_pilot.gd")
const Save := preload("res://post_save.gd")
var failed := 0

func route(level: int, side: int, collect: bool, reflect: bool, debug: bool) -> void:
	var p := P.new()
	var pilot := Pilot.new()
	p.begin(level)
	p.assist = 0 if level == 2 else level
	p.reduced = side == P.BELL and reflect
	pilot.branch = side
	pilot.collect = collect
	pilot.reflect = reflect
	var rooms := 0
	var resumed := 0
	var last := ""
	var end := false
	var crossed := false
	for tick in 24000:
		pilot.advance(p)
		var bit := 1 << p.yard
		if not rooms & bit:
			var save := Save.new()
			save.remember(p)
			var loaded := Save.new()
			var copy := P.new()
			if loaded.unpack(save.pack()) and loaded.resume(copy) and copy.index()==p.index() and copy.backup==p.backup and copy.side==p.side and is_equal_approx(copy.tick_time,p.tick_time):
				resumed |= bit
			rooms |= bit
		if p.yard == P.TOWERS and p.balcony == -side:
			crossed = true
		if p.state == P.ARRIVAL:
			end = true
		var current := str(p.yard, ".", pilot.what, ".", int(p.travel_time > 0), ".", p.bots.size(), ".", p.seals)
		if debug and (current != last or tick % 300 == 0):
			print(tick, " ", current, " hp",roundi(p.armour)," boots", p.boots.snapped(Vector3.ONE*0.1)," aim",pilot.aim.snapped(Vector3.ONE*0.1),
				" yaw ", snappedf(p.yaw,0.01)," marks",p.marks.size()," side",p.selected," lifts",p.rotor)
			last = current
		if p.state in [P.WON, P.DEAD] or pilot.timer > 2800:
			break
	var valid := p.state == P.WON and rooms == 255 and resumed == 255 and crossed and end
	valid = valid and p.side == side and p.fallen == 8 and p.hauled == (3 if collect else 0)
	valid = valid and (p.returned > 0 if reflect else p.returned == 0)
	if not valid:
		failed += 1
	print("POST ", valid, " d", level, " side ", side, " ", p.hauled, "/3, ", p.fallen, " guards, ",
		p.returned, " returns, ", p.struck,"/", p.shots, " shots, ", int(p.tick_time),
		" s, lowest armour ", int(pilot.min_armour), " reloaded ",resumed," reached ", rooms," action ",
		pilot.what," ",p.boots.snapped(Vector3.ONE*0.1)," ",p.yard)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		for level in 3:
			for side in P.SIDES:
				for choice in [true, false]:
					route(level, side, choice, not choice, false)
	else:
		route(int(args[0]), int(args[1]), int(args[2]) != 0, int(args[3]) != 0, true)
	quit(failed)
