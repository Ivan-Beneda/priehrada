extends "res://fittings.gd"
## Walkable surfaces, industrial cover and mechanical transitions.

const Weather := preload("res://weather.gd")
const BRIDGE := Color("327973")
var stone := ShaderMaterial.new()
var water := ShaderMaterial.new()
var fall := ShaderMaterial.new()
var metal := ShaderMaterial.new()
var poster := StandardMaterial3D.new()
var bridge_deck: Node3D
var guarded: Node3D
var lock_water: Node3D
var hatch: Node3D
var dock: Dock
var parent: Node3D
var kits: MeshInstance3D
var flywheels: Array[Node3D] = []
var switches: Array[Node3D] = []

func run(root: Node3D, model: Dock) -> void:
	parent = root
	dock = model
	sector = dock.sector
	high_wall = 1 if sector in [0, 3, 4, 6, 7] else -1
	stone.shader = preload("res://shaders/concrete.gdshader")
	water.shader = preload("res://shaders/water.gdshader")
	fall.shader = water.shader
	fall.set_shader_parameter("cascade", true)
	metal.shader = preload("res://shaders/steel.gdshader")
	for coating in [metal,stone,water,fall]:
		coating.set_shader_parameter("field", Weather.grain())
	stone.set_shader_parameter("occlusion", Weather.floor_mask(dock))
	metal.set_shader_parameter("wet", sector >= 4)
	water.set_shader_parameter("sky_tint", Color("adc2c8") if sector < 3 else Color("deac8f") if sector in [3,4,7] else Color("7186a4"))
	poster.vertex_color_use_as_albedo = true
	poster.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	poster.cull_mode = BaseMaterial3D.CULL_DISABLED
	if sector >= 4:
		water.set_shader_parameter("deep", Color("102b46"))
		water.set_shader_parameter("shallow", Color("276388"))
		water.set_shader_parameter("wash", Color("ffcb93") if sector == 7 else Color("81c1d9"))
		stone.set_shader_parameter("wet", true)
		upstream()
	elif sector == 3:
		marina()
	else:
		turbine_house()
	for i in 2:
		court(i)
	for part in dock.solid:
		cover(part)
	crossing()
	equip(dock)
	kits = hardware.build(root,metal,"Replaceable parts",false)
	shell.build(root, stone, "Concrete")
	paint.build(root, metal, "Works")
	etch.build(root, poster, "Enamel", false)
	bright.build(root, poster, "Glass", false)
	liquid.build(root, water, "River", false)
	if not drops.points.is_empty():
		drops.build(root, fall, "Spill", false)

func detail(fine: bool) -> void:
	kits.visible = fine
	metal.set_shader_parameter("fine",fine)
	water.set_shader_parameter("fine", fine)
	fall.set_shader_parameter("fine", fine)
	stone.set_shader_parameter("fine", fine)

func court(i: int) -> void:
	if sector == 2:
		gallery(i, dock)
		return
	if sector == 3:
		wharf(i, dock)
		return
	var start := Dock.FOYER if i == 0 else Dock.NORTH
	var end := Dock.SOUTH if i == 0 else Dock.END
	var mid := (start + end) * 0.5
	var length := start - end
	shell.box(0, -0.624, mid, 28.1, 1.248, length, SLAB if i == 0 else ASH)
	shell.box(0, -3.66, mid, 27.01, 4.81, length - 0.28, ASH)
	for j in 2:
		var s := j * 2 - 1
		var x := 13.91 * s
		safety(Vector3(x, 0, start), Vector3(x, 0, end))
		paint.box(x, -0.47, mid, 0.39, 0.39, length, INK)
		# Finely inset guide stripes and edge drains.
		etch.sheet(Vector3(x - s * 0.52, 0.009, mid), Vector3.RIGHT * 0.067, Vector3.FORWARD * (length * 0.48), GOLD)
		etch.sheet(Vector3(s * 2.01, 0.008, mid), Vector3.RIGHT * 0.041, Vector3.FORWARD * (length * 0.485), PAPER)
		for k in 6:
			var line := start - 1.48 - k * 4.38
			etch.sheet(Vector3(s * 1.78, 0.009, line), Vector3.RIGHT * 0.056, Vector3.FORWARD * 0.54, ORANGE)
			etch.sheet(Vector3(x - s * 0.71, 0.011, line), Vector3.RIGHT * 0.19, Vector3.FORWARD * 0.502, STEEL)
			for n in 5:
				etch.sheet(Vector3(x - s * 0.71, 0.013, line + 0.39 - 0.19 * n), Vector3.RIGHT * 0.147, Vector3.FORWARD * 0.041, INK)
		for k in 3:
			var z := start - 4.1 - k * 8.67
			var edge := Vector3(x + s * 0.13, 0, z)
			paint.box(edge.x, 2.19, edge.z, 0.087, 4.38, 0.087, INK)
			paint.box(edge.x, 0.87, edge.z, 0.206, 1.74, 0.21, STEEL)
			paint.box(edge.x, 1.47, edge.z, 0.216, 0.22, 0.222, PAPER)
			paint.beam(edge + Vector3.UP * 4.26, edge + Vector3(-s * 1.14, 4.73, 0), 0.119, 0.121, STEEL)
			paint.box(edge.x - s * 1.12, 4.73, edge.z, 0.631, 0.146, 0.25, INK)
			bright.box(edge.x - s * 1.14, 4.646, edge.z, 0.52, 0.079, 0.22, PAPER)
	var channel := end if i == 0 else start
	safety(Vector3(-13.94, 0, channel), Vector3(dock.gap_x - Dock.WIDTH, 0, channel))
	safety(Vector3(13.94, 0, channel), Vector3(dock.gap_x + Dock.WIDTH, 0, channel))
	for n in range(-5, 6):
		var x := dock.gap_x + n * 0.417
		etch.sheet(Vector3(x, 0.011, channel + (0.63 if i == 0 else -0.63)), Vector3.RIGHT * 0.101, Vector3.FORWARD * 0.38, GOLD)
	var at := Vector3(0, 0.019, start - 3.3)
	arrow(at, Vector3.FORWARD, 0.89, PAPER)
	arrow(Vector3(dock.gap_x if i == 0 else 0.0, 0.019, end + 2.89), Vector3.FORWARD, 0.87, PAPER)
	if i == 0:
		safety(Vector3(13.94, 0, start), Vector3(-13.94, 0, start))

func cover(part: Dock.Plinth) -> void:
	var at := part.centre
	var x := at.x
	var z := at.z
	var w := part.span.x
	var h := part.span.y
	var d := part.span.z
	match part.style:
		"step":
			shell.block(at, part.span, ASH)
			paint.box(x, h - 0.04, z + d * 0.49, w, 0.086, 0.038, STEEL)
			etch.sheet(Vector3(x, h + 0.009, z + d * 0.37), Vector3.RIGHT * (w * 0.49), Vector3.FORWARD * 0.048, STRAW)
		"deck":
			shell.block(at, part.span, STONE)
			paint.block(at - Vector3.UP * 0.38, Vector3(w + 0.043, 0.42, d + 0.024), BASE)
			paint.block(at + Vector3.UP * 0.58, Vector3(w + 0.051, 0.062, d + 0.027), INK)
			safety(Vector3(x + 2.1 * signf(x), h, z - d / 2), Vector3(x + 2.1 * signf(x), h, z + d / 2))
			arrow(Vector3(x, h + 0.016, z + 2.86), Vector3.FORWARD, 0.722, GOLD)
		"loft":
			paint.block(at, part.span, STEEL)
			for j in 23:
				paint.box(x, part.top - 0.029, z + 5.17 - j * 0.47, w, 0.069, 0.424, PIPE if j % 3 else TEAL)
		"station":
			var base := at.y - h * 0.5
			shell.box(x, base - 0.031, z, 3.621, 0.069, 3.64, STONE)
			for s: int in [-1, 1]:
				etch.sheet(Vector3(x + s * 1.69, base + 0.021, z), Vector3.RIGHT * 0.09, Vector3.FORWARD * 1.78, TEAL)
				etch.sheet(Vector3(x, base + 0.021, z + s * 1.69), Vector3.RIGHT * 1.78, Vector3.FORWARD * 0.09, TEAL)
				paint.box(x + s * 1.24, base + 0.437, z, 0.185, 0.879, 0.19, STEEL)
				bright.box(x + s * 1.24, base + 0.841, z, 0.191, 0.131, 0.19, GOLD)
		"block":
			shell.block(at, part.span, STONE)
			paint.block(at - Vector3.UP * h * 0.362, Vector3(w + 0.048, 0.24, d + 0.048), LIP)
			paint.block(at + Vector3.UP * h * 0.32, Vector3(w + 0.034, 0.077, d + 0.033), ORANGE)
			for s: int in [-1, 1]:
				paint.box(x + s * (w * 0.421), h - 0.046, z, 0.083, 0.102, d + 0.015, STEEL)
		"crate":
			paint.block(at, part.span, TEAL)
			paint.block(at + Vector3.UP * h * 0.41, Vector3(w + 0.083, 0.139, d + 0.081), INK)
			paint.block(at - Vector3.UP * h * 0.41, Vector3(w + 0.087, 0.135, d + 0.088), STEEL)
			for s: int in [-1, 1]:
				paint.box(x + s * w * 0.36, h / 2, z, 0.113, h + 0.018, d + 0.147, STRAW)
				paint.box(x, h / 2, z + s * d * 0.36, w + 0.121, h + 0.027, 0.101, STEEL)
			paint.box(x, h * 0.47, z + d * 0.51, 0.526, 0.284, 0.054, PAPER)
		"pump":
			pump(part)
		"drum", "dynamo":
			drum(part)
			if sector == 1:
				rotor(part, part.style == "dynamo")

func pump(part: Dock.Plinth) -> void:
	var a := part.centre
	var x := a.x
	var z := a.z
	var w := part.span.x
	var h := part.span.y
	var d := part.span.z
	shell.box(x, 0.18, z, w, 0.36, d, ASH)
	paint.box(x, h * 0.5, z, w * 0.97, h * 0.82, d * 0.86, BASE)
	paint.box(x, h * 0.909, z, w, h * 0.15, d, TEAL)
	paint.box(x, h * 0.8, z, w * 1.004, 0.091, d, PAPER)
	for s: int in [-1, 1]:
		var y := h * 0.512
		var axis := Vector3.RIGHT * s * w * 0.461
		var top := Vector3(x, y, z) + axis
		paint.tube(top, top + Vector3.RIGHT * s * 0.258, h * 0.27, STEEL, 14)
		paint.tube(top, top + Vector3.RIGHT * s * 0.284, h * 0.228, INK, 14)
		for j in 9:
			paint.box(x + s * (w * 0.471 + 0.264), y, z + (j - 4) * h * 0.044, 0.065, h * 0.331, 0.042, PIPE)
			paint.box(x + w * (j - 4) * 0.091, y, z + s * d * 0.45, w * 0.041, h * 0.54, d * 0.095, PIPE if j % 4 else STEEL)
	paint.box(x, h * 0.53, z + d * 0.495, w * 0.34, h * 0.26, 0.087, INK)
	for j in 3:
		bright.box(x - w * 0.079 + j * 0.079 * w, h * 0.54, z + d * 0.518, w * 0.047, 0.14, 0.086, GOLD if j < 1 else GLINT)

func drum(part: Dock.Plinth) -> void:
	var x := part.centre.x
	var z := part.centre.z
	var r := part.span.x * 0.5
	var h := part.span.y
	var low := Vector3(x, 0, z)
	var high := low + Vector3.UP * h
	shell.box(x, 0.18, z, r * 2, 0.36, r * 2, ASH)
	paint.tube(low + Vector3.UP * 0.34, high - Vector3.UP * 0.219, r * 0.93, TEAL, 16)
	paint.tube(low + Vector3.UP * 0.39, low + Vector3.UP * 0.571, r, BASE, 16)
	paint.tube(high - Vector3.UP * 0.421, high - Vector3.UP * 0.136, r, ORANGE, 16)
	paint.tube(high - Vector3.UP * 0.147, high, r, PAPER, 16)
	paint.tube(high, high + Vector3.UP * 0.053, r * 0.74, BASE, 16)
	for j in 12:
		var theta := TAU * j / 12
		var centre := low + Vector3(sin(theta), 0, cos(theta)) * r * 0.949
		paint.block(centre + Vector3.UP * (h * 0.52), Vector3(0.096, h - 0.68, 0.161), STEEL, Basis(Vector3.UP, theta))
		paint.block(centre + Vector3.UP * (h - 0.288), Vector3(0.116, 0.161, 0.21), INK, Basis(Vector3.UP, theta))
		var bolt := high + Vector3(sin(theta), 0, cos(theta)) * r * 0.86
		paint.tube(bolt, bolt + Vector3.UP * 0.039, 0.048, BASE, 6)

func rotor(part: Dock.Plinth, active: bool) -> void:
	var r := part.span.x * 0.437
	var centre := part.centre + Vector3.UP * part.span.y * 0.5
	var pin := Batch.new()
	var disc := Batch.new()
	var coil := Batch.new()
	for i in 12:
		var theta := TAU * i / 12
		var axis := Basis(Vector3.UP, theta)
		disc.block(axis.z * (0.54 * r), Vector3(0.23 * r, 0.134, 0.49 * r), TEAL if i % 2 else PIPE, axis.rotated(Vector3.UP, 0.49))
	disc.tube(Vector3.UP * -0.087, Vector3.UP * 0.157, 0.35 * r, STEEL)
	disc.tube(Vector3.UP * 0.153, Vector3.UP * 0.202, r * 0.29, INK)
	var gear := disc.build(parent, metal, "Turbine")
	gear.position = centre + Vector3.UP * 0.127
	flywheels.append(gear)
	if not active:
		return
	pin.tube(Vector3.DOWN * 0.61, Vector3.UP * 0.54, 0.458, INK)
	pin.tube(Vector3.UP * 0.515, Vector3.UP * 0.64, 0.66, GOLD)
	pin.tube(Vector3.DOWN * 0.53, Vector3.DOWN * 0.44, 0.57, GOLD)
	for j in 4:
		var axis := Basis(Vector3.UP, TAU * j / 4.0)
		pin.block(axis.z * 0.69, Vector3(0.092, 1.18, 0.127), STEEL, axis)
	for i in 5:
		var a := Vector3.UP * (i * 0.18 - 0.389)
		coil.tube(a, a + Vector3.UP * 0.119, 0.567, Color("f5ff9b") if i % 2 else Color("4fffe3"), 12)
	var core := pin.build(parent, metal, "Dynamo")
	core.position = Dock.TURBINES[switches.size()]
	var wind := coil.build(parent, poster, "Winding", false)
	wind.position = core.position
	switches.append(wind)

func crossing() -> void:
	var x := dock.gap_x
	var deck := Batch.new()
	var seal := Batch.new()
	var barrier := Batch.new()
	var pit := Batch.new()
	pit.sheet(Vector3(0, 0, -26), Vector3.RIGHT * 18.21, Vector3.FORWARD * 4.07, Color.WHITE)
	lock_water = pit.build(parent, water, "Lock", false)
	barrier.box(x, 0.762, -22.04, 5.26, 0.32, 0.123, LIP)
	barrier.box(x, 0.396, -22.04, 5.26, 0.147, 0.127, INK)
	for k in range(-4, 5):
		barrier.block(Vector3(x + k * 0.61, 0.759, -22.032), Vector3(0.267, 0.326, 0.126), PAPER, Basis(Vector3.BACK, -0.54))
	guarded = barrier.build(parent, metal, "Gate")
	deck.box(x, -0.33, -26, 5.22, 0.621, 8.07, BASE)
	for j in 16:
		deck.box(x, -0.035, -22.25 - j * 0.5, 5.26, 0.071, 0.47, PIPE)
	for s: int in [-1, 1]:
		var edge := x + s * Dock.WIDTH
		deck.box(edge, 0.149, -26, 0.16, 0.299, 8.06, ORANGE)
		deck.box(edge, 1.06, -26, 0.09, 0.089, 8.06, GOLD)
		deck.box(edge, 0.65, -26, 0.046, 0.059, 8.06, STEEL)
		deck.box(edge - s * 0.52, 0.018, -26, 0.11, 0.021, 7.92, GOLD)
		for j in 5:
			deck.box(edge, 0.519, -22.15 - j * 1.924, 0.075, 1.08, 0.075, ORANGE)
	bridge_deck = deck.build(parent, metal, "Drawbridge")
	seal.box(0, 2.48, -56.47, 5.92, 4.96, 0.429, BASE)
	for i in 14:
		seal.box(0, i * 0.35 + 0.17, -56.237, 5.28, 0.071, 0.105, STEEL)
	for s in [-1,1]:
		seal.block(Vector3(s * 0.421, 2.33, -56.108), Vector3(1.16, 0.33, 0.057), PAPER, Basis(Vector3.BACK, s * -0.79))
	hatch = seal.build(parent, metal, "Lift")
	hatch.visible = sector != 3

func move(raised: float, opened: float, seconds: float, p) -> void:
	for i in flywheels.size():
		if not p.reduced:
			flywheels[i].rotation.y = seconds * (1.42 + i * 0.59)
	for i in switches.size():
		switches[i].visible = i > p.yard or (i == p.yard and p.dynamo > 0.0)
	var blend := smoothstep(0, 1.0, raised)
	bridge_deck.position.y = lerpf(-4.78, 0, blend)
	guarded.position.y = -1.55 * smoothstep(0.72, 1.0, raised)
	lock_water.position.y = lerpf(-0.15, -3.49, blend)
	hatch.position.y = smoothstep(0.0, 1.0, opened) * 5.11
	fall.set_shader_parameter("seconds", seconds)
	water.set_shader_parameter("seconds", seconds)
