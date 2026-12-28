extends SceneTree
## Deterministic edge cases separate from the complete, input-only pilots.
## These tests seed encounters in memory. They never touch personal saves.

const P := preload("res://post_runner.gd")
const Helm := preload("res://helm.gd")
const Save := preload("res://post_save.gd")
const DT := 1.0/60.0
const STILL := Vector2.ZERO
var checks := 0
var errors := 0

func expect(value: bool, label: String) -> void:
	checks += 1
	if not value:
		printerr("POST case ",checks," failed · ",label)
		errors += 1

func encounter(place: int, bank := 0, entry := 0) -> P:
	var run := P.new()
	run.begin(1)
	run.side = bank
	run.balcony = entry
	run.enter(8,place)
	return run

func swivel(p: P, point: Vector3) -> Vector2:
	var d := p.eye().direction_to(point)
	return Vector2(wrapf(atan2(d.x,-d.z)-p.yaw,-PI,PI),p.pitch-asin(d.y))

func climb_and_aim() -> void:
	var p := encounter(P.GATE)
	for tick in 240:
		p.step(DT,STILL,STILL,0)
	expect(p.tick_time==0.0 and not p.awakened,"not timed while reading")
	p.step(DT,STILL,STILL,P.USE)
	expect(p.blocked>0 and p.travel_time==0,"cannot bypass gate")
	for i in 82:
		p.step(DT,STILL,STILL,P.FIRE)
	expect(p.seals==1 and p.shots==9 and p.hot>0,"finite lock and thermal interlock")
	for i in 98:
		p.step(DT,STILL,STILL,0)
	expect(p.hot==0 and p.heat<0.001 and p.completed,"vent and open")
	var point := P.Plan.arrival(P.SORT,0,true)
	p.step(DT,STILL,swivel(p,point),P.USE)
	expect(p.destination==P.SORT and p.travel_time>0,"first hook")
	var yaw := p.yaw
	for i in 154:
		p.step(DT,STILL,Vector2(0.7,0.0) if i==1 else STILL,0)
	expect(p.yard==P.SORT and is_equal_approx(p.yaw,yaw+0.7),"keep look control on cable")
	var box := p.plan.solid[0]
	var a := box.centre+Vector3.BACK*3.0
	var b := box.centre+Vector3.FORWARD*3.0
	expect(not p.plan.sight(a,b),"solid mail crates block shots")
	var high := Vector3.UP*3.0
	expect(p.plan.sight(a+high,b+high),"line of sight above crate")
	var m := p.bots[0]
	var before := m.health
	p.damage(m,36,false)
	expect(m.health==before and p.blocked>0,"closed plate")
	var mark := P.Mark.new(P.PLATE,m.pos,m.id,1)
	var score := p.total
	p.pull(mark)
	p.damage(m,36,false)
	expect(m.health<before and m.open>0,"reel unseals plate")
	var after := p.total
	m.open = 0
	p.pull(mark)
	expect(after>score and p.total==after,"reeling one clasp twice gives no extra score")
	p.restart()
	expect(p.yard==P.SORT and p.attempts==1 and p.total==score and p.stripped.is_empty(),"retry resets earned points")

func delivery() -> void:
	var p := encounter(P.OFFICE)
	for branch in P.SIDES:
		var point := P.Plan.socket(branch)
		p.step(DT,STILL,swivel(p,point),P.USE)
		for i in 59:
			p.step(DT,STILL,STILL,P.USE)
		expect(p.selected==branch and not p.confirmed and p.side==0,"held key never confirms")
		p.step(DT,STILL,STILL,0)
		p.step(DT,STILL,STILL,P.USE)
		expect(p.confirmed and p.completed and p.side==0,"confirmation stays reversible")
		p.step(DT,STILL,STILL,0)
	p.reduced=true
	var point := P.Plan.arrival(P.BOAT,P.BELL,true)
	p.step(DT,STILL,swivel(p,point),P.USE)
	var moved := p.travel_time>0 and p.travel_total<0.3
	for i in 18:
		p.step(DT,STILL,STILL,0)
		moved = moved and (p.boots.is_equal_approx(p.origin) or p.boots.is_equal_approx(point-P.Plan.ANCHOR[4]+P.Plan.START[4]))
	expect(moved and p.side==P.BELL and p.yard==P.BOAT,"reduced motion steps between endpoints")
	for side: int in P.SIDES:
		var r := encounter(P.BOAT,side)
		var outbound := P.Bolt.new()
		var returned := P.Bolt.new()
		returned.returning = true
		r.bolts.append(outbound)
		r.bolts.append(returned)
		r.ring_bell()
		expect((outbound.left==0)==(side==P.BELL) and returned.left>0,"only the bell clears incoming fire")
		expect((r.plan.solid[0].span.y>2.0)==(side==P.MAIL),"only mail provides tall cover")
		r.bolts.clear()
		r.seals = 1
		var local := r.boots-r.plan.centre
		var crate := r.plan.solid[0].centre-r.plan.centre
		for i in 90:
			r.step(DT,STILL,STILL,P.JUMP if i==14 else 0)
			if i==30:
				expect(not r.on_ground and r.boots.y>r.plan.centre.y+0.8,"jump on moving caisson")
		expect((r.boots-r.plan.centre).distance_to(local)<0.0002,"caisson carries passenger")
		expect((r.plan.solid[0].centre-r.plan.centre).distance_to(crate)<0.0002,"caisson carries cover")
		r.travel_car(30.0)
		expect(is_equal_approx(r.position,1.0/3) and r.locking(),"cannot overshoot sealed catch")
		r.seals=3
		r.travel_car(30.0)
		expect(is_equal_approx(r.plan.centre.y,P.Plan.UPPER) and r.rise==1.0,"20.8 metre stroke")
	var car := encounter(P.RAIL)
	var x := car.boots.x
	car.seals=3
	car.travel_car(30.0)
	expect(is_equal_approx(car.boots.x,x+P.Plan.TROLLEY),"16 metre rail")

func press_and_release() -> void:
	var p := encounter(P.GATE)
	var cfg := Helm.Wire.new()
	var h := Helm.new(cfg)
	h.line = true
	var size := Vector2(780,360)
	for key in [KEY_E,KEY_G]:
		cfg.bindings.use = key
		h.keyboard(key,true)
		h.keyboard(key,false)
		h.poll(p,DT)
		expect(h.keys==P.USE,"keyboard edge")
		h.poll(p,DT)
		expect(h.keys==0,"keyboard release")
	var x := InputEventJoypadButton.new()
	x.button_index=JOY_BUTTON_X
	x.pressed=true
	h.collect(x,size)
	x.pressed=false
	h.collect(x,size)
	h.poll(p,DT)
	expect(h.keys==P.USE,"gamepad X edge")
	h.poll(p,DT)
	expect(h.keys==0,"gamepad X release")
	h.touch=true
	for display in [Vector2(390,810),Vector2(568,320),Vector2(820,390),Vector2(1024,768)]:
		h.layout(display)
		var hook: Vector2 = h.buttons.use[0]
		var independent := h.button_at(hook)=="use"
		for name in h.buttons:
			if name!="use":
				independent = independent and hook.distance_to(h.buttons[name][0])>=h.buttons.use[1]+h.buttons[name][1]
		expect(independent,"separate touch target "+str(display))
		var e := InputEventScreenTouch.new()
		e.index=1
		e.position=h.buttons.fire[0]
		e.pressed=true
		h.collect(e,display)
		e.index=2
		e.position=hook
		h.collect(e,display)
		h.poll(p,DT)
		expect(h.keys==(P.USE|P.FIRE),"simultaneous fire and grapple")
		e.canceled=true
		h.collect(e,display)
		h.poll(p,DT)
		expect(h.keys==P.FIRE,"cancelled second finger")
		h.clear()
		h.poll(p,DT)
		expect(h.keys==0,"no stuck input")

func keeper() -> void:
	for bank: int in P.SIDES:
		var p := encounter(P.TALONS,bank)
		p.cool=0
		p.hoist(DT)
		p.tag()
		expect(p.charge>0 and p.marks[0].kind==P.CLAW,"telegraphed claw")
		p.pull(p.marks[0])
		expect(p.charge==0 and p.open[p.muzzle]>0,"interrupt cast")
		p.sweep_age=DT
		p.guard=true
		p.spray(DT)
		expect(p.armour<100,"front field cannot block floor wash")
		var nail := encounter(P.TOWERS,bank,-bank)
		nail.sweep=DT
		nail.drop_hammer(DT)
		nail.drop_hammer(7.0)
		expect(nail.armour<100 and not nail.counter[nail.site()],"missed escape is recoverable")
		nail.drop_hammer(3.0)
		nail.tag()
		var hook := nail.trace(false,Vector3.UP)
		expect(hook!=null and hook.which==bank,"one-button escape works off camera")
		if hook:
			nail.pull(hook)
			for i in 124:
				nail.fly(DT,STILL,0)
				if nail.travel_time<=0:
					break
			nail.drop_hammer(1.0)
			expect(nail.counter[nail.site()] and nail.balcony==bank,"exposed far drum")
			nail.restart()
			expect(nail.balcony==-bank and not nail.counter[nail.site()],"retry remembers entry, not last dodge")
		var platform := encounter(P.TOWERS,bank,-bank)
		platform.rotor=[0,0]
		platform.progress(DT)
		platform.tag()
		expect(platform.completed and platform.marks.is_empty(),"hold until the cage lands")
		for i in 73:
			platform.progress(DT)
		platform.tag()
		expect(platform.crown==1 and platform.marks.size()==1 and platform.marks[0].kind==P.HOOK,"exit after descent")
		var pupil := encounter(P.EYELET,bank)
		pupil.reflect_socket(2)
		pupil.tag()
		expect(pupil.marks.size()==1 and pupil.marks[0].kind==P.CORE,"returned shot bypasses drums")
		pupil.hoist(4.7)
		pupil.tag()
		expect(pupil.marks.size()==2 and pupil.marks[0].kind==P.DRUM,"vulnerability window closes")
		var stopped := encounter(P.EYELET,bank)
		stopped.iris=0
		stopped.progress(DT)
		stopped.tag()
		expect(stopped.marks[0].kind==P.EXTRACT,"empty socket still needs extraction")
		stopped.pull(stopped.marks[0])
		for i in 72:
			stopped.step(DT,STILL,STILL,P.USE)
		expect(stopped.state==P.ARRIVAL,"hold does not skip finale")
		stopped.step(DT,STILL,STILL,0)
		stopped.step(DT,STILL,STILL,P.USE)
		expect(stopped.state==P.WON,"release and press skips")

func integrity() -> void:
	for side: int in P.SIDES:
		var p := encounter(P.TOWERS,side,-side)
		var saved := Save.new()
		saved.remember(p)
		var raw := saved.pack()
		var copy := P.new()
		var loaded := Save.new()
		expect(saved.path!=saved.SAVE and not saved.allowed,"independent in-memory slot")
		expect(loaded.unpack(raw) and loaded.resume(copy),"load alternate balcony")
		expect(copy.side==side and copy.balcony==-side and copy.index()==22,"branch and entry restored")
		var bad := []
		for value in [0,5,-1,1.3]:
			var data: Dictionary=JSON.parse_string(raw)
			data.slot.stats[9]=value
			bad.append(JSON.stringify(data))
		for key in ["schema","newer"]:
			var extra: Dictionary=JSON.parse_string(raw)
			extra[key]=5
			bad.append(JSON.stringify(extra))
		var impossible: Dictionary=JSON.parse_string(raw)
		impossible.slot.stats[7]=7
		impossible.slot.stats[8]=2
		bad.append(JSON.stringify(impossible))
		bad.append(" ".repeat(8193))
		bad.append("{}")
		for invalid in bad:
			expect(not loaded.unpack(invalid) and loaded.pack()==raw,"reject without mutating saved state")

func _initialize() -> void:
	climb_and_aim()
	delivery()
	press_and_release()
	keeper()
	integrity()
	print("MAIL CONTRACT ",errors==0," ",checks," checks, ",errors," failures")
	quit(0 if errors==0 else 1)
