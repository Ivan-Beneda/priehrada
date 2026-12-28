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

func arc(a: Vector3, b: Vector3, f: float) -> void:
	var along := a.direction_to(b)
	var side := along.cross(Vector3.UP).normalized()
	var prev := a
	for i in range(1,10):
		var next := a.lerp(b, i/9.0)
		if i < 9:
			next += (side * sin(1.7*i+f*7.0) + Vector3.UP * sin(3.7*i+f*6.0)) * 0.19
		beam(prev, next, 0.104*f, 0.091*f, AQUA)
		beam(prev, next, 0.064*f, 0.11*f, FLASH)
		prev = next

func circumference(center: Vector3, r: float, ink: Color, vertical := false, wide := 0.081, split := 0) -> void:
	var previous := center + Vector3.RIGHT*r
	for i in range(1,33):
		var angle := TAU*i/32
		var point := center + (Vector3(cos(angle),sin(angle),0) if vertical else Vector3(cos(angle),0,sin(angle))) * r
		if split == 0 or i%split:
			beam(previous,point,wide,wide,ink)
		previous = point

func ground_mark(b: Patrol.Bolt) -> void:
	var left := b.left / b.fuse
	var c := b.pos
	circumference(c, b.radius, TANGERINE, false, 0.132, 4)
	circumference(c + Vector3.UP*0.066, b.radius * left, FLASH)
	var projectile := c + Vector3.UP * left * 14.86
	glow(projectile, 0.314, TANGERINE)
	glow(projectile - Vector3.UP*0.21, 0.213, FLASH)
	beam(projectile, projectile + Vector3.UP*1.93, 0.115, 0.115, HONEY)
	for i in 4:
		var dir := (Vector3.LEFT if i%2 else Vector3.FORWARD) * (-1 if i<2 else 1)
		beam(c + dir*0.139,c + dir*0.76,0.12,0.12,TANGERINE)

func night(p: Patrol) -> void:
	if p.arc_time > 0.0:
		arc(p.arc_from, p.arc_to, p.arc_time/0.21)
	if p.wave_time > 0:
		circumference(p.wave_from, 5.47*(1-p.wave_time/0.32), AQUA)
	if p.watch.active():
		var marker := p.watch.lantern
		marker.y = 0.08
		circumference(marker, Patrol.Watch.LINK, AQUA if p.watch.nearby else HONEY, false, 0.075, 3)
		circumference(marker, 0.62, FOAM)
		var prev := marker
		for i in range(p.watch.leg, p.watch.track.size()):
			var next: Vector3 = p.watch.track[i]
			next.y = 0.047
			for j in 5:
				beam(prev.lerp(next, j*0.2), prev.lerp(next, j*0.2+0.096), 0.081,0.078,AQUA)
			prev = next
	if p.state == Patrol.RELAY:
		for i in 3:
			var hot: bool = i == p.watch.sequence[p.watch.pointer]
			var color := FLASH if hot else SEA
			if p.watch.last_lamp == i:
				if p.watch.confirmed > 0:
					color = AQUA
				elif p.watch.mistake > 0:
					color = TANGERINE
			var center := p.watch.relay(i,p.yard) + Vector3.BACK*0.456
			circumference(center, 0.713, color, true, 0.093)
			if hot:
				circumference(center, 1.07, HONEY, true, 0.09, 4)
	if p.index() == 11:
		for j in 2:
			if p.watch.route != j+1 and p.state != Patrol.REROUTE:
				continue
			var ink := AQUA if j == 0 else HONEY
			circumference(Patrol.Watch.SWITCHES[j] + Vector3.UP*0.066, Patrol.Watch.SOCKET, ink, false, 0.091, 4)
	if p.sector == 7:
		var lamp := Vector3(-21.7,20.31,-36.1)
		var direction := Vector3.RIGHT.rotated(Vector3.UP, 0.31 if p.reduced else p.tick_time*0.46)
		glow(lamp+direction*2.08,0.514,FLASH)
		glow(lamp-direction*2.08,0.514,FLASH)

func pulses(p: Patrol, tool: Rig, eye: Camera3D) -> void:
	if p.upstream():
		night(p)
	for b in p.bolts:
		if b.fuse > 0:
			ground_mark(b)
			continue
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
		if m.tether >= 0:
			var patient := p.by_id(m.tether)
			if patient:
				var src := m.pos - Vector3.UP*0.31
				beam(src, patient.pos, 0.054,0.054,Color("4acb86"))
				for i in 4:
					glow(src.lerp(patient.pos, fmod(m.age+i*0.25,1.0)),0.113,Color("bdf8ad"))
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
		if m.mortar:
			var aim_at := Vector3(m.aim.x,0.067,m.aim.z)
			circumference(aim_at, 2.4, HONEY, false, 0.073, 4)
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
	for i in (0 if p.upstream() else 4):
		var loop := fmod(t * 0.077 + i * 0.0071, 1.0)
		var c := Vector3(67.0 * sin(TAU * loop), 17.1 + i * 0.61, -33.2 + 9.1 * cos(TAU * loop) + sin(i) * 2.71)
		var climb := sin(t * 5.09 + i * 0.64) * 0.31
		beam(c, c + Vector3(0, 0.05 + climb, 0.69), 0.163, 0.058, WHITE)
		beam(c, c + Vector3(0, 0.05 + climb, -0.69), 0.163, 0.058, WHITE)
	var moving := p.state == Patrol.ARRIVAL
	if p.upstream() and p.watch.ending(p.hauled) == 3 and p.state in [Patrol.WON,Patrol.ARRIVAL]:
		var aft := ferry.root.position + Vector3(-0.6,0.7,-3.19)
		var bow := ferry.root.position + Vector3(-1.08,0.64,-5.43)
		beam(aft,bow,0.051,0.049,HONEY)
	for i in ((38 if moving else 14) if ferry.root.visible else 0):
		var life := fmod(t * 0.89 + i * 0.3142, 1.0)
		var s := 1.0 if i % 2 else -1.0
		var point := ferry.root.position + Vector3(s * (1.39 + life * 1.26), -0.03, (2.38 - life * 9.87))
		point.y = -4.196 + 0.171 * sin(life * PI) + 0.067 * sin(t * 3.6 + i)
		glow(point, (1.0 - life) * (0.25 if moving else 0.14), FOAM if i % 3 == 0 else WASH, Vector3(1.0, 0.59, 2.3))
	if p.upstream():
		if p.sector in [4,6] and p.state != Patrol.WON:
			var focus := p.eye()
			for i in 104:
				var x := fposmod(i*2.31 + t*0.43, 23.0)-11.5
				var z := fposmod(i*5.347 + t*0.73, 24.0)-12.0
				var y := fposmod(5.961*i - t*9.36, 10.1)
				if x*x+z*z < 4.0:
					continue
				var a := Vector3(focus.x + x, y, focus.z + z)
				beam(a, a+Vector3(-0.02,0.3,-0.032),0.009,0.012,Color("7d9bb5"))
		return
	if p.sector == 1 or p.sector == 3:
		return
	for i in range(-1, 7):
		if (i + p.sector + 4) % 4 == 2:
			continue
		for j in 17:
			var life := fmod(t * 1.37 + j * 0.6187 + 0.13 * i + 1.0, 1.0)
			var point := Vector3(side * (19.01 - life * 1.41), -4.19 + sin(PI * life) * 0.96 + 0.27 * cos(j), -2.05 - i * 10.1 + (j - 8.0) * 0.506)
			glow(point, 0.37 * (1.0 - 0.87 * life), WASH if j % 3 else WHITE, Vector3(1.3, 0.73, 1.1))

func start_frame(p: Patrol, dt: float) -> void:
	n = 0
	k = 0
	if last != p.index():
		shards.clear()
		track = 0
		last = p.index()
	animate(dt)

func frame(p: Patrol, dt: float, t: float, rig: Rig, ferry: Rig, eye: Camera3D, side: int, detail: bool) -> void:
	start_frame(p,dt)
	pulses(p, rig, eye)
	shore(p, t, ferry, side, detail)
	close_frame(dt)

func close_frame(dt: float) -> void:
	bars.visible_instance_count = n
	balls.visible_instance_count = k
	track = maxf(0, track - dt)
