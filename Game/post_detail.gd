extends "res://post_site.gd"
## Mechanical scale plates, stoplog channels and town facades. Their colour
## families separate the climb, open water and old workshop at a glance.

func lock_wall() -> void:
	# Two sluices flank the closed headgate. Their spill fans expose
	# the vertical scale before the rider commits to either caisson.
	paint.box(0,8.52,-57.91,31.43,44.621,0.426,PETROL)
	paint.box(0,28.456,-57.571,36.093,5.313,0.536,SOOT)
	tile.box(0,30.551,-57.312,31.18,1.363,0.38,ROSE)
	tile.box(0,31.422,-57.312,22.69,0.976,0.38,ROSE)
	paint.box(0,31.853,-57.237,22.723,0.286,0.657,BRASS)
	paint.box(0,25.79,-57.418,33.783,0.467,0.316,LEMON)
	paint.box(0,29.692,-57.398,34.106,0.449,0.433,STEEL)
	paint.box(0,15.891,-57.564,4.311,31.317,0.55,DARK)
	for j in 17:
		var y := 0.271+1.436*j
		paint.box(0,y,-57.538,25.414,0.106,0.263,DARK)
		paint.box(0,y+0.086,-57.37,25.441,0.047,0.136,RAINDROP)
	for bank in BOTH:
		var x := 8.034*bank
		var point := Vector3(x,27.846,-57.199)
		paint.block(point,Vector3(10.667,3.669,0.323),MILK)
		paint.block(point+Vector3.BACK*0.239,Vector3(10.367,3.358,0.191),POST if bank < 0 else PETROL)
		signboard(structure,point+Vector3.BACK*0.369,"01   ·   A" if bank < 0 else "02   ·   B",1.839,MILK)
		for s in BOTH:
			var u := x+s*4.183
			paint.box(u,10.775,-57.386,0.631,30.053,0.336,SOOT)
			paint.box(u,11.353,-57.149,0.29,30.147,0.172,BRASS)
			for k in 6:
				var y := -1.019+k*4.719
				paint.box(u,y,-56.983,0.981,0.433,0.47,STEEL)
				extras.box(u,y,-56.706,0.478,0.256,0.166,GOLD)
			var rail := x+s*3.35
			for i in 12:
				var y := 3.409+i*1.918
				extras.box(rail,y,-57.366,0.217,0.083,0.111,BRASS)
			for i in 5:
				var y := i*4.91
				paint.beam(Vector3(x+s*3.611,y,-57.454),Vector3(x,y+3.271,-57.454),0.326,0.29,STEEL)
				paint.beam(Vector3(x+s*3.448,y,-57.329),Vector3(x,y+3.218,-57.329),0.069,0.113,RAINDROP)
		for z in [-39.76,-46.93,-54.11]:
			var face := Vector3(-bank,0,0)
			var edge := Vector3(17.822*bank,8.67,z)
			tile.block(edge,Vector3(1.191,24.872,6.136),ROSE)
			var bay := edge+face*0.715
			paint.block(bay,Vector3(0.344,23.338,4.797),DARK)
			for j in 4:
				var y := -1.319+j*5.846
				glazing(Vector3(16.776*bank,y,z),face,3.744,3.631,4,RAINDROP)
				paint.box(16.683*bank,y-2.099,z,0.593,0.23,4.443,BRASS)
				for s in BOTH:
					extras.box(16.615*bank,y,z+1.898*s,0.188,4.216,0.283,SOOT)
			wire(Vector3(16.628*bank,19.574,z-2.927),Vector3(16.628*bank,19.574,z+2.927),0.639,0.037,true)
		var chute := 14.326*bank
		paint.box(chute,17.886,-57.151,3.346,13.417,1.093,SOOT)
		paint.box(chute,23.186,-56.474,3.833,2.184,0.493,PETROL)
		paint.box(chute,22.079,-56.25,3.929,0.281,0.671,BRASS)
		for k in 5:
			paint.box(chute+0.604*(k-2),23.161,-56.127,0.283,1.634,0.298,STEEL)
		drops.sheet(Vector3(chute,5.117,-56.316),Vector3.RIGHT*1.654,Vector3.UP*16.589,MILK)
		for h in [10.175,20.051]:
			hanger(chute-1.153*bank,-55.891,h)
		bulb(Vector3(chute-1.879*bank,16.086,-55.931),8.8,Color("48c3c0"),2.491)
		bulb(Vector3(7.573*bank,26.421,-54.093),10.132,Color("ffb865"),2.218)
	# Pump house, sight gauge and two enamel level lines.
	paint.box(0,12.941,-57.241,3.924,26.262,0.91,SOOT)
	for s in BOTH:
		post(1.614*s,-56.487,-1.34,30.488,0.217,POST,BRASS)
		for k in 5:
			var y := k*5.456
			paint.box(s*1.618,y,-56.433,0.657,0.421,0.531,STEEL)
	for j in 26:
		bright.box(0.189,j+0.438,-56.646,1.349 if j%5==0 else 0.568,0.104,0.172,MILK if j%5==0 else BRASS)
		if j%5==0:
			signboard(structure,Vector3(-0.664,j+0.747,-56.474),str(j),0.526,PAPER)
	clockface(Vector3(0,28.061,-56.286),1.661)

func district() -> void:
	# Service annexe, roofs and narrow windows on the upper shore.
	for bank in BOTH:
		for i in 7:
			var x := bank*(24.574+i*7.718)
			var z := -135.61 + sin(x*1.406)*12.28
			var h := 38.081+cos(z)*1.391
			var skin: Color = [MILK,RAINDROP,Color("dc985a"),ASH][i%4]
			shell.box(x,(h+33.514)*0.5,z,7.004,h-33.51,8.456,skin)
			shell.box(x,33.593,z,7.067,0.376,8.522,SLAB)
			oak.box(x,h-0.033,z,7.242,0.231,8.928,CHESTNUT)
			var y := (h+33.51)*0.5
			for j in 3:
				var shade := MIST if (j+i)%2 else GOLD
				front_window(Vector3(x+2.201*(j-1),y,z+4.249),0,shade)
				front_window(Vector3(x-3.539*bank,y,z+2.624*(j-1)),-bank*PI*0.5,shade)
			oak.box(x,32.47,z+16.765,9.457,0.309,0.226,CHESTNUT)
			paint.box(x,33.786,z+16.641,9.731,0.226,0.664,DARK)
			for j in BOTH:
				var root := Vector3(x+j*3.75,30.814,z+16.758)
				paint.tube(root,root+Vector3.UP*3.931,0.214,CHESTNUT,8)
				paint.tube(root+Vector3.UP*3.84,root+Vector3.UP*4.063,0.242,PAPER,8)
			var jetty := Vector3(x-bank*3.251,34.241,z+13.814)
			hanger(jetty.x,jetty.z,36.07)
			post(jetty.x,jetty.z+0.322,33.748,36.483,0.073,SOOT)
			paint.beam(jetty+Vector3(0,2.16,-0.27),jetty+Vector3(0,2.16,0.48),0.093,0.084,SOOT)
			if i==0:
				shell.box(x-bank*4.699,31.921,z,0.211,3.722,33.574,ROSE)
				for j in 9:
					paint.box(x-bank*4.825,32.918,z-14.576+j*3.68,0.217,2.02,0.491,DARK)
		var shore := 19.482*bank
		for i in 5:
			var z := -106.244-7.893*i
			post(shore,z,30.491,34.628,0.207,CHESTNUT)
			bright.box(shore,34.73,z,0.459,0.275,0.434,MILK)
			if i < 4:
				wire(Vector3(shore,34.319,z),Vector3(shore,34.319,z-7.893),0.831,0.051)
		for s in BOTH:
			# Signal heads above the final sluice.
			var at := Vector3(16.889*bank,39.438,-91.29+s*4.364)
			paint.block(at,Vector3(1.117,2.618,0.811),SOOT)
			for i in [0,1]:
				var middle := at+Vector3(0,1.079*i-0.49,0.413)
				paint.tube(middle,middle+Vector3.BACK*0.163,0.442,BRASS,16)
				bright.tube(middle+Vector3.BACK*0.166,middle+Vector3.BACK*0.328,0.316,MIST if i else POST,12)
			paint.beam(at,at+Vector3(bank*2.424,0,0),0.36,0.352,DARK)
	var rock := ShaderMaterial.new()
	rock.shader = preload("res://shaders/gorge.gdshader")
	rock.set_shader_parameter("field", Weather.grain())
	rock.set_shader_parameter("spruce",true)
	var grove := Trail.new()
	grove.rng.seed = 18791
	for bank in BOTH:
		for k in 96:
			var where := Vector3(bank*(21.6+sunken.randf_range(0.0,66.4)),31.436,sunken.randf_range(-164.0,-144.0))
			grove.fir(where,sunken.randf_range(8.36,21.34),Trail.LEAVES[k%5])
	grove.branches.build(structure,rock,"Shore pines",false)

func front_window(point: Vector3, heading: float, shade: Color) -> void:
	var rot := Basis(Vector3.UP,heading)
	var front := rot.z
	paint.block(point,Vector3(1.253,1.889,0.18),SOOT,rot)
	paint.block(point-Vector3.UP*0.933,Vector3(1.415,0.213,0.291),MILK,rot)
	paint.block(point+Vector3.UP*0.917,Vector3(1.417,0.213,0.279),MILK,rot)
	for s in BOTH:
		for j in BOTH:
			bright.block(point+front*0.127+rot.x*0.257*s+rot.y*0.406*j,Vector3(0.409,0.697,0.153),shade,rot)

func access() -> void:
	# Both caissons run between guides at the same end of the well.
	# Two rows of lamps at the active platform edges keep the drop legible.
	for bank in BOTH:
		var edge := Vector3(16.96*bank,32.664,-68.529)
		for k in 7:
			paint.block(edge-Vector3.BACK*1.725*k,Vector3(0.417,3.716,0.374),DARK)
			bright.block(edge-Vector3.BACK*1.725*k+Vector3.UP*1.774,Vector3(0.477,0.334,0.411),LEMON)
		for k in 4:
			var z := -63.783-8.498*k
			var p := Vector3(bank*18.228,36.297,z)
			glazing(p,-bank*Vector3.RIGHT,7.988,3.17,6,MILK)
			paint.box(p.x,38.053,z,1.587,0.464,8.348,PETROL)
			shell.box(p.x,33.313,z,1.353,2.50,8.556,SLAB)
		paint.box(bank*18.759,38.946,-77.389,1.326,2.012,32.372,PETROL)
		for i in 4:
			hanger(bank*17.264,-65.837-i*8.351,38.614)
		span(Vector3(16.89*bank,31.423,-32.384),Vector3(16.89*bank,31.423,-58.163),1.711,8,POST)
		for z in [-56.68,-49.159,-40.541]:
			paint.beam(Vector3(17.546*bank,22.51,z),Vector3(16.89*bank,31.849,z),0.461,0.463,PETROL)
			paint.box(bank*17.116,23.219,z,1.738,0.371,0.823,BRASS)
		for z in [-88.363,-77.32,-65.663]:
			var at := Vector3(16.76*bank,47.48,z)
			paint.beam(at,at+Vector3.RIGHT*bank*2.738,0.274,0.236,DARK)
			hanger(at.x,at.z,47.051)
	wire(Vector3(-16.55,39.932,-57.482),Vector3(16.55,39.932,-57.482),2.879,0.046,true)
	for j in 3:
		var q := Vector3(-4.042+j*4.57,15.468,-30.75)
		paint.box(q.x,q.y,q.z,4.73,2.46,7.949,DARK)
		paint.box(q.x,q.y,q.z+4.063,4.369,2.39,0.43,PETROL)
		paint.box(q.x,q.y,q.z+4.312,3.819,1.822,0.169,MILK)
		for k in 3:
			paint.block(q+Vector3(-1.215+1.23*k,0,4.428),Vector3(0.397,1.981,0.075),POST,Basis(Vector3.BACK,0.482))

func static_site(parent: Node3D) -> void:
	structure = parent
	make_skin()
	hall()
	village()
	gallery()
	gantry()
	lock_wall()
	district()
	access()
	finish(parent,paint,steel,"Structural steel")
	finish(parent,shell,lime,"Stonework")
	finish(parent,oak,wood,"Sorting wall")
	finish(parent,tile,brick,"Bonded brick")
	finish(parent,liquid,pool,"Pools",false)
	finish(parent,drops,cascade,"Overflows",false)
	finish(parent,bright,glow,"Lamps",false)
	finish(parent,etch,glow,"Signs",false)
	extra_mesh = finish(parent,extras,steel,"Service details",false)
