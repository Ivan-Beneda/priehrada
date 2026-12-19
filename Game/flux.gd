extends Node3D
## Two unlit instance batches for trails, rings and spray. Chunks integrate
## gravity and a single bounce. No time-varying image or camera filters.

const Patrol := preload("res://patrol.gd")
const Rig := preload("res://rig.gd")
const WHITE := Color("fff5d5")
const FLASH := Color("fff69c")
const SEAL := Color("162f42")
const TANGERINE := Color("f85229")
const HONEY := Color("ffae32")
const AQUA := Color("25dec6")
const SEA := Color("067c89")
const WASH := Color("b8eee2")
const FOAM := Color("e3ffeb")
const CAPACITY := 768
const ORBS := 192

class Flake:
	var at: Vector3
	var move: Vector3
	var colour: Color
	var width: float
	var length: float
	var life: float
	var duration: float
	var touched := false

var shards: Array[Flake] = []
var bars := MultiMesh.new()
var balls := MultiMesh.new()
var n := 0
var k := 0
var rng := RandomNumberGenerator.new()
var track := 0.0
var hit := Vector3.ZERO
var last := -1

func _ready() -> void:
	rng.seed = 7412
	var bead := SphereMesh.new()
	bead.radius = 1.0
	bead.height = 2.0
	bead.radial_segments = 8
	bead.rings = 4
	batch(balls, bead, ORBS)
	batch(bars, BoxMesh.new(), CAPACITY)

func batch(buffer: MultiMesh, mesh: Mesh, count: int) -> void:
	var ink := StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo = true
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	var display := MultiMeshInstance3D.new()
	buffer.transform_format = MultiMesh.TRANSFORM_3D
	buffer.use_colors = true
	buffer.mesh = mesh
	buffer.instance_count = count
	buffer.visible_instance_count = 0
	display.multimesh = buffer
	display.material_override = ink
	display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(display)

func beam(a: Vector3, b: Vector3, w: float, h: float, colour: Color) -> void:
	if n >= CAPACITY or w < 0.0001 or h < 0.0001:
		return
	var diff := b - a
	var length := diff.length()
	if length < 0.0001:
		return
	var v := diff / length
	var up := Vector3.RIGHT if absf(v.y) >= 0.99 else Vector3.UP
	var aim := Basis.looking_at(v, up).scaled_local(Vector3(w, h, length))
	bars.set_instance_transform(n, Transform3D(aim, (a + b) * 0.5))
	bars.set_instance_color(n, colour)
	n += 1

func glow(a: Vector3, size: float, colour: Color, stretch := Vector3.ONE) -> void:
	if k >= ORBS or size <= 0.001:
		return
	balls.set_instance_transform(k, Transform3D(Basis.IDENTITY.scaled(stretch * size), a))
	balls.set_instance_color(k, colour)
	k += 1

func explode(at: Vector3, kind: String, force: float, reduced: bool) -> void:
	var chips := kind == "break"
	var amount := 23 if chips else 9
	if reduced:
		amount = 4 if chips else 2
	var inks := [FLASH, WHITE, HONEY, TANGERINE]
	if kind == "field":
		inks = [SEA, WHITE, AQUA, FOAM]
	elif chips:
		inks = [TANGERINE, HONEY, SEAL, WHITE, SEAL, HONEY]
	for i in amount:
		if shards.size() >= 224:
			break
		var spark := Flake.new()
		spark.at = at
		spark.move = Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.49, 1.27), rng.randf_range(-1, 1)).normalized()
		spark.move *= (rng.randf_range(3.1, 6.7) if chips else rng.randf_range(4.7, 9.6)) * force
		spark.colour = inks[i % inks.size()]
		spark.width = rng.randf_range(0.063, 0.143) * force if chips else 0.037
		spark.length = spark.width * rng.randf_range(1.12, 2.4) if chips else rng.randf_range(0.082, 0.31)
		spark.duration = rng.randf_range(0.38, 0.91) if chips else rng.randf_range(0.082, 0.194)
		if reduced:
			spark.duration *= 0.47
		spark.life = spark.duration
		shards.append(spark)

func ingest(p: Patrol) -> void:
	for event in p.events:
		match event[0]:
			"enter":
				shards.clear()
				track = 0
			"sparks":
				explode(event[1], event[2], event[3], p.reduced)
			"beam":
				hit = event[1]
				track = 0.094

func animate(dt: float) -> void:
	for i in range(shards.size() - 1, -1, -1):
		var f := shards[i]
		f.life -= dt
		if f.life <= 0:
			shards.remove_at(i)
			continue
		f.at += dt * f.move
		f.move.y -= 16.8 * dt
		if f.at.y < 0.1 and not f.touched:
			f.move.y = absf(f.move.y) * 0.46
			f.at.y = 0.1
			f.touched = true
		var w := f.width * sqrt(f.life / f.duration)
		beam(f.at, f.at - f.move.normalized() * f.length, w, w, f.colour)

func ring(center: Vector3, radius: float, raised: bool) -> void:
	var count := clampi(ceili(radius * 6), 25, 82)
	var previous := center + Vector3.RIGHT * radius
	for j in range(1, count + 1):
		var a := TAU * j / count
		var point := center + Vector3(cos(a), 0, sin(a)) * radius
		beam(previous, point, 0.36 if raised else 0.153, 0.164, TANGERINE if j % 3 else FLASH)
		if raised:
			beam(previous + Vector3.UP * 0.109, point + Vector3.UP * 0.109, 0.152, 0.086, FLASH)
		previous = point

func pulses(p: Patrol, tool: Rig, eye: Camera3D) -> void:
	for b in p.bolts:
		if b.ring:
			ring(b.pos, b.range_m, true)
			continue
		var v := b.dir.normalized()
		var tint := AQUA if b.returning else TANGERINE
		var core := FOAM if b.returning else FLASH
		var aura := SEA if b.returning else HONEY
		var c := b.pos
		glow(c, 0.209, tint)
		glow(c + c.direction_to(eye.position) * 0.128, 0.135, core)
		beam(c, c - v * 1.09, 0.085, 0.085, tint)
		beam(c - v * 0.92, c - v * 1.47, 0.041, 0.041, aura)
	for m in p.bots:
		if p.dynamo > 0.0 or (p.linked() and m != p.captain):
			var power := p.source() if p.dynamo > 0 else p.captain.pos
			var radius := 0.61 if p.dynamo > 0 else p.captain.radius
			var dir := power.direction_to(m.pos)
			var head := power + dir * radius
			var tail := m.pos - dir * m.radius
			if head.distance_to(tail) > 0.49:
				beam(head, tail, 0.038, 0.041, SEA)
				for i in 4:
					var f := fmod(m.age * 0.72 + i * 0.25, 1.0)
					beam(head.lerp(tail, f), head.lerp(tail, minf(f + 0.087, 1.0)), 0.073, 0.077, AQUA)
		if m.wind <= 0:
			continue
		if m.arc:
			ring(Vector3(m.pos.x, 0.121, m.pos.z), 1.31 + m.wind * 2.76, false)
		var d := m.pos.direction_to(m.aim)
		var at: Vector3 = m.pos + d * float(Patrol.Machine.SOCKET[m.role])
		var aim := (m.aim - at).limit_length(2.86)
		var colour := TANGERINE if not m.arc else HONEY
		var size := m.wind * 0.26 + 0.123
		glow(at, size, colour)
		glow(at + d * (size * 0.69), size * 0.679, FLASH)
		if m.wind > 0.34 and not m.arc:
			for j in 3:
				beam(at + aim * (0.17 + j * 0.31), at + aim * (0.34 + j * 0.31), 0.05, 0.05, colour)
	if track <= 0.0 or not tool.root.visible:
		return
	var nominal := tool.root.to_global(Vector3(0, 0.021, -1.032))
	var offset := eye.to_local(nominal)
	var factor := tan(deg_to_rad(eye.fov * 0.5)) * 1.46 * float(tool.shell.get_shader_parameter("snug"))
	var a := eye.to_global(offset * Vector3(factor, factor, 1))
	var fraction := track / 0.094
	var ray := a.direction_to(hit)
	var cross := ray.cross(Vector3.UP).normalized() * 0.025
	beam(a + cross, hit + cross, fraction * 0.051, fraction * 0.044, AQUA)
	beam(a, hit, fraction * 0.036, fraction * 0.034, FOAM)
	glow(a + ray * 0.12, fraction * 0.097, FOAM)

func shore(p: Patrol, t: float, ferry: Rig, side: int, detail: bool) -> void:
	if not detail or p.reduced:
		return
	for i in 4:
		var loop := fmod(t * 0.077 + i * 0.0071, 1.0)
		var c := Vector3(67.0 * sin(TAU * loop), 17.1 + i * 0.61, -33.2 + 9.1 * cos(TAU * loop) + sin(i) * 2.71)
		var climb := sin(t * 5.09 + i * 0.64) * 0.31
		beam(c, c + Vector3(0, 0.05 + climb, 0.69), 0.163, 0.058, WHITE)
		beam(c, c + Vector3(0, 0.05 + climb, -0.69), 0.163, 0.058, WHITE)
	var moving := p.state == Patrol.ARRIVAL
	for i in ((38 if moving else 14) if ferry.root.visible else 0):
		var life := fmod(t * 0.89 + i * 0.3142, 1.0)
		var s := 1.0 if i % 2 else -1.0
		var point := ferry.root.position + Vector3(s * (1.39 + life * 1.26), -0.03, (2.38 - life * 9.87))
		point.y = -4.196 + 0.171 * sin(life * PI) + 0.067 * sin(t * 3.6 + i)
		glow(point, (1.0 - life) * (0.25 if moving else 0.14), FOAM if i % 3 == 0 else WASH, Vector3(1.0, 0.59, 2.3))
	if p.sector == 1 or p.sector == 3:
		return
	for i in range(-1, 7):
		if (i + p.sector + 4) % 4 == 2:
			continue
		for j in 17:
			var life := fmod(t * 1.37 + j * 0.6187 + 0.13 * i + 1.0, 1.0)
			var point := Vector3(side * (19.01 - life * 1.41), -4.19 + sin(PI * life) * 0.96 + 0.27 * cos(j), -2.05 - i * 10.1 + (j - 8.0) * 0.506)
			glow(point, 0.37 * (1.0 - 0.87 * life), WASH if j % 3 else WHITE, Vector3(1.3, 0.73, 1.1))

func frame(p: Patrol, dt: float, t: float, rig: Rig, ferry: Rig, eye: Camera3D, side: int, detail: bool) -> void:
	n = 0
	k = 0
	if last != p.index():
		shards.clear()
		track = 0
		last = p.index()
	animate(dt)
	pulses(p, rig, eye)
	shore(p, t, ferry, side, detail)
	bars.visible_instance_count = n
	balls.visible_instance_count = k
	track = maxf(0, track - dt)
