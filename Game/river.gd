extends Node3D
## One visible sector at a time. Nothing in this layer drives the simulation.

const Patrol := preload("res://patrol.gd")
const Rig := preload("res://rig.gd")
const Courier := preload("res://post_runner.gd")
const Post := preload("res://post_lift.gd")
const Flux := preload("res://flux.gd")
const Works := preload("res://works.gd")
const Horizon := preload("res://horizon.gd")
const SKIES := [Color("336286"), Color("406f83"), Color("3b6780"), Color("525d7a"), Color("212955"), Color("141f42"), Color("101e43"), Color("41437f")]
const RIMS := [Color("c5cec8"), Color("d2c8b4"), Color("bbcac6"), Color("ecb891"), Color("e5836f"), Color("587697"), Color("496b9d"), Color("fcaa78")]
const AMBIENT := [Color("a7c7da"), Color("a4c4d2"), Color("b4cfe0"), Color("c7b7bf"), Color("718ec5"), Color("718db8"), Color("6282b4"), Color("988cb6")]
const SUN := [Color("ffedce"), Color("fff3dc"), Color("ffe6bd"), Color("ffbf89"), Color("ffa267"), Color("a6c4df"), Color("91bff8"), Color("ff9f66")]

var lens := Camera3D.new()
var light := DirectionalLight3D.new()
var atmosphere := WorldEnvironment.new()
var sky := ShaderMaterial.new()
var level: Node3D
var tool: Rig
var machines := {}
var house: Works
var postal: Post
var line: Post.Bolt
var wheels: Array[Rig] = []
var rescue: Array[Rig] = []
var boat: Rig
var crew: Array[Rig] = []
var tow: Rig
var lantern: Rig
var halo: OmniLight3D
var dark := false
var fine := true
var fov := 66.0
var clock := 0.0
var flux := Flux.new()
var view := 0

func _ready() -> void:
	lens.near = 0.046
	lens.far = 425
	add_child(lens)
	lens.current = true
	tool = Rig.new(lens, "induktor")
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky.shader = preload("res://shaders/sky.gdshader")
	sky.set_shader_parameter("field",preload("res://weather.gd").grain())
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.61
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.fog_enabled = true
	env.fog_mode = Environment.FOG_MODE_DEPTH
	env.fog_depth_begin = 20
	env.fog_depth_end = 345
	env.fog_depth_curve = 0.94
	env.fog_density = 0.81
	env.fog_sky_affect = 0.0
	atmosphere.environment = env
	add_child(atmosphere)
	light.light_energy = 0.78
	light.shadow_enabled = true
	light.shadow_bias = 0.135
	light.shadow_normal_bias = 1.73
	light.directional_shadow_max_distance = 58
	light.directional_shadow_blend_splits = true
	light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(light)
	add_child(flux)

func prepare(p: Patrol) -> void:
	if level:
		level.visible = false
		level.queue_free()
	level = Node3D.new()
	add_child(level)
	machines.clear()
	wheels.clear()
	rescue.clear()
	if line:
		line.root.visible = false
	postal = null
	if p is Courier:
		house = null
		dark = false
		tool.root.visible = false
		if not line:
			line = Post.Bolt.new(lens,"navijak")
		postal = Post.new()
		postal.run(level,p,lens,flux,line)
		light.light_energy = 0.734
		light.look_at(Vector3(0.851,-0.694,-0.551), Vector3.UP)
		light.light_color = Color("ffe4bd")
		sky.set_shader_parameter("zenith",Color("235479"))
		sky.set_shader_parameter("low",Color("efca97"))
		sky.set_shader_parameter("sun",Post.SUN.normalized())
		sky.set_shader_parameter("night",false)
		sky.set_shader_parameter("high",Color("fff1d2"))
		atmosphere.environment.fog_depth_begin = 9
		atmosphere.environment.fog_depth_end = 218
		atmosphere.environment.fog_density = 0.74
		atmosphere.environment.ambient_light_color = Color("a3c6d9")
		atmosphere.environment.fog_light_color = Color("c1c3ba")
		quality(fine)
		return
	house = Works.new()
	house.run(level, p.dock)
	Horizon.new().run(level, p.sector)
	var s := p.sector
	dark = p.upstream()
	lantern = null
	halo = null
	if dark:
		lantern = Rig.new(level, "lucerna")
		halo = OmniLight3D.new()
		halo.omni_range = 6.85
		halo.light_energy = 1.46
		halo.light_color = Color("ffc37d")
		level.add_child(halo)
		for j in 2:
			var spot := OmniLight3D.new()
			spot.light_color = Color("ffaf5d") if j == 0 else Color("75e4ef")
			spot.light_energy = 1.63 if s == 5 else 1.23
			spot.omni_range = 10.36
			spot.position = p.dock.stations[j] + Vector3(0, 3.65, 1.54)
			level.add_child(spot)
	var sun := Vector3(-0.74 * house.high_wall, 0.91 - 0.129 * s, 0.57)
	if s == 3:
		sun = Vector3(-0.46, 0.34, -0.95)
	if dark:
		sun = Vector3(-0.49, 0.46, -0.96) if s == 4 else Vector3(0.43, 0.72, -0.79)
		if s == 7:
			sun = Vector3(-0.51, 0.27, -0.98)
	light.light_energy = 0.456 if dark else 0.668
	light.look_at(-sun, Vector3.UP)
	light.light_color = SUN[s]
	sky.set_shader_parameter("zenith", SKIES[s])
	sky.set_shader_parameter("low", RIMS[s])
	sky.set_shader_parameter("sun", sun.normalized())
	sky.set_shader_parameter("night", dark)
	sky.set_shader_parameter("high", SUN[s] if dark else Color(0.99,0.956,0.836))
	atmosphere.environment.fog_depth_begin = 7 if dark else 12
	atmosphere.environment.fog_depth_end = 197 if dark else 257
	atmosphere.environment.fog_density = 0.68 if dark else 0.81
	atmosphere.environment.ambient_light_color = AMBIENT[s]
	atmosphere.environment.fog_light_color = RIMS[s]
	for j in 2:
		var wheel := Rig.new(level, "rozvadzac")
		wheel.root.position = p.dock.stations[j]
		wheels.append(wheel)
		var buoy := Rig.new(level, "boja")
		buoy.root.position = p.dock.beacons[j]
		rescue.append(buoy)
	boat = Rig.new(level, "prievoz")
	crew.clear()
	tow = null
	if p.sector == 7:
		for i in 2:
			crew.append(Rig.new(boat.root, "merac"))
		tow = Rig.new(level, "cln")
	quality(fine)

func quality(detail: bool) -> void:
	fine = detail
	light.shadow_enabled = fine
	if atmosphere.environment:
		atmosphere.environment.ambient_light_energy = 0.64 if dark else 0.492 if fine else 0.615
	if house:
		house.detail(fine)
	if postal:
		postal.detail(fine)
		atmosphere.environment.ambient_light_energy = 0.55 if fine else 0.572

func fleet(p: Patrol) -> void:
	for id in machines.keys():
		var actor := p.by_id(id)
		if not actor or machines[id].type != Patrol.Machine.BODIES[actor.role]:
			machines[id].remove()
			machines.erase(id)
	for bot in p.bots:
		if not machines.has(bot.id):
			machines[bot.id] = Rig.new(level, Patrol.Machine.BODIES[bot.role])
		machines[bot.id].machine(bot)
	for i in 2:
		wheels[i].valve(1.0 if i < p.yard else p.dial if i == p.yard else 0.0)
		var buoy := rescue[i].root
		buoy.visible = not p.rescued(i)
		buoy.position.y = p.dock.beacons[i].y + 0.072 * sin(clock * 2.19 + i)
		buoy.rotation.y = 0.43 * clock
	var z := -31.4 + 0.81 * sin(clock * 0.46)
	if lantern:
		lantern.escort(p, clock)
		halo.visible = lantern.root.visible and fine
		halo.position = lantern.root.position + Vector3.UP * 0.63
	boat.root.visible = p.sector in [0, 3, 6, 7]
	var x := house.high_wall * -31.4
	if p.state == Patrol.ARRIVAL or p.state == Patrol.WON:
		z = lerpf(-31.4, -15.62, smoothstep(0, 5.91, p.ending_time))
		x = lerpf(-31.4, -28.98, smoothstep(0, 5.91, p.ending_time))
	boat.root.position = Vector3(x, -4.13 + 0.086 * sin(clock * 1.98), z)
	boat.root.rotation = Vector3(0.026 * sin(clock * 1.81), 0.19, 0.034 * cos(clock * 1.28))
	if tow:
		var arriving := p.state in [Patrol.ARRIVAL, Patrol.WON]
		var ending := p.watch.ending(p.hauled)
		for i in crew.size():
			crew[i].root.visible = arriving and ending > 0
			crew[i].crewman(i, 0.0 if p.reduced else clock)
		tow.root.visible = arriving and ending == 3
		tow.root.position = boat.root.position + Vector3(-1.41, 0.061+sin(clock*2.39)*0.13, -7.11)
		tow.root.rotation = Vector3(sin(clock*1.3)*0.047,0.18+0.12*cos(clock*1.31),sin(clock*1.16)*0.033)

func pose(p: Patrol) -> void:
	var size := get_viewport().get_visible_rect().size
	var ratio := size.x / maxf(1, size.y)
	lens.fov = clampf(fov + maxf(0, 1.004 - ratio) * 29.0, 35, 99)
	tool.root.visible = view == 0 and not p.state in [Patrol.WON, Patrol.ARRIVAL]
	if view == 1:
		lens.fov = 57.0
		lens.position = Vector3(-10.96, 4.81, 3.27)
		lens.look_at(Vector3(6.78, 4.96, -15.7))
		if ratio>=1.147:
			lens.rotate_y(-0.49 if not dark else -0.317)
		if ratio < 1.147:
			lens.position = Vector3(-3.76, 11.92, 3.27)
			lens.fov = 70.0
			lens.look_at(Vector3(17.91, -3.48, -15.34))
	elif view == 2:
		lens.fov = 58.0
		lens.position = Vector3(3.21, 12.02, -17.8)
		lens.look_at(Vector3(-2.28, 1.5, -33.15))
	elif p.state in [Patrol.ARRIVAL, Patrol.WON]:
		lens.fov = 46.0
		lens.position = Vector3(-35.42, -0.75, -7.38)
		lens.look_at(boat.root.position + Vector3.UP * 1.27)
		if dark:
			var far := 0.0 if p.reduced else smoothstep(0, 5.5, p.ending_time)
			lens.position = Vector3(-38.73 - 1.4*far, 0.38 + 2.7*far, -11.24 + 1.51*far)
			lens.fov = 44.0
			var retrieval := p.watch.ending(p.hauled) == 3
			if retrieval and ratio >= 1.147:
				lens.position += Vector3(-5.47, 1.4, 0.81)
			lens.look_at(boat.root.position + Vector3(0, 1.63, -2.52 if retrieval and ratio >= 1.147 else -0.81))
		if p.state == Patrol.WON:
			if ratio < 1.147:
				lens.position = boat.root.position + Vector3(-18.53, 5.84, 9.79)
				lens.fov = 48.0
				lens.look_at(boat.root.position + Vector3.UP*1.37)
				lens.rotate_object_local(Vector3.RIGHT, -0.324)
			else:
				lens.rotate_y(-0.292)
	else:
		lens.position = p.eye()
		lens.rotation = Vector3(p.pitch, -p.yaw, 0)
		tool.tool(p, clock, ratio)

func show_frame(p: Patrol, dt: float, touch := false) -> void:
	if p is Courier:
		if not postal or postal.plan != p.dock:
			prepare(p)
		if not p.reduced or not view:
			clock += dt
		line.touch_safe = touch
		postal.frame(p,dt,clock,fov,view==1,fine)
		return
	if not house or house.dock != p.dock:
		prepare(p)
	if not p.reduced or not view:
		clock += dt
	house.move(p.bridge, p.door, clock, p)
	fleet(p)
	pose(p)
	flux.frame(p, dt, clock, tool, boat, lens, house.high_wall, fine)
