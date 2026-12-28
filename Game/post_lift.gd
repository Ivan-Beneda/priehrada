extends "res://post_cars.gd"
## Presentation only. Independent of combat, collision, saves and fixed ticks.

const Flux := preload("res://flux.gd")
var plan: Plan
var machine: Bolt
var talons: Array[Bolt] = []
var strikers: Array[Bolt] = []
var actors := {}
var gun: Bolt
var lens: Camera3D
var flashes: Flux
var title := false
var high := true
var fraction := 0.0
var mail := 0

func run(parent: Node3D, p: P, camera: Camera3D, fx: Flux, rifle: Bolt) -> void:
	plan = p.plan
	gun = rifle
	gun.fittings()
	lens = camera
	flashes = fx
	static_site(parent)
	tracks(p)
	machine = Bolt.new(parent,"zeriav")
	for i in 2:
		talons.append(Bolt.new(parent,"klieste"))
		strikers.append(Bolt.new(parent,"raznik"))

func lanterns(p: P, t: float) -> void:
	var bank := p.side if p.side!=0 else p.selected
	for key: Vector2i in anchors:
		var anchor: Bolt = anchors[key]
		anchor.root.visible = key.x == p.yard+1 and key.x != P.BOAT
		if key.x == P.BOAT:
			anchor.root.visible = p.yard == P.OFFICE and p.confirmed and key.y == bank
		if key.x == P.TOWERS and p.yard == P.TOWERS:
			anchor.root.visible = key.y != p.balcony and not p.completed
		if key.x == P.EYELET:
			anchor.root.visible = p.yard == P.TOWERS and p.completed and p.crown>=1
		if anchor.root.visible and p.travel_time>0 and p.eye().distance_squared_to(anchor.root.position)<5.76:
			anchor.root.visible=false
		if anchor.root.visible:
			var ready := p.completed or key.x == p.yard
			anchor.shell.set_shader_parameter("charge",float(ready))
			if ready:
				var pos := anchor.root.position
				flashes.glow(pos+Vector3.UP*0.815,0.119,LEMON)
				flashes.glow(pos+Vector3.UP*0.857,0.061,MILK)
	for k in 3:
		var letter := stamps[k]
		letter.root.visible = p.card() == k
		if letter.root.visible:
			var position: Vector3 = Plan.STAMPS[k]
			letter.root.position = position+Vector3.UP*(0.104*sin(t*2.7))
			letter.root.rotation.y = atan2(p.boots.x-position.x,p.boots.z-position.z)
			letter.root.rotation.z = 0.117*cos(t*1.418)
			var m := letter.root.position
			for i in 5:
				var phi := t*1.211+TAU*i/5
				flashes.glow(m+Vector3(cos(phi)*0.523,sin(t*1.31+i)*0.35,sin(phi)*0.51),
					0.032,LEMON if i%2 else PORCELAIN)
	for key: Vector2i in catches:
		var latch: Bolt = catches[key]
		latch.root.visible = key.x >= p.yard and (key.x > p.yard or key.y >= p.seals)
		if key.x == P.BOAT:
			latch.root.visible = latch.root.visible and p.yard >= P.BOAT and bank != 0
			latch.root.position = p.lamp_for(key.x,key.y,bank)
		var active := key.x == p.yard and key.y == p.seals and (key.x == P.GATE or p.locking())
		latch.lens.set_shader_parameter("charge",float(active))
		latch.pieces.Valve.rotation.z = float(p.hits)*0.493 if active else 0.0
	selectors.visible = p.yard<=P.OFFICE
	selectors.position.y = -4.23*smoothstep(0,0.343,p.travel_total-p.travel_time) if p.destination==P.BOAT else 0.0
	for i in 2:
		var socket := sockets[i]
		socket.shell.set_shader_parameter("active",float(bank==BOTH[i]))
		if bank == BOTH[i] and selectors.visible and p.travel_time<=0:
			var stem := socket.root.position+Vector3.UP*1.06
			flashes.beam(stem+Vector3.LEFT*1.21,stem+Vector3.RIGHT*1.21,0.059,0.087,MIST)

func fleets(p: P) -> void:
	for id in actors.keys():
		var bot := p.by_id(id)
		if not bot:
			actors[id].remove()
			actors.erase(id)
	for bot in p.bots:
		if not actors.has(bot.id):
			var form: String = "svorka" if bot.role == P.Machine.SHIELD else P.Machine.BODIES[bot.role]
			actors[bot.id] = Bolt.new(structure,form)
		actors[bot.id].machine(bot)

func cargos(p: P, t: float) -> void:
	door.position.y = (1.0 if title else smoothstep(0,1,p.gate_opens))*11.98
	cabs[P.RAIL].position = Plan.deck(P.RAIL,0,p.trolley)
	# Keep the suspended cage above the crossing until both drums fail.
	var cradle := cabs[5]
	cradle.position.y = Plan.ORIGINS[P.EYELET].y+6.32*(1.0-smoothstep(0,1,p.crown))
	for s in BOTH:
		for j in BOTH:
			var start := cradle.position+Vector3(s*4.976,-0.483,j*3.644)
			flashes.beam(start,Vector3(start.x,55.481,start.z),0.126,0.131,SOOT)
	for parcel in freight:
		parcel.visible = p.side == P.MAIL
	var bank := p.side if p.side!=0 else p.selected
	var ratio := p.rise if not title else 0.74
	mail = 0 if bank == P.MAIL or bank == 0 else 1
	var ends := p.state in [P.ARRIVAL,P.WON]
	fraction = (1.0 if p.reduced else smoothstep(0.13,11.56,p.ending_time)) if ends else 0
	var motion := Vector2.ZERO
	for i in 2:
		var s: int = BOTH[i]
		var at := Plan.deck(P.BOAT,s,ratio if i==mail else -ratio)
		buckets[i].position = at
		falls[i].scale.y = at.y+9.847
		weights[i].position = Vector3(s*14.26,26.159-at.y*0.623,-35.204)
		for j in BOTH:
			var weight := weights[i].position+Vector3(0,4.271,j*0.61)
			flashes.beam(weight,Vector3(weight.x,42.391,-38.29+j*0.634),0.139,0.132,WIRE)
			for leg in BOTH:
				var mount := at+Vector3(s*5.803+leg*1.877,1.949,j*8.766)
				flashes.beam(mount,mount+Vector3.UP*(42.67-mount.y),0.091,0.103,WIRE)
		var boat := vessels[i]
		var run := fraction if i==mail else 0.0
		endcaps[i].position.y = -2.41*(1.0 if p.reduced else smoothstep(0,1.56,p.ending_time)) if ends and i==mail else 0.0
		var point := at + Vector3(s*(5.803-12.972*smoothstep(0.56,0.943,run)),-0.532,-1.321-run*84.21)
		var amplitude := 0.048 if not p.reduced else 0.0
		point.y += sin(t*1.817+i)*amplitude
		boat.root.position = point
		# Orient the bow with the tangent of the middle S bend.
		var bend := clampf((run-0.56)/0.383,0,1)
		var heading := s*atan2(12.972*6.0*bend*(1.0-bend),84.21*0.383)
		boat.root.rotation = Vector3(sin(t*1.7)*0.387*amplitude,heading+0.012*sin(t*0.52)*amplitude,cos(t*1.13)*0.558*amplitude)
		boat.pieces.Flag.rotation.x = 0.073*sin(t*3.52)
		motion[i] = 0.133+sin(run*PI)
		pool.set_shader_parameter("bow" if i==0 else "tow",point)
		if run > 0 and high:
			var stream := sin(PI*run)
			for k in 35:
				var part := fmod(k*0.23141+t*0.986,1.0)
				var fall := 1.0-part
				var sign_ := 1 if k%2 else -1
				var from := point + Vector3(sign_*(0.916+1.97*part),-0.09+0.151*sin(part*PI),-1.42+8.37*part).rotated(Vector3.UP,heading)
				flashes.glow(from,stream*fall*0.239,MILK if k%3 else MIST,Vector3(1.071,0.513,2.214))
	bell.toll(t,0.191 if title or bank != P.BELL else 0.469 if not ends else 1.0)
	var pilot := vessels[mail].root
	rider.root.position = pilot.position + Vector3(-0.129,0.871,-2.163).rotated(Vector3.UP,pilot.rotation.y)
	rider.root.rotation.y = pilot.rotation.y-2.812
	rider.wave(t,smoothstep(1.618,4.281,p.ending_time))
	pool.set_shader_parameter("motion",motion)
	pool_gate.position.y = TOP + 16.81*smoothstep(0.137,5.002,p.ending_time)

func apparatus(p: P,t: float) -> void:
	var release := smoothstep(0.27,3.126,p.ending_time)
	var body := p.boss()
	var aim := p.pupil()
	var first := p.yard == P.TALONS
	if p.travel_time > 0 and p.destination != p.yard:
		var tilt := smoothstep(0,1,1.0-p.travel_time/p.travel_total)
		if p.destination == P.TOWERS:
			body = body.lerp(Vector3(0,40.94,-88),tilt)
		elif p.destination == P.EYELET:
			body = body.lerp(Vector3(0,46.7,-96.4),tilt)
	if p.yard < P.TALONS:
		body.y += 6.72*(1.0-smoothstep(0.57,1.0,p.rise))
	machine.root.position = body+Vector3(0,4.34,-0.719)*release
	machine.root.rotation.z = 0.248*release
	machine.gate(p,t)
	for i in 2:
		var s: int = BOTH[i]
		var base := machine.root.position + Vector3(s*3.12,3.714,-0.07)
		for k in BOTH:
			var start := base+Vector3(k*0.354,0,0)
			flashes.beam(start,Vector3(start.x,55.82,start.z),0.166,0.184,WIRE)
		var arm := talons[i]
		var hub := body + ((p.jaw(i) if p.yard<=P.TALONS else p.drum(i))-p.boss())
		var broken: bool = p.cuffs[i] == 0 if first else p.rotor[i]==0
		arm.root.position = hub+Vector3(s*3.193,-1.531,0)*release
		arm.root.rotation.z = s*0.084*sin(t*1.971+i)+s*(0.44 if broken else 0.0)+s*release*1.168
		arm.grip(p,i,t)
		var cross := machine.root.position + Vector3(s*2.7,0.64,-0.64)
		for h in BOTH:
			var socket := arm.root.position+Vector3(0,h*0.87,-1.66)
			var root := cross+Vector3(0,h*0.843,0)
			flashes.beam(root,socket,0.435,0.373,SOOT)
			flashes.beam(root,root.lerp(socket,0.517),0.691,0.619,PETROL)
			flashes.beam(root.lerp(socket,0.528),root.lerp(socket,0.652),0.529,0.512,BRASS)
		if p.charge > 0 and p.muzzle == i:
			flashes.glow(hub+Vector3.BACK*0.931,0.451,ROBIN)
		var hammer := strikers[i]
		var down := 0.0
		var marked := p.yard == P.TOWERS and p.bait == s and p.sweep_age > 0
		if marked:
			down = 1.0-smoothstep(0,0.86,p.sweep_age)
		elif p.yard == P.TOWERS and p.bait == s and p.wash > 0:
			down = smoothstep(0.04,0.841,p.wash)
		var landing := Plan.deck(P.TOWERS,s)
		hammer.root.position = landing+Vector3.UP*lerpf(9.66,0.057,down)
		hammer.root.rotation.y = t*0.312
		flashes.beam(landing+Vector3.UP*14.366,hammer.root.position+Vector3.UP*3.316,0.217,0.224,WIRE)
	if p.charge > 0:
		var from := p.hardpoint(p.muzzle)
		if p.muzzle == 2:
			from = aim+Vector3.BACK*0.869
		var ray := from.direction_to(p.salvo)
		var factor := 1.0-clampf(p.charge,0,1)
		flashes.glow(from+ray*0.397,0.249+0.42*factor,ROBIN)
		flashes.glow(from+ray*(0.548+0.32*factor),0.167+0.311*factor,LEMON)
		for k in 8:
			flashes.beam(from+ray*(0.731+k*0.771),from+ray*(1.071+k*0.771),0.054,0.071,ROBIN)
	if p.sweep_age > 0:
		var at := p.plan.centre if p.yard != P.TOWERS else Plan.deck(P.TOWERS,p.bait)
		var radius_ := p.plan.radius
		var mix := clampf(p.sweep_age/p.wash_time(),0,1)
		for i in 7:
			var a := at+Vector3(-radius_.x,0.142,radius_.y*(i-3)/3.17)
			var b := a+Vector3.RIGHT*(radius_.x*2)
			flashes.beam(a,b,0.057,0.054,ROBIN)
			flashes.beam(a,a.lerp(b,1.0-mix),0.091,0.077,LEMON)
		if p.yard==P.TOWERS:
			ring(at+Vector3.UP*0.16,2.47+mix*2.148,LEMON)
	if p.wash > 0:
		var frac := 1.0-clampf(p.wash/0.93,0,1)
		for k in (64 if high else 19):
			var x := sin(k*6.047)*p.plan.radius.x
			var z := p.plan.radius.y*frac*2.23+cos(k*9.38)*0.218
			var point := p.foam+Vector3(x,0.036+absf(sin(k*1.64))*0.533,z)
			if p.yard==P.TOWERS:
				point = p.foam+Vector3(sin(k*0.873)*frac*5,0.073+sin(PI*frac)*1.292,cos(k*0.873)*frac*5)
			flashes.glow(point,(1.0-frac)*0.366,MIST if k%2 else PORCELAIN,Vector3(1.63,0.45,0.726))
	if p.resonance > 0:
		var wave := 1.0-p.resonance/1.26
		ring(p.plan.centre+Vector3.UP*(0.14+wave),wave*22.684,MIST)
	if p.state==P.ARRIVAL and p.ending_time < 3.2 and not p.reduced:
		for i in 52:
			var life := p.ending_time*0.629-i*0.015
			if life>0 and life<1:
				var at := aim + Vector3(sin(i)*life*9.22,life*(13.43-24.18*life),cos(i*0.623)*life*8.31)
				flashes.beam(at,at+Vector3.UP*0.331,0.062,0.081,LEMON if i%2 else ROBIN)

func ring(at: Vector3, r: float, hue: Color) -> void:
	var start := at+Vector3.RIGHT*r
	for i in range(1,35):
		var angle := i*TAU/34
		var end := at+Vector3(cos(angle)*r,0,sin(angle)*r)
		flashes.beam(start,end,0.093,0.089,hue)
		start = end

func towline(p: P) -> void:
	if (p.travel_time<=0 and p.tug<=0) or not gun.root.visible:
		return
	var tip := gun.root.to_global(Vector3(0,0.023,-1.147))
	var offset := lens.to_local(tip)
	var gain := tan(deg_to_rad(lens.fov*0.5))*1.46*float(gun.shell.get_shader_parameter("snug"))
	var a := lens.to_global(offset*Vector3(gain,gain,1))
	# Retract as the lens passes the socket. A line crossing the near plane
	# would become a full-screen flash when turning during the ascent.
	var b := p.target
	var depth := -lens.to_local(b).z
	if depth<1.38:
		return
	var retract := smoothstep(1.38,4.37,depth)
	var mid := a.lerp(b,0.518)
	var slack := 0.427*(1.0-minf(1,p.tug*2.76)) if p.travel_time<=0 else 0.041
	var last := a
	for i in range(1,13):
		var ratio := i/12.0
		var point := a.lerp(b,ratio)-Vector3.UP*slack*sin(ratio*PI)
		flashes.beam(last,point,0.029*retract,0.027*retract,LEMON if i%2 else BRASS)
		last = point
	flashes.glow(mid,0.042*retract,LEMON)
	flashes.glow(b,0.091*retract,MILK)

func ending(p: P, aspect: float) -> void:
	var boat := vessels[mail].root.position
	var side: int = BOTH[mail]
	var age := p.ending_time
	var narrow := aspect < 1.15
	lens.fov = 46.0 if not narrow else lerpf(78.0,70.0,smoothstep(0.52,0.82,aspect))
	if p.reduced:
		# One stationary composition for the entire crossing, including the report.
		lens.position = boat+Vector3(-side*(9.92 if narrow else 6.93),3.51,-4.73)
		lens.look_at(boat+Vector3(0,1.94,-0.43))
	elif age < 2.93:
		# Follow the core first. The monitor never shakes or rolls.
		lens.position = Vector3(-2.41,47.129,-81.216)
		lens.look_at(Vector3(0,47.43+age*0.777,-96.316))
	elif age >= 8.36 or p.state == P.WON:
		if narrow:
			lens.position = boat+Vector3(-side*9.137,4.23,9.82)
			lens.look_at(boat+Vector3(0,1.941,-0.273))
		else:
			lens.position = boat+Vector3(-side*7.632,3.994,7.906)
			lens.look_at(boat+Vector3(0,2.371,-1.389))
		if p.state==P.WON and not narrow:
			lens.rotate_y(-0.269)
	else:
		var ramp := smoothstep(2.93,8.36,age)
		lens.position = boat+Vector3(-side*(4.81+1.17*ramp),4.521-1.638*ramp,-5.99+4.14*ramp)
		if narrow:
			lens.position += Vector3(-side*4.932,1.326,0)
		lens.look_at(boat+Vector3(0,1.945,-0.179 if narrow else -1.128))

func pose(p: P,t: float,fov: float,aspect: float) -> void:
	lens.fov = clampf(fov+maxf(0,1.004-aspect)*29.0,35,99)
	gun.root.visible = not title and p.state not in [P.ARRIVAL,P.WON]
	if title:
		lens.position = Vector3(-15.167,36.411,-38.984)
		lens.fov = 57.0
		lens.look_at(Vector3(2.228,35.916,-71.392))
		if aspect>=1.147:
			lens.rotate_y(-0.318)
	elif p.state in [P.ARRIVAL,P.WON]:
		ending(p,aspect)
	else:
		lens.position = p.eye()
		lens.rotation = Vector3(p.pitch,-p.yaw,0)
		gun.gun(p,t,aspect)

func frame(p: P,dt: float,time: float,fov: float,book: bool,fine: bool) -> void:
	var size := lens.get_viewport().get_visible_rect().size
	var aspect := size.x / maxf(1,size.y)
	title = book
	high = fine
	var t := time if not p.reduced else 0.0
	pool.set_shader_parameter("seconds",t)
	cascade.set_shader_parameter("seconds",t)
	flashes.start_frame(p,dt)
	fleets(p)
	lanterns(p,t)
	cargos(p,t)
	apparatus(p,t)
	pose(p,t,fov,aspect)
	if not title:
		flashes.pulses(p,gun,lens)
		towline(p)
	flashes.close_frame(dt)
