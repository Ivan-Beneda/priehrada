extends RefCounted
## Low-poly silhouette bands and wooded banks around the fictional reservoir.
## Seeded once, then submitted as two static meshes.

const Batch := preload("res://batch.gd")
const LIGHTS := [
	[Color("39758a"), Color("568697"), Color("94bcc5"), Color("b8d1d1")],
	[Color("2e6876"), Color("518295"), Color("7aaced"), Color("bad5df")],
	[Color("4e7577"), Color("758d93"), Color("a4b7bf"), Color("d2cabe")],
	[Color("425e7a"), Color("6b7b92"), Color("b2a1a1"), Color("ffd8b1")],
	[Color("172f50"), Color("354561"), Color("655774"), Color("ba686b")],
	[Color("172e45"), Color("324260"), Color("4c6077"), Color("647996")],
	[Color("152c4b"), Color("233b5b"), Color("2f5076"), Color("345d88")],
	[Color("272f50"), Color("494d6a"), Color("925d76"), Color("d98b86")],
]
const LEAVES := [Color("175d58"), Color("25705e"), Color("437862"), Color("32685b"), Color("57865f")]
const CENTRE := Vector3(0, 0, -26)
var hills := Batch.new()
var wisps := Batch.new()
var rng := RandomNumberGenerator.new()

func run(parent: Node3D, sector: int) -> void:
	rng.seed = 16844 + sector
	for layer in range(3, -1, -1):
		ridge(layer, LIGHTS[sector][layer])
	for side in [-1, 1]:
		bank(side, sector)
	for i in 17:
		var theta := TAU * (i + rng.randf_range(-0.2, 0.2)) / 17
		var place := CENTRE + Vector3(sin(theta) * 295.0, rng.randf_range(70, 186), cos(theta) * 295)
		cloud(place, theta, rng.randf_range(12, 31), sector)
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	if sector >= 4:
		paint.albedo_color = Color("acbede") if sector == 7 else Color("829ebd")
	hills.build(parent, paint, "Gorge", false)
	wisps.build(parent, paint, "Clouds", false)

func ridge(layer: int, base: Color) -> void:
	var distance := 106 + layer * 52
	var prior := Vector3.ZERO
	var bottom := Vector3.ZERO
	var prior_mid := Vector3.ZERO
	var first := Vector3.ZERO
	var start := Vector3.ZERO
	var first_mid := Vector3.ZERO
	var count := 106 + 12 * layer
	for i in count + 1:
		var angle := TAU * i / count
		var crest := 0.245 + layer * 0.045
		crest += sin(angle * 5 + layer * 1.22) * 0.113 + cos(angle * 8 + layer) * 0.049
		crest += rng.randf_range(-0.05, 0.047)
		crest *= 0.73 + 0.35 * absf(sin(angle))
		var dir := Vector3(sin(angle), 0, cos(angle))
		var top := CENTRE + distance * (dir + Vector3.UP * crest)
		var lower := CENTRE + distance * 0.79 * dir - Vector3.UP * 21
		var middle := top.lerp(lower, rng.randf_range(0.28, 0.57)) - dir * rng.randf_range(3, 11)
		if i == 0:
			first = top
			first_mid = middle
			start = lower
		if i == count:
			top = first
			lower = start
			middle = first_mid
		if i > 0:
			var face := base.lightened(rng.randf_range(0.01, 0.083))
			var shade := base.darkened(rng.randf_range(0.015, 0.126))
			hills.tri(top, prior, middle, face)
			hills.tri(middle, prior, prior_mid, shade)
			hills.tri(middle, prior_mid, bottom, base)
			hills.tri(lower, middle, bottom, shade)
			if layer > 1 and top.y > distance * 0.363:
				var a := top.lerp(prior, 0.975).lerp(CENTRE, 0.004)
				var b := top.lerp(middle, rng.randf_range(0.19, 0.53)).lerp(CENTRE, 0.004)
				hills.tri(top.lerp(CENTRE, 0.004), a, b, face.lightened(0.36))
		prior = top
		prior_mid = middle
		bottom = lower

func bank(side: int, sector: int) -> void:
	var x := 45.8 + sector * 1.37
	var foot := Vector3.ZERO
	var lip := Vector3.ZERO
	var highline := Vector3.ZERO
	var needle := Vector3.ZERO
	for i in 47:
		var z := 51.0 - 3.65 * i
		var slope := x + sin(i * 0.48) * 4.68 + cos(i * 0.27) * 3.67
		var h := 4.8 + 1.9 * sin(i * 0.39) + rng.randf_range(-0.7, 0.8)
		var a := Vector3(side * (slope - 4.07), -7, z)
		var b := Vector3(side * slope, h, z)
		var c := Vector3(side * (slope + 15.9), h + 8.6, z)
		var d := Vector3(side * (slope + 53.0), -11.2, z)
		if i > 0:
			hills.tri(a, foot, b, Color("537c78"))
			hills.tri(b, foot, lip, Color("678879").darkened(rng.randf() * 0.15))
			hills.face(b, lip, highline, c, Color("537b65"))
			hills.face(c, highline, needle, d, Color("437469"))
		for j in 6:
			var t := rng.randf_range(0.0, 1.0)
			var origin := b.lerp(c, t) - Vector3.UP
			origin.z += rng.randf_range(-1.96, 1.96)
			fir(origin, rng.randf_range(2.07, 8.46), LEAVES[rng.randi_range(0, LEAVES.size()-1)])
		foot = a
		lip = b
		highline = c
		needle = d

func fir(base: Vector3, height: float, tone: Color) -> void:
	for part in 2:
		var p := base + Vector3.UP * height * 0.36 * part
		var top := base + Vector3.UP * height * (0.78 + part * 0.22)
		var w := height * (0.221 - part * 0.054)
		for edge in 4:
			var a := Vector3(cos(edge * PI / 2), 0, sin(edge * PI / 2))
			var b := Vector3(-a.z, 0, a.x)
			hills.tri(p + a * w, p + b * w, top, tone.lightened(0.031 * part).darkened(0.046 * edge))

func cloud(p: Vector3, theta: float, scale: float, sector: int) -> void:
	var flank := Vector3(cos(theta), 0, -sin(theta))
	var outward := Vector3(sin(theta), 0, cos(theta))
	var light := Color("fbf6e5") if sector < 3 else Color("ffddc3")
	var shade := Color("e1ece9") if sector < 3 else Color("e7b5ab")
	if sector >= 4:
		light = Color("fc947c") if sector == 7 else Color("455572")
		shade = Color("8b546b") if sector == 7 else Color("242f50")
	for i in 6:
		var radius := scale * rng.randf_range(0.57, 1.04)
		var centre := p + flank * scale * (i * 0.91 - 2.4) + outward * rng.randf_range(0, 6)
		var h := radius * rng.randf_range(0.33, 1.09)
		var prev := centre + flank * radius
		for j in range(1, 10):
			var angle := j * PI / 9
			var edge := centre + flank * cos(angle) * radius + Vector3.UP * sin(angle) * h
			wisps.tri(centre, prev, edge, light)
			prev = edge
		wisps.tri(centre + flank * radius, centre - flank * radius, centre - Vector3.UP * radius * 0.19, shade)
	for i in 3:
		var c := p - Vector3.UP * scale * (0.24 + i * 0.12) - flank * scale * (1.01 + 1.53 * i)
		wisps.sheet(c, flank * scale * rng.randf_range(0.49, 1.68), Vector3.UP * 0.49, shade)
