extends RefCounted
## Folded rock strata and layered spruce stands around the reservoir.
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
var branches := Batch.new()
var rng := RandomNumberGenerator.new()

func run(parent: Node3D, sector: int) -> void:
	rng.seed = 16844 + sector
	for layer in range(3, -1, -1):
		ridge(layer, LIGHTS[sector][layer])
	for side in [-1, 1]:
		bank(side, sector)
	var rock := ShaderMaterial.new()
	rock.shader = preload("res://shaders/gorge.gdshader")
	rock.set_shader_parameter("field",preload("res://weather.gd").grain())
	var leaves := ShaderMaterial.new()
	leaves.shader = rock.shader
	leaves.set_shader_parameter("field",preload("res://weather.gd").grain())
	leaves.set_shader_parameter("spruce",true)
	if sector >= 4:
		for coat in [rock,leaves]:
			coat.set_shader_parameter("tint",Color("a2adb9") if sector == 7 else Color("657fa6"))
	hills.build(parent,rock,"Gorge",false)
	branches.build(parent,leaves,"Reservoir spruce",false)

func ridge(layer: int, base: Color) -> void:
	var distance := 106 + layer * 52
	var prior := Vector3.ZERO
	var bottom := Vector3.ZERO
	var prior_mid := Vector3.ZERO
	var first := Vector3.ZERO
	var start := Vector3.ZERO
	var first_mid := Vector3.ZERO
	var count := 481 + 31 * layer
	for i in count + 1:
		var angle := TAU * i / count
		var crest := 0.245 + layer * 0.045
		crest += sin(angle * 5 + layer * 1.22) * 0.113 + cos(angle * 8 + layer) * 0.049
		crest += sin(angle*16+sin(angle*33.0))*0.021+cos(angle*72+layer*11)*0.008
		crest += rng.randf_range(-0.0084, 0.0092)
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
			if layer > 1 and top.y > distance * 0.47:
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
		for j in 13:
			var t := rng.randf_range(0.0, 1.0)
			var origin := b.lerp(c, t) - Vector3.UP
			origin.z += rng.randf_range(-1.96, 1.96)
			fir(origin, rng.randf_range(2.07, 8.46), LEAVES[rng.randi_range(0, LEAVES.size()-1)])
		foot = a
		lip = b
		highline = c
		needle = d

func fir(base: Vector3, height: float, tone: Color) -> void:
	var lean := rng.randf_range(-0.11,0.11)
	var axis := rng.randf_range(-1.51,1.51)
	var crown := Vector3(lean,1.0,0.019)*height
	var width := height*rng.randf_range(0.18,0.296)
	for i in 2:
		var azimuth := axis+i*PI*0.5
		var bough := Vector3(cos(azimuth),0,sin(azimuth))*width
		branches.face(base-bough,base+bough,base+bough+crown,base-bough+crown,tone)
