extends "res://post_detail.gd"
## Moving platforms share their dimensions, covers and origins with collision.

const P := preload("res://post_runner.gd")
var cabs: Array[Node3D] = []
var buckets: Array[Node3D] = []
var endcaps: Array[Node3D] = []
var anchors := {}
var stamps: Array[Bolt] = []
var catches := {}
var sockets: Array[Bolt] = []
var freight: Array[MeshInstance3D] = []
var vessels: Array[Bolt] = []
var rider: Bolt
var bell: Bolt
var weights: Array[Node3D] = []
var falls: Array[Node3D] = []
var decks: Array[Node3D] = []
var sight := Plan.new()

func fence(q: Batch, a: Vector3, b: Vector3, rail: Color, h := 0.974) -> void:
	var count := maxi(1,ceili(a.distance_to(b)/2.62))
	for i in count+1:
		var step := a.lerp(b, float(i)/count)
		q.block(step+Vector3.UP*h*0.5,Vector3(0.059,h,0.059),rail)
		q.block(step+Vector3.UP*0.065,Vector3(0.142,0.13,0.142),SOOT)
	q.beam(a+Vector3.UP*h,b+Vector3.UP*h,0.073,0.082,rail)
	q.beam(a+Vector3.UP*h*0.53,b+Vector3.UP*h*0.53,0.049,0.053,rail)
	q.beam(a+Vector3.UP*0.109,b+Vector3.UP*0.109,0.081,0.139,DARK)

func grating(q: Batch, w: float, d: float, room: int, side: int) -> void:
	var floor_ink := [PETROL,RAINDROP,PIPE,ASH,RAINDROP,STEEL,PIPE,ASH]
	q.box(0,-0.249,0,w*2,0.498,d*2,floor_ink[room])
	var rows := maxi(2,roundi(d/0.831))
	for i in range(-rows+1,rows):
		q.box(0,0.005,i*d/rows,2*w-0.09,0.007,0.022,DARK)
	for s in BOTH:
		q.box(s*(w-0.422),0.012,0,0.168,0.021,2*d-0.391,GOLD)
		q.box(0,0.011,s*(d-0.37),2*w-1.071,0.02,0.156,GOLD)
		q.box(s*(w-0.889),0.013,0,0.043,0.022,2*d-0.937,PORCELAIN)
		q.box(s*(w-0.029),-0.368,0,0.151,0.739,2*d,PETROL)
		q.box(0,-0.388,s*(d-0.023),2*w,0.677,0.15,POST if room%2 else PETROL)
		for j in 3:
			var offset := 0.784+j*0.706
			q.block(Vector3(s*offset,0.011,-d+0.788),Vector3(0.268,0.019,0.621),
				GOLD if j!=1 else PORCELAIN,Basis(Vector3.UP,s*0.52))
		var across := w*0.443
		q.box(s*across,0.007,0,0.027,0.013,2*d-0.059,SOOT)
		for j in range(-rows+1,rows,2):
			q.tube(Vector3(s*(across-0.109),0.007,j*d/rows),Vector3(s*(across-0.109),0.027,j*d/rows),0.061,STEEL,6)
	# Constrain the same edge that the physics capsule slides along.
	if room == P.GATE:
		return
	var edge := LEMON if room in [P.RAIL,P.BOAT,P.TOWERS] else POST
	for s in BOTH:
		fence(q,Vector3(s*(w-0.069),0,-d+0.013),Vector3(s*(w-0.069),0,d-0.011),edge)
		var rear := d-0.082
		var front := -d+0.059
		fence(q,Vector3(s*(w-0.086),0,rear),Vector3(s*0.028,0,rear),edge)
		if room != P.OFFICE:
			fence(q,Vector3(s*(w-0.083),0,front),Vector3(s*0.034,0,front),edge,0.879)
		else:
			fence(q,Vector3(s*(w-0.083),0,front),Vector3(s*0.034,0,front),edge,0.728)
		var post_at := Vector3(s*(w-0.108),1.147,-d+0.061)
		q.block(post_at,Vector3(0.177,0.431,0.177),SOOT)
		q.block(post_at+Vector3.UP*0.116,Vector3(0.192,0.196,0.192),MIST if side>=0 else LEMON)

func crate(q: Batch, l: Batch, c: Vector3, size: Vector3, leather: bool) -> void:
	var w := size.x*0.5
	var h := size.y*0.5
	var d := size.z*0.5
	var coat := CEDAR if leather else PETROL
	var band := CHESTNUT if leather else DARK
	var front := c+Vector3.BACK*d
	l.block(c,size,coat)
	if leather:
		for i in 4:
			l.block(front+Vector3.UP*(i-1.5)*h*0.503,Vector3(w*1.93,h*0.438,0.041),CEDAR.lerp(CHESTNUT,i*0.122))
	else:
		for i in 6:
			q.block(c+Vector3.RIGHT*w*(i-2.5)*0.328,Vector3(0.091,1.822*h,2*d+0.129),DARK)
	for s in BOTH:
		q.block(c+Vector3.RIGHT*s*(w-0.168),Vector3(0.118,2*h+0.036,2*d+0.152),band)
		q.block(c+Vector3.UP*(h-0.102)*s,Vector3(2*w+0.039,0.142,2*d+0.148),BRASS if leather else STEEL)
		q.block(c+Vector3.UP*h+Vector3.BACK*d*s*0.58,Vector3(2*w-0.053,0.039,0.109),band)
		for j in BOTH:
			var p := front+Vector3((w-0.169)*s,(h-0.112)*j,0.079)
			q.tube(p,p+Vector3.BACK*0.021,0.044,SOOT,6)
	q.block(front+Vector3.BACK*0.099,Vector3(0.664,0.367,0.062),PAPER if leather else GOLD)
	if leather:
		for s in BOTH:
			q.beam(front+Vector3(s*0.306,0.139,0.143),front+Vector3(0,-0.029,0.143),0.024,0.024,CHESTNUT)
		q.tube(front+Vector3(0,-0.038,0.152),front+Vector3(0,-0.038,0.174),0.081,POST,9)
	else:
		for i in BOTH:
			q.block(front+Vector3(0.145*i,0,0.142), Vector3(0.086,0.326,0.032),SOOT,Basis(Vector3.BACK,-0.591))

func car_rail(q: Batch, w: float, d: float) -> void:
	q.box(0,-0.918,0,2*w-0.31,0.961,3.83,DARK)
	q.box(0,-1.053,0,2*w-0.21,0.239,3.949,BRASS)
	for s in BOTH:
		for j in BOTH:
			var top := Vector3((w-0.097)*s,9.634,d*j)
			q.beam(top,Vector3(top.x,0,top.z),0.101,0.103,SOOT)
			q.block(top,Vector3(0.973,0.774,0.925),ROSE)
			q.block(top-Vector3.UP*0.673,Vector3(0.337,0.666,0.324),STEEL)
			q.tube(top-Vector3.BACK*0.569,top+Vector3.BACK*0.572,0.337,GOLD,12)
		q.box(s*w,9.736,0,0.437,0.358,d*2.311,PETROL)

func caisson(node: Node3D, q: Batch, side: int) -> void:
	var water := Batch.new()
	var x := 5.803*side
	q.box(x,-1.566,0,4.421,0.51,19.587,DARK)
	q.box(x+side*2.03,-0.479,0,0.307,2.351,19.651,PETROL)
	q.box(x+side*2.031,0.581,0,0.337,0.296,19.734,LEMON)
	var outlet := Batch.new()
	for s in BOTH:
		var cover := outlet if s<0 else q
		cover.box(x,-0.764,s*9.449,4.554,1.946,0.323,DARK)
		cover.box(x,-0.162,s*9.489,4.566,0.366,0.41,BRASS)
		for j in BOTH:
			q.box(x+j*1.877,1.444,s*8.766,0.286,2.946,0.433,SOOT)
			q.tube(Vector3(x+j*1.877,1.949,s*8.461),Vector3(x+j*1.877,1.949,s*9.058),0.36,BRASS,10)
	endcaps.append(outlet.build(node,steel,"Head seal"))
	for k in range(-4,5):
		q.box(x+side*2.283,-0.238,k*2.136,0.207,1.737,0.217,STEEL)
		q.beam(Vector3(0.179*side,-1.76,k*2.14),Vector3(x,-1.655,k*2.14),0.281,0.283,STEEL)
	water.sheet(Vector3(x,-0.541,0),Vector3.RIGHT*2.067,Vector3.FORWARD*9.339,PAPER)
	water.build(node,pool,"Tank water",false)
	var vessel := Bolt.new(structure,"postovka")
	vessel.root.scale = Vector3.ONE*0.934
	vessel.pieces.Cargo.visible = side == P.MAIL
	vessels.append(vessel)
	if side == P.BELL:
		bell = Bolt.new(vessel.root,"zvon")
		bell.root.scale = Vector3.ONE*0.817
		bell.root.position = Vector3(0,0.928,1.921)
	else:
		rider = Bolt.new(structure,"ema")
	var ram := Node3D.new()
	structure.add_child(ram)
	ram.position = Vector3(side*8,-11.621,-47)
	var piston := Batch.new()
	piston.tube(Vector3.ZERO,Vector3.UP,1.161,PIPE,16)
	piston.tube(Vector3(1.761*side,0,0),Vector3(1.761*side,1,0),0.226,SOOT,9)
	piston.build(ram,steel,"Piston")
	falls.append(ram)
	var counter := Node3D.new()
	structure.add_child(counter)
	var mass := Batch.new()
	for i in 4:
		mass.box(0,1.318*i,0,2.452,1.19,2.274,DARK if i!=2 else ROSE)
		mass.box(0,1.318*i+0.524,0,2.512,0.127,2.363,BRASS if i==2 else STEEL)
	mass.build(counter,steel,"Counter mass")
	weights.append(counter)

func make_car(place: int, bank := 0) -> Node3D:
	var node := Node3D.new()
	structure.add_child(node)
	node.name = "Landing %02d %d" % [place+1,bank]
	node.position = Plan.deck(place,bank)
	sight.berth(place,bank)
	var q := Batch.new()
	var oak_ := Batch.new()
	var hardware := Batch.new()
	var w := sight.radius.x
	var d := sight.radius.y
	grating(q,w,d,place,bank)
	for part in sight.solid:
		if part.style=="selector":
			continue
		var payload := place in [P.TALONS,P.EYELET] and part.style == "letters"
		var parcels := Batch.new() if payload else oak_
		var metalwork := Batch.new() if payload else hardware
		var letter := part.style == "letters"
		crate(metalwork,parcels if letter else metalwork,part.centre-node.position,part.span,letter)
		if payload:
			freight.append(parcels.build(node,wood,"Archive"))
			freight.append(metalwork.build(node,steel,"Buckles"))
	if place == P.RAIL:
		car_rail(hardware,w,d)
	if place == P.BOAT:
		caisson(node,hardware,bank)
	match place:
		P.SORT, P.OFFICE, P.TALONS:
			for s in BOTH:
				for j in BOTH:
					var height := 1.982 if place == P.TALONS else node.position.y+3.976
					var top := Vector3(s*(w-0.371),-0.261,j*(d-0.388))
					hardware.tube(top,top-Vector3.UP*height,0.357,STEEL,8)
					hardware.tube(top-Vector3.UP*0.861,top-Vector3.UP*1.43,0.443,POST,9)
					hardware.beam(top-Vector3.UP*2.42,top-Vector3.RIGHT*2.086*s,0.207,0.218,PETROL)
		P.TOWERS:
			for s in BOTH:
				hardware.beam(Vector3(0,-0.519,s*2.86),Vector3(bank*5.19,-4.88,s*2.86),0.404,0.458,PETROL)
			decks.append(node)
		P.EYELET:
			for s in BOTH:
				for j in BOTH:
					hardware.box(s*4.976,0.072,j*3.644,0.264,1.231,0.294,BRASS)
	finish(node,q,plate,"Tread")
	finish(node,oak_,wood,"Stores")
	finish(node,hardware,steel,"Banding")
	return node

func tracks(p: P) -> void:
	for i in 8:
		match i:
			P.BOAT:
				for s in BOTH:
					buckets.append(make_car(i,s))
			P.TOWERS:
				for s in BOTH:
					make_car(i,s)
			P.TALONS,P.EYELET:
				cabs.append(make_car(i,P.MAIL))
			_:
				cabs.append(make_car(i))
		if i >= 1:
			var banks: Array = BOTH if i in [P.BOAT,P.TALONS,P.TOWERS] else [0]
			for bank in banks:
				var anchor := Bolt.new(structure,"kotva")
				anchor.root.position = Plan.arrival(i,bank,true)
				anchor.root.scale = Vector3.ONE*0.706
				anchor.root.rotation.y = 0.0
				anchors[Vector2i(i,bank)] = anchor
	for i in 3:
		var letter := Bolt.new(structure,"list")
		letter.root.position = Plan.STAMPS[i]
		stamps.append(letter)
	for bank in BOTH:
		var socket := Bolt.new(selectors,"kotva")
		socket.root.position = Plan.socket(bank)
		socket.root.scale = Vector3.ONE*0.723
		sockets.append(socket)
	for room in [P.GATE,P.RAIL,P.BOAT]:
		for i in (1 if room == P.GATE else 3):
			var latch := Bolt.new(structure,"zapadka")
			if room == P.GATE:
				latch.root.position = Plan.OPENING
			catches[Vector2i(room,i)] = latch
	for i in 3:
		var latch: Bolt = catches[Vector2i(P.RAIL,i)]
		latch.root.position = p.lamp_for(P.RAIL,i,0)
