extends "res://engrave.gd"
## Field instruments. The thermal readout is projected from the real
## induction head using its fixed lens. The reserve manometer stays level.

const GRAPHITE := Color("151a19")
const RUBBER := Color("252a26")
const BEZEL := Color("6c7067")
const SILVER := Color("c9c4a8")
const ECRU := Color("ece6c6")
const RED_LEAD := Color("b02e1e")
const OXIDE := Color("415849")
const LIME := Color("ddffac")
const SEA := Color("48d5b6")
const AMBER := Color("ffc44c")
const HOT := Color("ff753c")

var gun: Node3D
var compact := false
var display_heat := false

func fixing(at: Vector2, r: float, turn: float) -> void:
	dot(at+Vector2(0,0.65),r+1.35,Color("080b0abe"))
	dot(at,r,SILVER)
	arc(at,r*0.83,0.1,3.54,BEZEL,r*0.39)
	var side := Vector2.from_angle(turn)*r*0.81
	line(at-side,at+side,GRAPHITE,r*0.43)

func bezel(at: Vector2, r: float, face: Color) -> void:
	dot(at+Vector2(0,1.58),r+1.6,Color("0c120dce"))
	dot(at,r+0.74,GRAPHITE)
	dot(at,r,BEZEL)
	arc(at,r*0.964,3.13,5.41,SILVER,r*0.056)
	arc(at,r*0.908,0.49,2.4,Color("b1a280"),r*0.032)
	ring(at,r*0.92,RUBBER,r*0.037)
	dot(at,r*0.87,GRAPHITE)
	dot(at,r*0.78,face)
	arc(at,r*0.751,2.56,6.21,Color("17251f39"),r*0.067)

func pointer_needle(at: Vector2, r: float, turn: float, paint: Color) -> void:
	var direction := Vector2.from_angle(turn)
	var width := direction.orthogonal()*r*0.057
	var tip := at+direction*r
	var back := at-direction*r*0.23
	var shift := Vector2(1.0,1.5)
	poly([tip+shift,back-width+shift,back+width+shift],Color("00000055"))
	poly([tip,back-width,back+width],paint)
	dot(at,r*0.153,GRAPHITE)
	dot(at,r*0.085,SILVER)

func identity_manometer(at: Vector2, r: float) -> void:
	var k := r/61.0
	var low := p.armour <= 35.0
	var start := 3.319
	var sweep := TAU + PI - 2*start
	var ratio := clampf(p.armour*0.01,0.0,1.0)
	var wrist := at + Vector2(83,20)*k
	var line_ink := RED_LEAD if low else GRAPHITE
	# Knurled split housing and braided hose.
	var foot := at+Vector2.DOWN*r*0.91
	stroke([foot,foot+Vector2(0.0,r*0.41),foot+Vector2.RIGHT*r*0.48+Vector2.DOWN*r*0.88],RUBBER,18*k)
	for i in 4:
		block(foot.x-12*k,foot.y+k*i*4.8,24*k,3.6*k,BEZEL if i%2 else SILVER)
	line(at,wrist,RUBBER,r*0.7)
	line(at,wrist,BEZEL,r*0.44)
	line(at,wrist,GRAPHITE,r*0.31)
	bezel(at,r,ECRU)
	arc(at,r*0.731,start,start+sweep*0.35,RED_LEAD,4.4*k)
	arc(at,r*0.732,start+sweep*0.35,start+sweep,GRAPHITE,1.37*k)
	for i in 21:
		var step := Vector2.from_angle(start+sweep*i*0.05)
		line(at+step*r*(0.555 if i%5==0 else 0.632),at+step*r*0.707,RED_LEAD if i<7 else GRAPHITE,2.08*k if i%5==0 else 1.06*k)
	for i in 3:
		var step := Vector2.from_angle(start+sweep*i*0.5)
		dot(at+step*r*0.48,r*0.023,RED_LEAD if i==0 else GRAPHITE)
	var number := str(ceili(p.armour))
	write(at.x+3*k,at.y+31*k,number,25.1*k,line_ink,HEAVY,CENTRE,41*k)
	symbol("armour",at+Vector2(-20.2,23.7)*k,4.9*k,RED_LEAD)
	pointer_needle(at,r*0.652,start+sweep*ratio,line_ink)
	for i in 2:
		var side := i*2.0-1.0
		fixing(at+Vector2(0.47*side,0.684)*r,2.49*k,-0.6+1.08*i)
	arc(at,r*0.628,3.91,5.82,Color("fffff526"),7*k)
	var dial := r*0.535
	var exists := p.lock<=0
	bezel(wrist,dial,RUBBER)
	arc(wrist,dial*0.667,2.09,TAU+1.05,Color("826552"),3.73*k)
	arc(wrist,dial*0.667,2.09,2.09+p.strength*0.0524,SEA if exists else AMBER,3.73*k)
	symbol("guard",wrist-Vector2.DOWN*8.6*k,6.3*k,SILVER)
	write(wrist.x,wrist.y+12.6*k,str(ceili(p.strength)),17*k,WHITE,MONO,CENTRE,39*k)
	var spark := at+Vector2(69,-27)*k
	var ready := p.rest<=0.0
	bezel(spark,15.4*k,LIME if ready else GRAPHITE)
	symbol("dash",spark,7.2*k,GRAPHITE if ready else SILVER)
	if not ready:
		arc(spark,12.7*k,-PI*0.5,TAU*(1.0-p.rest/Patrol.RECHARGE)-PI*0.5,AMBER,2.6*k)

func project_bore(local: Vector3) -> Vector2:
	# Projection matches induktor.gdshader, not the user-selected world FOV.
	var point := gun.transform * local
	var snug := lerpf(0.85,1.0,smoothstep(0.39,1.44,w/h))
	return Vector2(w,h)*0.5 + Vector2(point.x,-point.y)*0.73*h*snug/maxf(0.04,-point.z)

func bore_gauge() -> bool:
	if not gun or not gun.visible:
		return false
	var dial := Vector3(0,-0.012,-0.284)
	var at := project_bore(dial)
	var rim := project_bore(dial+Vector3.RIGHT*0.064)
	var scale := at.distance_to(rim)/64.0
	var cover := Rect2(at-Vector2(42,53)*scale,Vector2(84,101)*scale)
	if not Rect2(6,6,w-12,h-12).encloses(cover) or 19.0*scale*unit<12.5:
		return false
	if helm.touch or narrow:
		return false
	var heat := AMBER if p.heat>70 or p.hot>0 else LIME
	var digits := str(ceili(p.heat))+"%"
	var number := project_bore(dial+Vector3.DOWN*0.037)
	write(number.x,number.y+5.2*scale,digits,16.3*scale,heat,MONO,CENTRE,57*scale,2)
	if p.upstream() and p.watch.kit==Patrol.Watch.ARC and p.state==Patrol.DEFEND:
		for i in 4:
			var d := project_bore(dial+Vector3((i-1.5)*0.011,-0.021,0))
			dot(d,3.65*scale,GRAPHITE)
			dot(d,2.48*scale,AQUA if i<p.circuit else BEZEL)
	return true

func auxiliary(at: Vector2, key: String, value: float, colour: Color, r: float) -> void:
	dot(at,r+1.2,GRAPHITE)
	ring(at,r,BEZEL,1.5)
	arc(at,r-2.7,2.28,TAU+0.86,Color("54584a"),2.8)
	arc(at,r-2.7,2.28,2.28+clampf(value,0,100)*0.0486,colour,2.8)
	symbol(key,at-Vector2.DOWN*r*0.32,r*0.195,colour)
	write(at.x,at.y+r*0.52,str(ceili(value)),r*0.69,WHITE,MONO,CENTRE,r*1.35)

func instruments() -> void:
	compact = narrow or squat or helm.touch
	display_heat = bore_gauge()
	var hp := HOT if p.armour<=35 else ECRU
	var heat := HOT if p.hot>0 or p.heat>=77 else AMBER
	if compact:
		var r := 25.0 if squat else 28.0
		var pivot := Vector2(w*0.5,h-r-12)
		if helm.touch and narrow:
			pivot = Vector2(37.0,h-2.61*float(helm.buttons.stick[1])/unit-r*3.0-2.0)
		var step := Vector2.DOWN if helm.touch and narrow else Vector2.RIGHT
		if not display_heat:
			auxiliary(pivot+step*r*2.11,"heat",p.heat,heat,r)
		else:
			pivot += step*r*1.055
		auxiliary(pivot-step*r*2.11,"armour",p.armour,hp,r)
		auxiliary(pivot,"guard",p.strength,SEA if p.lock<=0.0 else HOT,r)
		if not helm.touch:
			var dash := pivot+step*r*(1.79 if display_heat else 3.91)
			symbol("dash",dash,7.0,GRAPHITE,6.0)
			symbol("dash",dash,7.0,WHITE if p.rest<=0 else AMBER)
			arc(dash,13.8,-PI*0.5,TAU*(1.0-p.rest/Patrol.RECHARGE)-PI*0.5,GRAPHITE,4.2)
			arc(dash,13.8,-PI*0.5,TAU*(1.0-p.rest/Patrol.RECHARGE)-PI*0.5,LIME,2.2)
		if not display_heat and p.upstream() and p.watch.kit==Patrol.Watch.ARC and p.state==Patrol.DEFEND:
			var socket := pivot+step*r*2.11
			for i in 4:
				dot(socket+Vector2((i-1.5)*6.0,r*0.76),2.1,SEA if i<p.circuit else BEZEL)
		return
	var whole := Vector2(86.0,h-85.0)
	identity_manometer(whole,65)
	if not display_heat:
		auxiliary(whole+Vector2(135,23),"heat",p.heat,heat,24)
