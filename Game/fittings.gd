extends "res://afterdark.gd"
## Replaceable parts on the machinery, bolted onto the collision survey.
## Kept together so the economy preset can drop the extra geometry in one go.

const GALVANISED := Color("958d7d")
const OIL := Color("232924")
const FADED := Color("dba35c")
const SEAL := Color("802b1a")
const JACKET := Color("34443d")
const ENAMEL := Color("d5d4bd")
var hardware := Batch.new()

func flange(at: Vector3, r: float, face: Vector3, bolts: int) -> void:
	var right := Vector3.UP.cross(face).normalized() if absf(face.y)<0.95 else Vector3.RIGHT
	var top := face.cross(right)
	hardware.tube(at-face*r*0.18,at+face*r*0.09,r,GALVANISED,18)
	hardware.tube(at+face*r*0.08,at+face*r*0.16,r*0.74,OIL,20)
	hardware.tube(at+face*r*0.16,at+face*r*0.19,r*0.64,JACKET,18)
	for i in bolts:
		var theta := TAU*(i+0.5)/bolts
		var lug := at+face*r*0.11+(right*cos(theta)+top*sin(theta))*r*0.86
		hardware.tube(lug,lug+face*r*0.12,0.076*r,STEEL,6)

func hose(a: Vector3, mid: Vector3, b: Vector3, r: float, coat: Color, count := 9) -> void:
	var current := a
	for i in count:
		var t := float(i+1)/count
		var next := a.lerp(mid,t).lerp(mid.lerp(b,t),t)
		hardware.tube(current,next,r,coat,7,-1,false)
		if i%4==0:
			hardware.tube(current.lerp(next,0.15),current.lerp(next,0.63),r*1.22,GALVANISED,8)
		current = next

func gauge(at: Vector3, r: float, face: Vector3, value: float) -> void:
	var right := Vector3.UP.cross(face)
	hardware.tube(at-face*0.125,at,r*1.17,OIL,20)
	hardware.tube(at,at+face*0.027,r*1.05,GALVANISED,20)
	hardware.tube(at+face*0.027,at+face*0.033,r*0.91,ENAMEL,20)
	var origin := at+face*0.038
	for i in 11:
		var turn := PI*(-0.65+0.13*i)
		var pin := right*sin(turn)+Vector3.UP*cos(turn)
		hardware.beam(origin+pin*r*0.61,origin+pin*r*0.81,r*0.056,r*0.04,SEAL if i>=8 else OIL)
	var direction := lerpf(-2.01,2.01,value)
	hardware.beam(origin+face*0.006,origin+face*0.006+(right*sin(direction)+Vector3.UP*cos(direction))*r*0.71,r*0.11,r*0.048,CARMINE)
	hardware.tube(origin,origin+face*0.025,r*0.104,OIL,9)

func warning(at: Vector3, width: float, front: Vector3) -> void:
	var across := Vector3.UP.cross(front)
	hardware.beam(at-across*width,at+across*width,0.04,0.138,OIL)
	for i in int(width*8):
		var spot := at+front*0.027-across*(width-0.123-0.25*i)
		hardware.beam(spot-across*0.038-Vector3.UP*0.049,spot+across*0.038+Vector3.UP*0.049,0.016,0.109,FADED)

func drum_kit(part: Dock.Plinth) -> void:
	var r := part.span.x*0.5
	var mid := part.centre
	var h := part.span.y
	for i in 8:
		var turn := TAU*(i+0.5)/8
		var radial := Vector3(sin(turn),0,cos(turn))
		var upright := Vector3.UP*(h*0.5-0.46)
		var pipe := mid+radial*r*0.93
		hardware.tube(pipe-upright,pipe+upright,0.061,OIL,8)
		for s: int in [-1,1]:
			var tie := pipe+upright*s*0.83
			hardware.tube(tie-Vector3.UP*0.062,tie+Vector3.UP*0.062,0.098,GALVANISED,8)
	for s: int in [-1,1]:
		var north := Vector3.BACK*s
		var block := mid+north*r*0.978
		hardware.block(block,Vector3(0.82,0.92,0.184),JACKET)
		hardware.block(block+north*0.092,Vector3(0.79,0.88,0.043),GALVANISED)
		hardware.block(block+north*0.114,Vector3(0.722,0.807,0.021),OIL)
		gauge(block+north*0.16+Vector3.UP*0.12,0.185,north,0.52+s*0.16)
		for j in 5:
			hardware.block(block+north*0.138+Vector3(0,0.054*j-0.35,0),Vector3(0.56,0.021,0.037),GALVANISED)
	var top := mid+Vector3.UP*h*0.5
	if sector!=1:
		flange(top+Vector3.UP*0.056,r*0.48,Vector3.UP,10)
	for i in 24:
		var theta := TAU*(i+0.5)/24
		var at := top+Vector3(sin(theta)*r*0.92,0.006,cos(theta)*r*0.92)
		hardware.tube(at,at+Vector3.UP*0.042,0.061,STEEL,6)

func power_kit(part: Dock.Plinth, index: int) -> void:
	var mid := part.centre
	var span := part.span
	for side: int in [-1,1]:
		var facing := Vector3.BACK*side
		var front := mid+facing*(span.z*0.5+0.04)
		var across := Vector3.RIGHT*side
		var a := front+across*span.x*0.32
		var b := front-across*span.x*0.32
		gauge(a+Vector3.UP*0.079,0.22,facing,0.58)
		flange(b,0.312,facing,7)
		hose(b+Vector3.DOWN*0.23,b+Vector3.DOWN*0.61+facing*0.14,front+Vector3.DOWN*0.51,0.042,OIL)
		hose(a-Vector3.UP*0.16,a+Vector3.DOWN*0.57+facing*0.079,front+Vector3.DOWN*0.53,0.026,SEAL)
		var warning_line := front+Vector3.UP*(span.y*0.41)
		warning(warning_line,span.x*0.36,facing)
	var serial := mid+Vector3(span.x*0.51,0.25,0)
	hardware.block(serial,Vector3(0.087,0.33,0.56),OIL)
	number(serial+Vector3.RIGHT*0.052,Vector3.RIGHT,0.218,index,PAPER)

func freight(part: Dock.Plinth, index: int) -> void:
	var mid := part.centre
	var span := part.span
	for s: int in [-1,1]:
		var at := mid+Vector3.RIGHT*s*(span.x*0.5+0.02)
		hardware.block(at,Vector3(0.06,0.278,0.412),OIL)
		hardware.block(at+Vector3(0,0.046,0),Vector3(0.089,0.129,0.291),GALVANISED)
		for j: int in [-1,1]:
			var face := mid+Vector3.BACK*j*(span.z*0.5+0.049)
			var clip := face+Vector3(s*span.x*0.26,span.y*0.231,0)
			hardware.block(clip,Vector3(0.118,span.y*0.27,0.083),OIL)
			hardware.block(clip+Vector3.BACK*j*0.05,Vector3(0.096,span.y*0.11,0.048),GALVANISED)
			hardware.block(clip+Vector3.BACK*j*0.078,Vector3(0.119,0.046,0.018),FADED)
	var tag := mid+Vector3(0,-span.y*0.03,span.z*0.51+0.035)
	number(tag+Vector3.LEFT*0.061,Vector3.BACK,0.176,index,OIL)
	for i in 10:
		var x := 0.091+i*0.014
		hardware.block(tag+Vector3(x,0,0.002),Vector3(0.005+0.003*(i%3),0.161,0.011),OIL)

func baffle(part: Dock.Plinth) -> void:
	var span := part.span
	var mid := part.centre
	for s: int in [-1,1]:
		var side := Vector3.BACK*s
		var base := mid+side*(span.z*0.5+0.016)
		warning(base+Vector3.UP*0.087,span.x*0.286,side)
		for j: int in [-1,1]:
			var edge := base+Vector3.RIGHT*span.x*0.416*j
			var lower := edge+Vector3.DOWN*span.y*0.26
			var upper := edge+Vector3.UP*span.y*0.316
			hardware.beam(lower,upper,0.103,0.112,JACKET)
			for pin in [lower,upper]:
				hardware.tube(pin,pin+side*0.092,0.039,GALVANISED,6)

func distribution(at: Vector3, serial: int) -> void:
	# Two protected conduits carry the control line down each station plinth.
	for s: int in [-1,1]:
		var pole := at+Vector3.RIGHT*s*1.24
		var out := pole+Vector3.UP*0.67
		hose(out,pole+Vector3(0,-0.26,0.39),at+Vector3(0.47*s,0.21,0.39),0.04,JACKET)
		hardware.box(pole.x,pole.y+0.56,pole.z+0.084,0.19,0.21,0.11,GALVANISED)
		var safety_line := at+Vector3(0.91*s,0.263,0.67)
		hardware.block(safety_line,Vector3(0.249,0.37,0.113),OIL)
		for n in 3:
			var base := safety_line+Vector3(0,0.091*n-0.091,0.07)
			hardware.tube(base,base+Vector3.BACK*0.029,0.03,FADED,10)
		number(safety_line+Vector3(0,0.296,0.062),Vector3.BACK,0.14,serial,PAPER)
		hardware.block(safety_line+Vector3.UP*0.291,Vector3(0.257,0.189,0.102),JACKET)

func equip(model: Dock) -> void:
	for part in model.solid:
		var mark := 1 + sector
		match part.style:
			"station":
				distribution(part.centre-Vector3.UP*1.05,mark)
			"pump": power_kit(part,mark)
			"block": baffle(part)
			"crate": freight(part,mark)
			"dynamo", "drum": drum_kit(part)
	if sector in [2,3]:
		return
	for yard in 2:
		var z := 4.7 if yard==0 else -30.1
		for side: int in [-1,1]:
			var x := side*14.19
			for i in 2:
				var upper := Vector3(x,-0.49+i*0.183,z)
				var lower := upper+Vector3.FORWARD*25.8
				hardware.tube(upper,lower,0.086,OIL if i else SEAL,8)
				for k in 6:
					var centre := upper+Vector3.FORWARD*(2.37+k*4.04)
					hardware.tube(centre,centre+Vector3.FORWARD*0.18,0.13,GALVANISED,8)
			for i in 3:
				var lamp := Vector3(x,0,z-4.1-8.67*i)
				flange(lamp+Vector3.UP*0.051,0.276,Vector3.UP,6)
				var feed := lamp+Vector3.LEFT*side*0.149+Vector3.UP*1.07
				hardware.block(feed,Vector3(0.35,0.48,0.4),JACKET)
				for c in 4:
					hardware.box(feed.x-side*0.18,feed.y+c*0.071-0.145,feed.z,0.037,0.036,0.32,GALVANISED)
