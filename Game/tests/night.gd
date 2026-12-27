extends SceneTree
## Complete the upstream route through normal 60 Hz input. Include both
## destinations and kits. Taking the short route leaves all buoys optional.

const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")
const Watch := Patrol.Watch
const Wire := preload("res://wire.gd")
var failed := 0

func voyage(difficulty: int, kit: int, choice: int, salvage: bool, precise: bool) -> void:
	var p := Patrol.new()
	var pilot := Pilot.new()
	p.voyage(difficulty, true, kit)
	p.assist = 0 if precise else 1
	pilot.collect = salvage
	pilot.route_choice = choice
	var previous := ""
	var sections := 0
	var resumed := 0
	var circuits := 0
	var convoys := 0
	var old := 0
	for tick in 36000:
		pilot.advance(p)
		var bit := 1 << (p.index() - 8)
		if not (sections & bit):
			var write := Wire.new()
			write.remember(p)
			var loaded := Wire.new()
			var copy := Patrol.new()
			if loaded.unpack(write.pack()) and loaded.resume(copy,true) and copy.index()==p.index() and copy.backup==p.backup and copy.watch.kit==kit and copy.watch.route==p.watch.route:
				resumed |= bit
		sections |= bit
		if p.state == Patrol.RELAY:
			circuits |= 1 << (p.index() - 8)
		if not p.watch.track.is_empty() and not p.watch.active():
			convoys |= 1 << (p.index() - 8)
		var stage := "%d.%d.%d" % [p.index(), p.state, p.wave]
		if stage != previous or tick % 600 == 0:
			print("SHIFT ", stage, " ", tick, " hp ", int(p.armour), " at ", p.boots.snapped(Vector3.ONE*0.1),
				" goal ", pilot.goal.snapped(Vector2.ONE*0.1), " left ", p.bots.size(), " salvaged ", p.hauled,
				" linked ", p.watch.ratio(), " relay ", p.watch.pointer)
			if stage != previous:
				old = tick
			previous = stage
		if p.state in [Patrol.WON, Patrol.DEAD] or tick - old > 4200:
			break
	var valid := p.state == Patrol.WON and sections == 255 and resumed == 255 and circuits == 171 and convoys == 84
	valid = valid and p.watch.route == choice and p.valves == 8 and p.fallen == 52 and p.hauled == (8 if salvage else 0)
	valid = valid and p.watch.ending(p.hauled) == ((choice - 1) * 2 + int(salvage))
	if not valid:
		failed += 1
	print("NIGHT WATCH ", valid, " d", difficulty, " k", kit, " r", choice, " ", p.hauled, "/8, ", p.fallen,
		" machines, ", p.returned, " returns, ", p.struck,"/", p.shots, " shots, ", int(p.tick_time),
		" s, lowest armour ", int(pilot.min_armour), " reloaded ",resumed," reached ", sections, "/", circuits, "/", convoys)

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		for level in 3:
			for kit in 2:
				for branch in [Watch.GATES, Watch.SIREN]:
					voyage(level, kit, branch, kit == 0, level == 2)
	else:
		voyage(int(args[0]), 1 if args.has("relief") else 0,
			Watch.SIREN if args.has("siren") else Watch.GATES, not args.has("direct"), args.has("precise"))
	print("NIGHT WATCH runs failed ",failed)
	quit(0 if failed == 0 else 1)
