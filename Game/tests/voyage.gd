extends SceneTree

const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var p := Patrol.new()
	var pilot := Pilot.new()
	p.voyage(int(args[0]) if not args.is_empty() else 1)
	pilot.collect = not args.has("direct")
	pilot.field = not args.has("gun")
	p.assist = 0 if args.has("precise") else 1
	var old := ""
	for tick in 21600:
		pilot.advance(p)
		var code := str(p.index()) + "." + str(p.state) + "." + str(p.wave)
		if code != old or tick % 360 == 0:
			print("PRIEHRADA ", code, " ", snappedf(p.tick_time, 0.01), " s ", p.boots.snapped(Vector3.ONE * 0.02), " hp ", p.armour, " target ", pilot.goal.snapped(Vector2.ONE * 0.1), " left ", p.bots.size(), " salvaged ", p.hauled, " T ", p.total)
			old = code
		if p.state == Patrol.DEAD or p.state == Patrol.WON:
			break
	var valid := p.state == Patrol.WON and p.valves == 8 and p.fallen > 30 and (p.hauled == 8 or not pilot.collect)
	print("PRIEHRADA patrol ", valid, "  score ", p.total, " time ", p.tick_time, " s ", p.fallen, " machines ", p.returned, " returns ", p.struck,"/", p.shots, " minimum health ", pilot.min_armour)
	quit(0 if valid else 1)
