extends "res://rig.gd"
## Articulation of the postal workshop collection. Blender +Y becomes -Z.

const P := preload("res://post_runner.gd")
var touch_safe := false

func machine(m: Patrol.Machine) -> void:
	if m.role != Patrol.Machine.SHIELD:
		super(m)
		root.rotation.x = -m.slope
		root.rotation.z = clampf(-m.velocity.x * 0.04, -0.216, 0.216)
		return
	root.position = m.pos
	root.rotation = Vector3(-m.slope, atan2(m.facing.x, m.facing.z), clampf(-m.velocity.x * 0.038,-0.174,0.174))
	for i in 2:
		var s := 2.0 * i - 1
		var point := "Shell" + str(i)
		pieces[point].rotation.y = -s * smoothstep(0,0.33,m.open) * 1.53
		pieces["Rotor"+str(i)].rotation.y = m.turn * s * 5.84
	shell.set_shader_parameter("struck",clampf(m.hurt*7,0,1))
	shell.set_shader_parameter("active",smoothstep(0,0.34,m.open))
	lens.set_shader_parameter("charge",1.0 if m.wind > 0 else 0.0)

func fittings() -> void:
	if root.has_node("Cable return"):
		return
	# Frame-local geometry has an uncompressed scale. LED logic can read its
	# exact machining coordinates on the Windows and WebGL import presets.
	var plate := preload("res://batch.gd").new()
	var brass := Color("ce9b58").srgb_to_linear()
	var enamel := Color("143942").srgb_to_linear()
	var glass := Color("2bf7dc").srgb_to_linear()
	var centre := Vector3(0,-0.117,-0.291)
	plate.block(centre+Vector3.BACK*0.002,Vector3(0.13,0.035,0.007),brass)
	plate.block(centre+Vector3.BACK*0.006,Vector3(0.121,0.029,0.004),enamel)
	for i in 5:
		var step := Vector3((i-2)*0.023,0,0.009)
		plate.block(centre+step,Vector3(0.017,0.018,0.0042),glass)
	for s: int in [-1,1]:
		var pin := centre+Vector3.RIGHT*s*0.071
		plate.tube(pin,pin+Vector3.BACK*0.008,0.0058,brass,8)
		plate.block(pin+Vector3.BACK*0.008,Vector3(0.006,0.0015,0.002),enamel)
	var window := plate.build(root,shell,"Cable return",false)
	window.extra_cull_margin = 1.9

func gun(p: P, t: float, aspect: float) -> void:
	var moving := 0.0 if p.reduced else 1.0
	var fire := minf(1, p.trigger / 0.164)
	var vent := sin(p.hot / Patrol.VENT * PI)
	var charge := minf(1, p.shield_time * 7.6) if p.guard else 0.0
	var draw := smoothstep(0,0.34,p.tug)
	var slide := smoothstep(0,0.32,p.travel_time)
	var rise := sin(t*1.82)*0.0026 + cos(p.gait*2.0) * p.sway * 0.0061
	var weave := sin(p.gait) * p.sway * 0.0091 + p.lean * 0.005
	var dip := p.landing * 0.078 + clampf(-p.velocity.y * 0.002,-0.021,0.017)
	var kick := fire * fire * 0.039 + draw * 0.038
	var fraction := smoothstep(0.41,1.58,aspect)
	# Keep the gauge between the reticle and the right-hand controls
	# while the layout passes through a square or a narrow landscape.
	var lane := smoothstep(0.85,2.14,aspect) if touch_safe else fraction
	var square := smoothstep(0.74,0.928,aspect)*(1.0-smoothstep(1.0,1.27,aspect))
	var x := lerpf(0.046,0.293,lane) - (0.023*square if touch_safe else 0.0)
	var seat := 0.024*lane
	root.position = Vector3(x - charge*0.028 + weave*moving,
		lerpf(-0.243,-0.221,fraction)+seat+(rise-dip-0.01*slide)*moving,lerpf(-0.259,-0.203,fraction)+kick*moving)
	root.rotation = Vector3(0.01+moving*(kick*0.89+0.067*vent),
		0.036 + (0.008*p.lean + vent*0.11)*moving,(weave*1.68-0.186*vent+0.046*draw)*moving)
	pieces.Temperature.rotation.z = deg_to_rad(125.0-p.heat*2.5)
	pieces.Capstan.rotation.x = moving * ((p.travel_time+p.tug)*22.5 + fire*0.56)
	pieces.Ram.position = origins.Ram + Vector3.BACK * (fire*0.037+vent*0.039)
	for i in 2:
		var s := i*2 - 1
		pieces["Barb"+str(i)].rotation.y = -s * (charge*0.71+draw*0.41+slide*0.31)
	shell.set_shader_parameter("heat",p.heat/100.0)
	shell.set_shader_parameter("return_power",charge)
	shell.set_shader_parameter("spark",fire)
	shell.set_shader_parameter("snug",lerpf(0.683,1.0,fraction))
	shell.set_shader_parameter("spool",true)
	shell.set_shader_parameter("line_status",maxf(p.spool,p.travel_time))

func gate(p: P, t: float) -> void:
	var can_pull := p.iris == 0
	var exposed: bool = p.yard == P.EYELET and (p.overload_time>0 or p.rotor[0]+p.rotor[1] == 0 or can_pull)
	var aperture := 1.0 if exposed else 0.184 + (0.235 if p.charge > 0 else 0.077*sin(t*1.17))
	var rot := 0.31 if not exposed else 1.31
	pieces.Governor.rotation.z = p.tick_time*rot + 2.3*smoothstep(0,1.67,p.ending_time)
	for i in 2:
		var sign_ := i*2 - 1
		var tag := "Lid"+str(i)
		pieces[tag].position = origins[tag] + Vector3.RIGHT * sign_ * aperture*1.528
	lens.set_shader_parameter("charge",float(p.charge > 0 or exposed))
	shell.set_shader_parameter("active",float(can_pull))

func grip(p: P, i: int, t: float) -> void:
	var clear: bool = p.cuffs[i] == 0 if p.yard == P.TALONS else p.rotor[i] == 0
	var moved: bool = p.open[i] > 0 if p.yard == P.TALONS else p.counter[i] or p.yard == P.EYELET
	var unlocked := 1.0 if moved or clear else 0.0
	var tension := 0.407 + 0.165*sin(t*1.91)
	if p.muzzle == i and p.charge > 0:
		tension = 0.24
	for j in 2:
		var s := j*2 - 1
		pieces["Pincer"+str(j)].rotation.z = s * (0.93 if clear else tension+unlocked*0.231)
		var shield := "Shield"+str(j)
		pieces[shield].rotation.y = -s * 1.37*unlocked
		pieces[shield].position = origins[shield] + Vector3.RIGHT*s*unlocked*0.45
	pieces.Traction.rotation.z = (t + p.charge*3.0) * (1 if i else -1) if not clear else 0
	lens.set_shader_parameter("charge",float((p.muzzle==i and p.charge>0) or moved))
	shell.set_shader_parameter("active",float(clear))
	shell.set_shader_parameter("struck",minf(1.0,p.hit_time*6.37) if moved else 0.0)

func wave(t: float, show: float) -> void:
	pieces.Face.rotation = Vector3(0.047*sin(t*2.61),0.29*sin(t*1.04),0.031*cos(t*2.84))
	pieces.Sleeve1.rotation.z = show * (2.18+0.209*sin(t*5.01))
	pieces.Sleeve0.rotation.x = 0.149 + 0.057*sin(t*2.41)

func toll(t: float, motion: float) -> void:
	pieces.Belfry.rotation.x = 0.71*motion*sin(t*3.32)
	pieces.Tongue.rotation.x = 0.29*motion*sin(t*3.32-1.11)
