extends "res://patina.gd"
## Permanent brick arches, sorting hall, ship-lift steelwork and surrounding
## drowned roofs. All construction is batched by finish, never by brick.

const Plan := preload("res://post_plan.gd")
const Weather := preload("res://weather.gd")
const Trail := preload("res://horizon.gd")
const Bolt := preload("res://post_rig.gd")
const FACE := preload("res://type/saira-condensed-latin-900-normal.woff2")
const SOOT := Color("172531")
const PETROL := Color("16565c")
const DARK := Color("113a3d")
const LEMON := Color("ffd248")
const ROBIN := Color("ff602c")
const MILK := Color("f6e5bb")
const RAINDROP := Color("9ab7b4")
const PORCELAIN := Color("d5d9c8")
const ROSE := Color("a84933")
const CEDAR := Color("a45836")
const CHESTNUT := Color("65341e")
const PATINA := Color("678e84")
const WIRE := Color("272d35")
const POST := Color("b82e22")
const MOSS := Color("508173")
const MIST := Color("72d3c4")
const BRASS := Color("e9ab5d")
const LOWER := -3.72
const DEEP := -11.42
const TOP := 31.52
const SUN := Vector3(-0.821,0.529,-0.963)
const BOTH: Array[int] = [-1,1]

var structure: Node3D
var tile := Batch.new()
var oak := Batch.new()
var extras := Batch.new()
var steel := ShaderMaterial.new()
var plate := ShaderMaterial.new()
var brick := ShaderMaterial.new()
var wood := ShaderMaterial.new()
var lime := ShaderMaterial.new()
var pool := ShaderMaterial.new()
var cascade := ShaderMaterial.new()
var glow := StandardMaterial3D.new()
var extra_mesh: MeshInstance3D
var sunken := RandomNumberGenerator.new()
var door := Node3D.new()
var selectors := Node3D.new()
var pool_gate: Node3D
var lights: Array[OmniLight3D] = []

func finish(parent: Node3D, draft: Batch, coating: Material, tag: String, cast := true) -> MeshInstance3D:
	if draft.points.is_empty():
		return null
	return draft.build(parent, coating, tag, cast)

func make_skin() -> void:
	var coatings := [steel,brick,plate,lime,wood]
	for i in coatings.size():
		var mix: ShaderMaterial = coatings[i]
		mix.shader = preload("res://shaders/post_skin.gdshader")
		mix.set_shader_parameter("grain", i)
		mix.set_shader_parameter("field", Weather.grain())
	pool.shader = preload("res://shaders/post_pool.gdshader")
	pool.set_shader_parameter("field", Weather.grain())
	pool.set_shader_parameter("sun", SUN.normalized())
	pool.set_shader_parameter("sky", Color("e9d8bd"))
	cascade.shader = preload("res://shaders/water.gdshader")
	cascade.set_shader_parameter("field",Weather.grain())
	cascade.set_shader_parameter("sky_tint",Color("d4e5e1"))
	cascade.set_shader_parameter("cascade",true)
	glow.vertex_color_use_as_albedo = true
	glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glow.cull_mode = BaseMaterial3D.CULL_DISABLED

func detail(high: bool) -> void:
	for m in [steel,brick,plate,lime,wood,pool,cascade]:
		m.set_shader_parameter("fine",high)
	if extra_mesh:
		extra_mesh.visible = high
	for lamp in lights:
		lamp.visible = high

func signboard(parent: Node3D, at: Vector3, words: String, size: float, ink := MILK, angle := 0.0) -> void:
	var text := Label3D.new()
	text.text = words
	text.font = FACE
	text.font_size = 92
	text.pixel_size = size/66
	text.position = at
	text.rotation.y = angle
	text.modulate = ink
	text.outline_size = 0
	text.double_sided = false
	text.alpha_cut = Label3D.ALPHA_CUT_DISCARD
	text.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(text)

func bulb(at: Vector3, spread := 5.2, tint := Color("ffb959"), energy := 1.89) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = tint
	lamp.omni_range = spread
	lamp.light_energy = energy
	lamp.position = at
	lights.append(lamp)
	structure.add_child(lamp)

func wire(a: Vector3, b: Vector3, sag: float, radius := 0.031, lanterns := false) -> void:
	var p := a
	for i in range(1,13):
		var fraction := i/12.0
		var point := a.lerp(b, fraction) - Vector3.UP * sin(PI*fraction)*sag
		paint.beam(p, point, radius, radius, WIRE)
		if lanterns and i < 12:
			extras.box(point.x,point.y-0.123,point.z,0.053,0.228,0.053,SOOT)
			extras.box(point.x,point.y-0.236,point.z,0.245,0.076,0.245,WIRE)
			bright.box(point.x,point.y-0.357,point.z,0.15,0.187,0.146,LEMON if i%2 else MILK)
		p = point

func span(a: Vector3, b: Vector3, depth: float, count: int, ink: Color, horizontal := false) -> void:
	var up := Vector3.BACK if horizontal else Vector3.UP
	var low := up*depth*0.5
	var size := minf(0.37, depth*0.112)
	paint.beam(a+low,b+low,size,size,ink)
	paint.beam(a-low,b-low,size,size,ink)
	var p := a
	for i in count:
		var q := a.lerp(b,float(i+1)/count)
		var m := (q+p)*0.5
		paint.beam(p-low,m+low,size*0.65,size*0.77,ink)
		paint.beam(m+low,q-low,size*0.65,size*0.77,ink)
		paint.beam(p-low,p+low,size*0.53,size*0.55,ink)
		extras.block(p-low,Vector3.ONE*size*1.48,PATINA)
		p = q
	paint.beam(b-low,b+low,size*0.53,size*0.55,ink)

func post(x: float, z: float, lo: float, hi: float, r: float, ink: Color, collar := BRASS) -> void:
	var at := Vector3(x,lo,z)
	var top := Vector3(x,hi,z)
	paint.tube(at,top,r,ink,10)
	for h in [lo+0.38,hi-0.51]:
		paint.tube(Vector3(x,h-0.181,z),Vector3(x,h+0.181,z),r*1.23,collar,10)
	paint.tube(top-Vector3.UP*0.051,top+Vector3.UP*0.231,r*1.09,SOOT,10)

func clockface(at: Vector3, radius_: float, heading := 0.0) -> void:
	var back := Vector3(sin(heading),0,cos(heading))
	var side := Vector3.UP.cross(back)
	var rim := at + back * 0.21
	paint.tube(at,rim,radius_*1.11,SOOT,24)
	paint.tube(rim,rim+back*0.069,radius_*1.04,BRASS,24)
	bright.tube(rim+back*0.071,rim+back*0.081,radius_*0.96,MILK,24)
	rim += back*0.096
	for j in 12:
		var ray := (side*sin(TAU*j/12.0)+Vector3.UP*cos(TAU*j/12.0))*radius_
		paint.beam(rim+ray*0.69,rim+ray*0.887,radius_*0.067,radius_*0.045,INK)
	paint.beam(rim,rim+(side*0.34+Vector3.UP*0.416)*radius_,0.102,0.13,DARK)
	paint.beam(rim,rim+(-side*0.697+Vector3.UP*0.088)*radius_,0.066,0.071,SOOT)
	paint.tube(rim,rim+back*0.099,radius_*0.094,POST,8)

func arch(at: Vector3, across: Vector3, r: float, thickness: float, height: float, count: int) -> void:
	# Splayed keystone with two courses. Open sky through the centre.
	var prev := at + across*r
	var out := across.cross(Vector3.UP)
	for i in range(1,count+1):
		var angle := PI*i/count
		var point := at + across*(r*cos(angle)) + Vector3.UP*(height*sin(angle))
		paint.beam(prev,point,thickness*1.22,thickness,SOOT)
		shell.beam(prev+out*0.18,point+out*0.18,thickness*1.28,thickness*0.79,MILK if i%2 else PORCELAIN)
		extras.beam(prev+out*0.31,point+out*0.31,thickness*1.49,thickness*0.29,ROSE)
		prev = point

func hanger(x: float, z: float, height: float, lit := true) -> void:
	var p := Vector3(x,height,z)
	paint.tube(p,p+Vector3.UP*0.51,0.079,SOOT,7)
	paint.tube(p-Vector3.UP*0.09,p+Vector3.UP*0.04,0.32,PETROL,12,0.074)
	paint.tube(p-Vector3.UP*0.34,p-Vector3.UP*0.316,0.156,SOOT,9)
	bright.tube(p-Vector3.UP*0.313,p-Vector3.UP*0.092,0.127,MILK if lit else RAINDROP,9)
	for i in 4:
		var side := Vector3(sin(PI*i*0.5),0,cos(PI*i*0.5))
		extras.beam(p+side*0.139-Vector3.UP*0.316,p+side*0.181-Vector3.UP*0.082,0.021,0.02,SOOT)

func rack(bank: int, z: float, width: float, rows: int) -> void:
	var x := 6.42*bank
	var count := int(round(width/0.55))
	oak.box(x,1.3,z,0.829,2.77,width+0.19,CHESTNUT)
	oak.box(x-bank*0.39,1.3,z,0.086,2.61,width,DARK)
	for i in rows+1:
		oak.box(x-bank*0.415,0.188+2.29*i/rows,z,0.163,0.053,width,BRASS)
	for j in count+1:
		var along := z-width*0.5+j*width/count
		oak.box(x-bank*0.42,1.331,along,0.161,2.312,0.045,CEDAR)
		if j == count:
			continue
		for i in rows:
			var y := 0.205+2.29*i/rows
			var index := (i*3+j*7+1)%11
			if index < 3:
				continue
			extras.box(x-bank*0.461,y+0.074,along+width/count*0.5,0.105,0.119+index*0.018,0.396,
				[STONE,STRAW,ROSE,ASH,PIPE,MILK][index%6])

func hall() -> void:
	# A lofty barrel-vaulted shed. The gate and service line face upstream.
	shell.box(0,-0.59,13,16.3,1.17,14.4,SLAB)
	tile.box(0,5.08,19.86,16,10.71,0.638,ROSE)
	glazing(Vector3(0,6.16,19.49),Vector3.FORWARD,10.1,3.98,9,PORCELAIN)
	for bank in BOTH:
		tile.box(7.49*bank,4.09,13.21,0.851,8.52,13.26,ROSE)
		paint.box(6.963*bank,1.82,13.22,0.23,3.74,13.17,PETROL)
		paint.box(6.871*bank,3.55,13.22,0.124,0.12,13.22,LEMON)
		rack(bank,13.26,4.88,6)
		rack(bank,17.92,2.6,4)
		paint.box(6.487*bank,3.044,13.23,0.121,0.48,4.83,SOOT)
		signboard(structure,Vector3(6.417*bank,3.039,13.23),"A – L     /     1934" if bank < 0 else "M – Ž     /     1934",0.278,MILK,-bank*PI*0.5)
		for j in 4:
			var z := 7.63+j*3.69
			post(bank*6.37,z,0,9.79,0.166,PETROL)
			glazing(Vector3(bank*7.018,6.023,z+0.928),Vector3.LEFT*bank,2.84,3.24,4,RAINDROP)
			paint.box(6.76*bank,4.016,z+0.918,0.562,0.139,3.111,BRASS)
			paint.beam(Vector3(bank*6.33,6.91,z),Vector3(bank*4.44,9.68,z),0.173,0.213,POST)
		hanger(bank*5.22,7.71,3.51)
		bulb(Vector3(bank*5.22,3.21,8.12),6.4,Color("ffc576"),1.93)
		paint.box(bank*5.65,5.74,6.68,0.91,11.86,0.71,SOOT)
		paint.box(bank*5.651,2.39,7.081,0.571,4.641,0.063,ROBIN)
		for j in 8:
			paint.block(Vector3(bank*5.651,0.51+j*0.53,7.127),Vector3(0.643,0.179,0.061),SOOT,Basis(Vector3.BACK,0.49*bank))
		shell.box(bank*6.916,6.099,6.723,1.65,12.79,0.961,PORCELAIN)
	for k in 5:
		var z := 6.53+k*3.427
		arch(Vector3(0,8.96,z),Vector3.RIGHT,7.269,0.348,3.48,12)
		span(Vector3(-7.3,9.841,z),Vector3(7.3,9.841,z),0.657,8,PETROL)
		paint.beam(Vector3(0,9.64,z),Vector3(0,12.36,z),0.096,0.102,POST)
		if k != 0:
			hanger(0,z,9.044)
	for bank in BOTH:
		paint.beam(Vector3(bank*7.52,8.63,13.21),Vector3(bank*0.86,12.7,13.21),13.58,0.274,SOOT)
		wire(Vector3(bank*4.84,8.76,6.44),Vector3(bank*4.84,8.76,19.49),1.456,0.031,true)
	paint.box(0,8.917,6.321,10.82,1.05,0.453,SOOT)
	paint.box(0,7.973,6.411,3.124,2.218,0.293,PETROL)
	clockface(Vector3(0,7.692,6.573),1.232)
	var panel := Batch.new()
	var brass := Batch.new()
	structure.add_child(door)
	door.name = "Mail gate"
	panel.box(0,5.52,6.123,10.742,11.14,0.317,PETROL)
	for i in 27:
		panel.box(0,0.302+i*0.41,6.303,10.681,0.043,0.071,DARK)
	for bank in BOTH:
		panel.box(4.348*bank,5.541,6.348,0.247,11.136,0.13,BRASS)
		panel.box(3.887*bank,5.542,6.344,0.062,11.132,0.097,BRASS)
		for j in 6:
			panel.tube(Vector3(4.351*bank,0.762+j*1.091,6.399),Vector3(4.351*bank,0.762+j*1.091,6.444),0.066,SOOT,6)
		signboard(door,Vector3(bank*2.636,1.881,6.391),"B" if bank<0 else "9",1.397,PORCELAIN)
		brass.box(bank*2.59,0.992,6.416,1.93,0.071,0.059,LEMON)
	panel.box(0,4.281,6.339,7.518,1.32,0.146,SOOT)
	signboard(door,Vector3(0,4.229,6.431),"P O Š T A     ·     1934",0.567,MILK)
	panel.build(door,steel,"Steel shutter")
	brass.build(door,glow,"Enamel markings",false)
	bulb(Vector3(0,3.39,8.73),7.8,Color("d7ede8"),2.16)
	bulb(Vector3(0,4.74,14.217),9.5,Color("ffb45b"),1.71)

func roofline(at: Vector3, width: float, length: float, high: float, ink: Color, chimney := true) -> void:
	var w := width*0.5
	var d := length*0.5
	tile.block(at-Vector3.UP*(high+0.433),Vector3(width,2.0*high+0.881,length),MILK.lerp(ROSE,0.19))
	for side in BOTH:
		var gable := at + Vector3.BACK*side*d
		shell.tri(gable-Vector3.RIGHT*w*side,gable+Vector3.RIGHT*w*side,gable+Vector3.UP*high,STONE)
		var eave := at+Vector3.RIGHT*side*(w+0.218)-Vector3.UP*0.16
		paint.beam(eave,at+Vector3.UP*(high+0.079),length+0.717,0.267,ink)
		paint.block(eave,Vector3(0.221,0.269,length+0.83),CHESTNUT)
		if side > 0:
			for i in 2:
				var p := gable+Vector3.RIGHT*(i*2-1)*width*0.167+Vector3.UP*high*0.271+Vector3.BACK*0.044
				paint.block(p,Vector3(width*0.119,high*0.327,0.11),DARK)
				bright.block(p+Vector3.BACK*0.07,Vector3(width*0.078,high*0.226,0.075),LEMON)
	paint.box(at.x,at.y+high+0.21,at.z,0.424,0.331,length+0.94,CHESTNUT)
	if chimney:
		var p := at + Vector3(width*0.227,high*0.73,-length*0.191)
		tile.block(p,Vector3(0.857,high+1.416,0.944),ROSE)
		paint.block(p+Vector3.UP*(high*0.5+0.694),Vector3(1.13,0.324,1.173),SLAB)

func belfry(at: Vector3, full := true) -> void:
	var stone := Color("e9cf9a")
	var copper := Color("306b70")
	shell.block(at+Vector3.UP*4.311, Vector3(5.576,14.4,5.576),stone)
	for i in 4:
		var angle := PI*i*0.5
		var forward := Vector3(sin(angle),0,cos(angle))
		var across := Vector3.UP.cross(forward)
		var p := at+forward*2.83
		if full or i == 0:
			clockface(p+Vector3.UP*9.39,1.337,angle)
		for s in BOTH:
			var step := p+across*s*2.44
			shell.block(step+Vector3.UP*4.41,Vector3(0.71,13.39,0.71),PORCELAIN)
			var window := p+across*s*0.886+Vector3.UP*5.829
			paint.block(window,Vector3(1.041,2.47,0.18),SOOT,Basis(Vector3.UP,angle))
			paint.block(window+forward*0.126,Vector3(0.183,2.51,0.112),PATINA,Basis(Vector3.UP,angle))
			for j in 3:
				bright.block(window+forward*0.135+Vector3.UP*(j-1)*0.685,Vector3(0.845,0.104,0.094),BRASS,Basis(Vector3.UP,angle))
	for y in [3.39,7.61,11.31]:
		shell.block(at+Vector3.UP*y,Vector3(6.068,0.41,6.065),STONE)
		paint.block(at+Vector3.UP*(y+0.217),Vector3(6.195,0.147,6.195),DARK)
	var lo := at+Vector3.UP*11.37
	var last := lo
	var r := 4.141
	for spec in [[0.59,3.54],[0.93,2.116],[1.523,1.563],[0.286,1.64],[1.303,1.618],[0.39,1.79],[1.02,1.19],[4.612,0.121]]:
		var end := last+Vector3.UP*float(spec[0])
		paint.tube(last,end,r,copper if spec[0] > 0.41 else SOOT,8,float(spec[1]))
		last = end
		r = float(spec[1])
	paint.tube(last,last+Vector3.UP*1.94,0.102,BRASS,8)
	paint.tube(last+Vector3(-0.664,1.305,0),last+Vector3(0.664,1.305,0),0.081,BRASS,8)

func village() -> void:
	# Two water levels and a deep central well. The original street dips out
	# of the lower pool and returns as the light on the upper shore.
	sunken.seed = 82724
	liquid.sheet(Vector3(0,LOWER,111.55),Vector3.RIGHT*201,Vector3.FORWARD*141.42,MILK)
	liquid.sheet(Vector3(0,DEEP,-43.32),Vector3.RIGHT*26,Vector3.FORWARD*14.19,MILK)
	for bank in BOTH:
		liquid.sheet(Vector3(111.74*bank,LOWER,-43.632),Vector3.RIGHT*90.91,Vector3.FORWARD*14.29,MILK)
		shell.box(20.418*bank,5.121,-43.618,3.361,35.446,28.59,SLAB)
		shell.box(bank*18.473,21.268,-43.618,0.727,2.671,28.769,DARK)
		shell.box(bank*18.323,-0.919,-43.618,0.952,3.141,28.369,SLAB)
		shell.box(bank*18.763,4.089,-28.837,6.412,34.019,1.182,SLAB)
		for i in 4:
			var z := -31.89-7.09*i
			shell.box(bank*18.372,5.049,z,1.041,34.511,1.793,ASH)
			paint.box(bank*17.784,10.331,z,0.196,23.901,0.913,PETROL)
			paint.box(bank*17.641,3.419,z,0.117,7.126,0.823,BRASS)
		for i in 9:
			var x := bank*sunken.randf_range(24.61,64.68)
			var z := 12.6 - i*6.37 + sunken.randf_range(-4.2,4.2)
			if bank < 0 and i in [3,4,5]:
				continue
			roofline(Vector3(x,LOWER+sunken.randf_range(-1.631,0.941),z),sunken.randf_range(4.44,8.84),
				sunken.randf_range(5.123,10.111),sunken.randf_range(1.817,3.089),[LIP,CEDAR,DARK][i%3],i%3!=0)
	shell.box(0,-7.59,-29.81,39.93,8.61,1.74,SLAB)
	paint.box(0,-3.47,-29.397,39.444,0.54,0.33,SOOT)
	belfry(Vector3(-29.2,-4.773,-12.371))
	roofline(Vector3(-31.582,0.428,-19.211),8.51,12.419,4.071,DARK,false)
	for i in 5:
		var x := -34.51+i*8.342
		post(x,20.44,LOWER-1.42,LOWER+5.33,0.138,CHESTNUT)
		if i<4:
			wire(Vector3(x,LOWER+5.026,20.44),Vector3(x+8.342,LOWER+5.026,20.44),1.241,0.041)
	liquid.sheet(Vector3(0,TOP,-165.643),Vector3.RIGHT*188,Vector3.FORWARD*107.67,MILK)
	shell.box(0,8.491,-58.753,187.31,46.13,1.757,SLAB)
	for bank in BOTH:
		for i in 3:
			var x := bank*(27.92+i*9.133)
			drops.sheet(Vector3(x,13.53,-57.648),Vector3.RIGHT*3.788,Vector3.UP*19.127,MILK)
			shell.box(x-bank*4.331,12.619,-57.435,1.499,40.434,3.691,STONE)
			paint.box(x,32.13,-57.91,7.891,1.877,1.631,DARK)
		for i in 7:
			var x := bank*(24.574+i*7.718)
			var z := -135.61 + sin(x*1.406)*12.28
			shell.box(x,31.866,z,9.43,3.76,33.487,SLAB)
			roofline(Vector3(x,38.081+cos(z)*1.391,z),6.973,8.41,3.439,[ROSE,DARK,CEDAR][i%3],true)
	belfry(Vector3(36.8,34.557,-122.17),false)
	var ridge := Node3D.new()
	ridge.name = "Shore"
	structure.add_child(ridge)
	ridge.position = Vector3(0,0,-38.9)
	ridge.scale = Vector3(1.317,1.382,1.278)
	Trail.new().run(ridge,0)

func gallery() -> void:
	# Ticket room on the western service ledge and an old cable railway.
	tile.box(-18.942,5.731,0,6.103,19.911,23.862,CEDAR)
	for i in 4:
		var z := 4.4-i*5.111
		glazing(Vector3(-15.829,10.104,z),Vector3.RIGHT,3.392,4.174,4,PORCELAIN)
		shell.box(-15.693,9.643,z-2.143,0.51,11.687,0.533,STONE)
		paint.box(-15.636,7.773,z,0.614,0.214,3.819,PETROL)
		hanger(-14.967,z,11.94,i%2==0)
	paint.box(-18.941,15.872,0,8.123,0.67,25.79,DARK)
	paint.box(-18.941,15.394,0,7.823,0.284,25.37,BRASS)
	signboard(structure,Vector3(-15.818,13.596,-2.671),"T R I E D I A R E Ň    /    02",0.814,MILK,PI*0.5)
	bulb(Vector3(-14.268,10.412,-1.23),5.429)
	for bank in BOTH:
		post(bank*18.45,-17.32,LOWER,25.992,0.653,PETROL)
		post(bank*18.45,-22.47,LOWER,25.992,0.681,PETROL)
		span(Vector3(18.45*bank,24.8,-17.32),Vector3(18.45*bank,24.8,-22.47),1.824,3,POST)
		for k in 5:
			var y := 0.192+k*4.966
			paint.beam(Vector3(18.45*bank,y,-17.32),Vector3(18.45*bank,y+4.966,-22.47),0.292,0.307,STEEL)
			paint.beam(Vector3(18.45*bank,y,-22.47),Vector3(18.45*bank,y+4.966,-17.32),0.292,0.307,STEEL)
	for z in [-21.667,-13.31]:
		span(Vector3(-18.361,23.962,z),Vector3(18.361,23.962,z),1.823,11,PETROL)
		paint.box(0,22.857,z,37.31,0.323,0.511,GOLD)
	wire(Vector3(-18.22,22.63,-13.313),Vector3(18.22,22.63,-13.313),2.535,0.051,true)
	span(Vector3(-18.31,10.661,-17.23),Vector3(18.31,10.661,-17.23),2.131,12,POST)
	paint.box(0,11.914,-17.23,36.98,0.372,0.971,STEEL)
	for i in 3:
		var slot: Vector3 = [Vector3(-6,15.58,-22.22), Vector3(0.9,17.45,-24.4), Vector3(9.63,15.21,-22.78)][i]
		paint.beam(slot+Vector3.FORWARD*0.351,Vector3(slot.x,22.71,-21.667),0.247,0.237,WIRE)
		paint.box(slot.x,slot.y+1.423,slot.z,1.658,0.763,0.317,SOOT)
		signboard(structure,slot+Vector3(0,1.383,0.174),"0"+str(i+1),0.468,MILK)
	# The two selectors travel on a common rack. They retract below the
	# departure deck when the cable is engaged, clear of the rider.
	structure.add_child(selectors)
	var rack := Batch.new()
	for bank in BOTH:
		var point := Plan.socket(bank)
		# Expose the whole hook ring above the foot of the porcelain switch.
		rack.block(point-Vector3.UP*1.233,Vector3(2.124,0.886,0.908),DARK)
		rack.block(point+Vector3(0,-0.801,0.441),Vector3(2.16,0.061,0.074),BRASS)
		for j in BOTH:
			var stud := point+Vector3(j*0.917,-1.207,0.453)
			rack.tube(stud,stud+Vector3.BACK*0.037,0.086,BRASS,8)
			for k in 6:
				rack.block(point+Vector3(j*1.132,-0.336+k*0.222,-0.118),Vector3(0.165,0.049,0.133),MILK if k%2 else LEMON)
		rack.block(point+Vector3(0,0.529,-0.372),Vector3(2.952,3.324,0.43),PETROL)
		rack.block(point+Vector3(0,1.622,-0.117),Vector3(2.777,0.794,0.19),MILK)
		signboard(selectors,point+Vector3(0,1.609,0.013),"LISTY" if bank<0 else "ZVON",0.511,DARK)
		for i in BOTH:
			var pin := Vector3(point.x+i*1.322,16.75,point.z+0.284)
			rack.tube(pin,pin+Vector3.UP*3.30,0.073,BRASS,8)
		signboard(selectors,point+Vector3(0, -1.196, 0.467),"A   1" if bank<0 else "B   2",0.258,MILK)
		# Dual colour porcelain cable trays return to the corresponding hull.
		var plug := point+Vector3(0,0.614,-0.38)
		paint.tube(plug-Vector3.UP*2.21,plug,0.079,SOOT,8)
		wire(plug,Vector3(8.0*bank,22.245,-37.666),1.061,0.072)
	rack.build(selectors,steel,"Transfer rack")
	bulb(Vector3(1.612,19.393,-30.364),8.73,Color("ffe2b3"),1.819)

func gantry() -> void:
	# Two main hydraulic cylinders, graduated scales and crosshead galleries.
	for bank in BOTH:
		var x := 16.394*bank
		for z in [-38.23,-55.33]:
			post(x,z,DEEP-0.8,43.32,0.636,PETROL,LEMON)
			post(x+bank*1.092,z,DEEP-0.8,42.85,0.391,STEEL,BRASS)
			for j in 7:
				var y := 2.533+j*5.741
				paint.box(x+0.486*bank,y,z,2.117,0.48,1.71,ROSE)
				for k in 5:
					extras.box(x-0.631*bank,y+k*0.953,z+0.1,0.208,0.092,0.689 if k else 1.174,MILK)
		span(Vector3(x,39.885,-38.23),Vector3(x,39.885,-55.33),2.638,6,POST)
		for j in 5:
			var z := -40.08-j*3.13
			paint.box(x,33.675,z,0.928,0.346,2.72,POST)
		for z in [-60.53,-84.35,-97.53]:
			var p := Vector3(bank*19.312,31.414,z)
			shell.block(p+Vector3.UP*2.886,Vector3(4.278,9.948,5.206),STONE)
			tile.block(p+Vector3.UP*10.549,Vector3(3.637,17.245,4.474),ROSE)
			shell.block(p+Vector3.UP*19.32,Vector3(4.428,0.742,5.291),MILK)
			paint.block(p+Vector3.UP*19.961,Vector3(4.312,0.651,5.327),DARK)
			for j in 3:
				glazing(p+Vector3(-1.875*bank,6.17+j*4.116,0),-bank*Vector3.RIGHT,3.682,2.524,4,MILK)
				paint.block(p+Vector3(-2.083*bank,4.754+j*4.116,0),Vector3(0.612,0.218,4.359),BRASS)
			for i in BOTH:
				shell.block(p+Vector3(-1.856*bank,12.328,i*2.184),Vector3(0.621,13.844,0.481),ASH)
			paint.block(p+Vector3(0,20.44,0),Vector3(2.57,0.136,3.416),DARK)
			post(p.x,p.z,51.439,53.561,0.138,DARK)
			bright.box(p.x,53.532,p.z,0.369,0.381,0.369,ROBIN)
		tile.box(20.971*bank,32.966,-78.84,3.72,5.94,40.174,ROSE)
		paint.box(20.971*bank,35.994,-78.84,4.359,0.59,40.417,PETROL)
		safety(Vector3(19.231*bank,36.211,-61.04),Vector3(19.231*bank,36.211,-97.21),PORCELAIN)
		span(Vector3(18.574*bank,54.742,-61.332),Vector3(18.574*bank,54.742,-98.51),2.276,12,POST)
		paint.box(18.574*bank,53.459,-79.27,0.547,0.376,37.318,SOOT)
		wire(Vector3(17.351*bank,47.41,-60.46),Vector3(17.351*bank,47.41,-83.64),1.812,0.056,true)
		wire(Vector3(17.351*bank,50.31,-61.19),Vector3(17.351*bank,50.88,-83.64),1.256,0.051)
	for z in [-38.31,-55.38]:
		span(Vector3(-16.39,42.9,z),Vector3(16.39,42.9,z),2.21,12,DARK)
		safety(Vector3(-16.39,44.08,z),Vector3(16.39,44.08,z),BRASS)
		for j in range(-2,3):
			post(j*7.31,z,43.609,46.84,0.097,SOOT)
			hanger(j*7.31,z,41.198)
			if j < 2:
				wire(Vector3(j*7.31,46.69,z),Vector3((j+1)*7.31,46.69,z),0.491)
	# Support the stationary service brake housings visibly on their own rail.
	for bank in BOTH:
		for i in 3:
			var p := Vector3(bank*(10.97 if i!=1 else 5.51),[14.93,23.88,32.2][i],-57.849)
			paint.box(p.x,p.y+1.489,p.z,1.734,0.812,0.308,DARK)
			signboard(structure,p+Vector3(0,1.478,0.207),"0"+str(i+1),0.456,MILK)
			paint.box(p.x,p.y,p.z-0.12,2.41,2.22,0.437,GOLD)
			paint.beam(p-Vector3.UP*0.671,Vector3(p.x,28.638,p.z-0.906),0.372,0.366,SOOT)
	for z in [-64.91,-74.89,-87.88,-97.693]:
		span(Vector3(-18.632,55.788,z),Vector3(18.632,55.788,z),2.924,13,PETROL)
		paint.box(0,54.183,z,37.729,0.336,0.812,BRASS)
		if z < -75:
			safety(Vector3(-18.63,57.288,z),Vector3(18.63,57.288,z),GOLD)
			for x in [-15.31,-7.12,7.12,15.31]:
				hanger(x,z,53.736)
	for bank in BOTH:
		paint.box(4.976*bank,55.481,-79.3,0.346,0.219,18.328,POST)
	# Twin locks open as a single lifting steel gate.
	pool_gate = Node3D.new()
	pool_gate.position = Vector3(0,TOP,-101.441)
	structure.add_child(pool_gate)
	var panels := Batch.new()
	var doors := Batch.new()
	for bank in BOTH:
		panels.box(8.86*bank,6.317,0,17.583,13.983,0.901,PETROL)
		panels.box(bank*0.344,6.317,0.644,0.636,13.963,0.412,RAINDROP)
		for k in 5:
			panels.box((2.02+3.379*k)*bank,6.317,0.591,0.531,13.928,0.443,DARK)
		for k in 3:
			var y := k*4.367
			panels.box(8.941*bank,y,0.641,17.644,0.421,0.566,STEEL)
			panels.beam(Vector3(1.3*bank,y,0.689),Vector3(8.5*bank,y+4.32,0.689),0.331,0.329,STEEL)
			panels.beam(Vector3(8.5*bank,y+4.32,0.689),Vector3(16.43*bank,y,0.689),0.331,0.329,STEEL)
		doors.box(8.941*bank,12.97,0.749,17.529,0.42,0.434,LEMON)
		signboard(pool_gate,Vector3(8.64*bank,6.319,1.222),"01" if bank<0 else "02",3.314,MILK)
	panels.build(pool_gate,steel,"Head gates")
	doors.build(pool_gate,glow,"Safe edge",false)
	arch(Vector3(0,42.31,-102.3),Vector3.RIGHT,19.282,2.083,10.521,24)
	clockface(Vector3(0,51.962,-99.942),1.997)
	wire(Vector3(-18.01,50.49,-97.62),Vector3(18.01,50.49,-97.62),2.593,0.054,true)
	bulb(Vector3(-12.72,45.732,-84.565),12.07,Color("ffbb6e"),1.994)
	bulb(Vector3(12.782,45.732,-84.565),12.07,Color("68ccd6"),1.863)
