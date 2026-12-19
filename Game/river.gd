extends Node3D
## One visible sector at a time. Nothing in this layer drives the simulation.

const Patrol := preload("res://patrol.gd")
const Rig := preload("res://rig.gd")
const Flux := preload("res://flux.gd")
const Works := preload("res://works.gd")
const Horizon := preload("res://horizon.gd")
const SKIES := [Color("2788c0"), Color("238fbc"), Color("348eb3"), Color("537caa")]
const RIMS := [Color("e9eddc"), Color("f5edda"), Color("e9e9d8"), Color("ffd4ad")]
const AMBIENT := [Color("a7c7da"), Color("a4c4d2"), Color("b4cfe0"), Color("c7b7bf")]
const SUN := [Color("ffedce"), Color("fff3dc"), Color("ffe6bd"), Color("ffbf89")]

var lens := Camera3D.new()
var light := DirectionalLight3D.new()
var atmosphere := WorldEnvironment.new()
var sky := ShaderMaterial.new()
var level: Node3D
var tool: Rig
var machines := {}
var house: Works
var wheels: Array[Rig] = []
var rescue: Array[Rig] = []
var boat: Rig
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
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.61
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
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
	light.shadow_bias = 0.22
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
	house = Works.new()
	house.run(level, p.dock)
	Horizon.new().run(level, p.sector)
	var s := p.sector
	var sun := Vector3(-0.74 * house.high_wall, 0.91 - 0.129 * s, 0.57)
	if s == 3:
		sun = Vector3(-0.46, 0.34, -0.95)
	light.look_at(-sun, Vector3.UP)
	light.light_color = SUN[s]
	sky.set_shader_parameter("zenith", SKIES[s])
	sky.set_shader_parameter("low", RIMS[s])
	sky.set_shader_parameter("sun", sun.normalized())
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
	quality(fine)

func quality(detail: bool) -> void:
	fine = detail
	light.shadow_enabled = fine
	if atmosphere.environment:
		atmosphere.environment.ambient_light_energy = 0.61 if fine else 0.76
	if house:
		house.detail(fine)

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
	boat.root.visible = p.sector == 3 or p.sector == 0
	var x := house.high_wall * -31.4
	if p.state == Patrol.ARRIVAL or p.state == Patrol.WON:
		z = lerpf(-31.4, -15.62, smoothstep(0, 5.91, p.ending_time))
		x = lerpf(-31.4, -28.98, smoothstep(0, 5.91, p.ending_time))
	boat.root.position = Vector3(x, -4.13 + 0.086 * sin(clock * 1.98), z)
	boat.root.rotation = Vector3(0.026 * sin(clock * 1.81), 0.19, 0.034 * cos(clock * 1.28))

func pose(p: Patrol) -> void:
	var size := get_viewport().get_visible_rect().size
	var ratio := size.x / maxf(1, size.y)
	lens.fov = clampf(fov + maxf(0, 1.004 - ratio) * 29.0, 35, 99)
	tool.root.visible = view == 0 and not p.state in [Patrol.WON, Patrol.ARRIVAL]
	if view == 1:
		lens.fov = 57.0
		lens.position = Vector3(-10.96, 4.81, 3.27)
		lens.look_at(Vector3(6.78, 4.96, -15.7))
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
		if p.state == Patrol.WON:
			if ratio < 1.147:
				lens.look_at(boat.root.position - Vector3.UP * 1.91)
			else:
				lens.rotate_y(0.268)
	else:
		lens.position = p.eye()
		lens.rotation = Vector3(p.pitch, -p.yaw, 0)
		tool.tool(p, clock, ratio)

func show_frame(p: Patrol, dt: float) -> void:
	if not house or house.dock != p.dock:
		prepare(p)
	if not p.reduced or not view:
		clock += dt
	house.move(p.bridge, p.door, clock, p)
	fleet(p)
	pose(p)
	flux.frame(p, dt, clock, tool, boat, lens, house.high_wall, fine)
