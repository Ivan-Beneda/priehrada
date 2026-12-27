extends "res://tests/contract.gd"
## Deterministic special cases not covered by the complete input-only runs.

const Machine := Patrol.Machine
const Watch := Patrol.Watch

func route_rules() -> void:
	var w := Watch.new()
	w.enter(8)
	w.tuning = true
	expect(not w.tune(2) and w.pointer == 0 and w.mistake > 0.0, "wrong relay retains progress")
	expect(w.tune(0) and not w.tune(0) and w.pointer == 1, "holding one contact cannot complete the sequence")
	expect(w.tune(1) and w.tune(2) and not w.tuning,"relay completes in order")
	expect(not w.tune(2) and w.pointer == 3, "solved relays stay off")
	w.enter(10)
	var start := w.lantern
	w.follow(1.0,Vector3(10,1,1),1.0)
	expect(w.active() and not w.nearby and w.lantern == start,"abandoned escort waits")
	w.follow(1.0,start,1.0)
	expect(w.active() and w.nearby and w.covered > 0,"escort follows local signal")
	var saved := w.lantern
	w.follow(2.0,Vector3(11,1,2),1.0)
	expect(w.lantern == saved,"rejoining does not erase progress")
	for id in Watch.TRACKS:
		var dock := Patrol.Dock.new(id>>1)
		var track: Array = Watch.TRACKS[id]
		var clear := true
		for i in range(1,track.size()):
			var from: Vector3 = track[i-1]
			var to: Vector3 = track[i]
			for sample in 61:
				var pos := from.lerp(to,sample/60.0)
				if dock.floor_at(pos) > 0:
					clear = false
		expect(clear, "unobstructed escort track "+str(id))
	w.enter(11)
	var left := Vector3(-6,0,-45.1)
	var right := Vector3(6,0,-45.1)
	expect(w.route_power(1.0,left,true)==0 and w.pad > 0,"a quick press cannot lock the diversion")
	expect(w.route_power(0.1,right,true)==0 and w.pad < 0.2,"panels do not share charge")
	expect(w.route_power(0.1,Vector3.ZERO,true)==0 and w.pad==0,"leaving cancels the choice")
	var outcomes := {}
	for hint in [Watch.GATES,Watch.SIREN]:
		w.enter(11)
		var post := left if hint == Watch.GATES else right
		expect(w.route_power(1.18,post,true)==hint, "power reaches selected panel")
		w.enter(12)
		expect(w.route == hint,"next yard remembers diversion")
		for tapes in [0,8]:
			outcomes[w.ending(tapes)] = true
	expect(outcomes.size()==4, "four epilogues")
	var p := Patrol.new()
	p.voyage(1,true)
	p.enter(5,1)
	p.watch.route = Watch.SIREN
	p.restart()
	expect(p.watch.route == 0, "retry before lift restores unspent power")
	p.watch.route = Watch.GATES
	p.enter(6,0)
	expect(not p.pressing(), "pump route suppresses viaduct waves")
	p.watch.route = Watch.SIREN
	expect(p.pressing(), "siren route keeps viaduct live")
	p.restart()
	expect(p.pressing() and p.watch.route == Watch.SIREN,"restart after lift retains choice")

func equipment() -> void:
	var p := Patrol.new()
	p.voyage(1,true)
	p.bots.clear()
	var guide := p.spawn(Machine.SCOUT, Vector3(0,2,-1))
	var peer := p.spawn(Machine.DIVER, Vector3(3,2,-1))
	for i in 3:
		p.arc_hit(guide)
	expect(peer.health==peer.maximum and p.circuit==3,"first three hits charge")
	p.arc_hit(guide)
	expect(peer.health<peer.maximum and p.arc_time>0 and p.circuit==0,"fourth arcs")
	var aid := p.spawn(Machine.MENDER, Vector3(1,2,-1))
	var hurt := peer.health
	aid.weld(p,0.2)
	expect(peer.health>hurt and aid.tether==peer.id,"Needle springs a repair link")
	hurt = peer.health
	aid.interrupt(1)
	aid.weld(p,0.2)
	expect(peer.health==hurt and aid.tether<0,"stun interrupts repair")
	p.voyage(1,true,Watch.RELIEF)
	p.bots.clear()
	var heron := p.spawn(Machine.HERON,Vector3(0,2,-0.41))
	heron.aim = p.eye()
	p.barrage(heron)
	expect(p.bolts.size()==1 and p.bolts[0].fuse > 1 and p.bolts[0].radius > 2, "fused danger zone")
	var charge := p.bolts[0]
	p.detonate(charge)
	expect(p.armour==100,"early warning is harmless")
	charge.left = 0.0
	p.boots.y = 1.0
	p.detonate(charge)
	expect(p.armour==100,"a well-timed jump clears the charge")
	p.boots.y = 0.0
	p.detonate(charge)
	expect(p.armour<100,"a direct blast hurts")
	p.bolts.clear()
	p.barrage(heron)
	p.heat = 79
	p.step(STEP,Vector2.ZERO,Vector2.ZERO,Patrol.DASH)
	expect(p.heat<=36 and p.bolts.is_empty() and p.wave_time>0.0,"dash purges a marked charge and cools")
	expect(heron.stagger>0,"relief stuns nearby machines")
	p.heat = 64
	p.step(STEP,Vector2.ZERO,Vector2.ZERO,0)
	p.step(STEP,Vector2.ZERO,Vector2.ZERO,Patrol.DASH)
	expect(p.heat>60,"dash cooldown protects the second charge")
	p.voyage(1, true)
	p.enter(7,1)
	var keeper := p.captain
	p.damage(keeper,20000,false)
	var risk := keeper.health
	expect(keeper.phase==1 and p.linked() and p.bots.size()==3,"first boss gate summons two escorts")
	p.damage(keeper,20000,false)
	expect(keeper.health==risk, "direct fire cannot skip escorts")
	keeper.aim = p.eye()
	p.barrage(keeper)
	expect(p.bolts.size()==2,"phase two paints two impact circles")

func session() -> void:
	var cfg := Wire.new()
	var day := Patrol.new()
	day.voyage()
	cfg.remember(day)
	var previous := cfg.slot.duplicate(true)
	var legacy: Dictionary = JSON.parse_string(cfg.pack())
	legacy.erase("night")
	legacy.erase("night_best")
	var p := Patrol.new()
	p.voyage(1,true,Watch.RELIEF)
	var pilot := Pilot.new()
	pilot.route_choice = Watch.SIREN
	while p.index()<12 and pilot.age<16000 and p.state!=Patrol.DEAD:
		pilot.advance(p)
	var prize := p.total
	expect(p.index()==12 and p.watch.route==Watch.SIREN and p.hauled==4,"reach the chosen route")
	for i in 49:
		pilot.advance(p)
	cfg.remember(p)
	expect(cfg.usable(cfg.night_slot,true) and cfg.night_slot.stats[5]==prize, "night pre-combat snapshot")
	expect(cfg.slot==previous and cfg.usable(cfg.slot),"night never replaces the day checkpoint")
	var copy := Patrol.new()
	expect(cfg.resume(copy,true) and copy.index()==12 and copy.pressing(),"resume at viaduct")
	expect(copy.watch.kit==Watch.RELIEF and copy.hauled==4 and copy.total==prize,"resume preserves kit and tapes")
	copy.total+=1234
	copy.armour = 0
	copy.defeated()
	copy.restart()
	expect(copy.total==prize and copy.hauled==4 and copy.attempts==1,"death rolls back to handover")
	var clean := Wire.new()
	expect(clean.unpack(JSON.stringify(legacy)) and not clean.resume(day,true),"original 1.0 file lacks night data")
	expect(clean.resume(day) and not day.upstream(),"original day checkpoint remains available")
	var raw := cfg.pack()
	expect(clean.unpack(raw) and clean.resume(day) and clean.resume(copy,true),"reload both checkpoint slots")
	expect(copy.watch.kit==Watch.RELIEF and copy.watch.route==Watch.SIREN and copy.index()==12 and copy.pressing(),"reload equipment and route")
	expect(copy.hauled==4 and copy.total==prize and copy.valves==4 and is_equal_approx(copy.tick_time,p.tick_time),"reload counters and time")
	clean.record(copy)
	expect(clean.night_slot.is_empty() and clean.night_best[1]==copy.total and clean.slot==previous,"night completion only closes its own slot")
	copy.total-=50
	clean.record(copy)
	var next := Wire.new()
	expect(next.unpack(clean.pack()) and next.night_best==[0,prize,0] and next.best==[0,0,0],"best retained per mode and level")
	expect(next.resume(day) and not next.resume(copy,true),"finished slot stays closed")
	cfg.record(day)
	expect(next.unpack(cfg.pack()) and next.resume(copy,true) and not next.resume(day),"day completion leaves night open")
	for fixture in [["part",7],["part",12.5],["v",2],["elapsed",-1],["level",3],["kit",{}],["route",0],["route",3],["retries",0.5],["stats",[]],
			[0,-1],[7,1],[7,8192],[8,6],[9,9],[10,5]]:
		var bad_data: Dictionary = JSON.parse_string(raw)
		if fixture[0] is int:
			bad_data.night.stats[fixture[0]] = fixture[1]
		else:
			bad_data.night[fixture[0]] = fixture[1]
		var attempt := Wire.new()
		expect(attempt.unpack(JSON.stringify(bad_data)) and attempt.resume(day) and not attempt.resume(copy,true),
			"bad night field isolated "+str(fixture))
	var slipped: Dictionary = JSON.parse_string(raw)
	slipped.slot = {}
	slipped.night_best = [-1,16800,"?"]
	slipped.night.extra = "unknown"
	var limited := Wire.new()
	expect(limited.unpack(JSON.stringify(slipped)) and not limited.resume(day) and limited.resume(copy,true),"bad day slot leaves night open")
	expect(limited.night_best==[0,16800,0] and not limited.night_slot.has("extra"),"drop unknown fields and damaged scores")
	expect(not limited.usable({"part":INF},true) and not limited.whole(NAN) and not limited.number(-INF),"reject non-finite numbers")
	expect(not limited.unpack(raw.left(30)) and not limited.unpack(" ".repeat(8193)),"reject truncated and oversize files")

func _initialize() -> void:
	route_rules()
	equipment()
	session()
	print("PRIEHRADA watch rules ",bad==0," ",count," checks ",bad," failures")
	quit(0 if bad==0 else 1)
