extends RefCounted
## Site colours, enamelled wayfinding and common civil engineering pieces.

const Batch := preload("res://batch.gd")
const Dock := preload("res://dock.gd")
const STONE := Color("ebdfc9")
const ASH := Color("c2c2b9")
const SLAB := Color("bfbaa9")
const PAPER := Color("fff3d4")
const STRAW := Color("f4d284")
const ORANGE := Color("ed6128")
const LIP := Color("b2412a")
const GOLD := Color("f6ae33")
const CARMINE := Color("af392e")
const VERMILION := Color("e04728")
const SALT := Color("d3dcda")
const INK := Color("183444")
const STEEL := Color("45636a")
const PIPE := Color("789997")
const TEAL := Color("177672")
const BASE := Color("18545f")
const GLASS := Color("245061")
const GLINT := Color("69a9aa")
const PINE := Color("397458")

var shell := Batch.new()
var paint := Batch.new()
var etch := Batch.new()
var liquid := Batch.new()
var drops := Batch.new()
var bright := Batch.new()
var sector: int
var high_wall: int

func paint_line(at: Vector3, right: Vector3, high: Vector3, ax: float, ay: float, bx: float, by: float, thickness: float, ink: Color) -> void:
	var a := at + ax * right + ay * high
	var b := at + bx * right + by * high
	var v := ((ay - by) * right + (bx - ax) * high).normalized() * right.length() * thickness * 0.5
	etch.face(a-v, b-v, b+v, a+v, ink)

func stamp(p: Vector3, u: Vector3, v: Vector3, digit: int, ink: Color) -> void:
	# Hand painted openings bridge both sides of each cardboard stencil.
	var strokes: Array
	match digit:
		0:
			strokes = [[8,15,8,85], [4,18,18,4], [4,82,18,96], [14,8,29,8],
				[14,92,29,92], [34,92,48,92], [34,8,48,8], [43,4,58,19], [43,96,58,81], [54,15,54,85]]
		1:
			strokes = [[11,77,34,94], [36,100,36,49], [36,44,36,0], [13,8,59,8]]
		2:
			strokes = [[7,71,7,85],[3,82,17,96],[13,92,43,92],[42,96,58,81],[54,85,54,62],
				[56,65,35,46],[31,42,6,18],[8,19,8,0],[4,8,62,8]]
		3:
			strokes = [[0,92,48,92],[44,96,58,82],[54,85,54,63],[58,66,42,50],
				[14,50,43,50],[45,47,58,34],[54,38,54,16],[57,19,43,5],[0,8,46,8]]
		5:
			strokes = [[2,92,61,92],[10,91,10,49],[2,54,43,54],[41,57,58,40],[54,47,54,16],[57,19,43,5],[1,8,46,8]]
		6:
			strokes = [[54,92,17,92],[19,96,4,79],[8,84,8,45],[8,39,8,15],[3,18,17,4],[12,8,47,8],[43,5,58,19],
				[54,14,54,41],[57,38,43,53],[43,50,8,50]]
		7:
			strokes = [[1,92,60,92],[53,92,53,72],[54,74,40,52],[37,47,9,3]]
		8:
			strokes = [[15,92,47,92],[43,96,58,81],[54,85,54,61],[57,65,41,49],[12,50,48,50],[41,51,58,35],
				[54,38,54,16],[57,19,43,5],[14,8,46,8],[4,18,18,4],[8,15,8,39],[3,35,19,51],[19,49,3,65],[8,61,8,85],[4,82,18,96]]
		_:
			strokes = [[36,96,6,41],[7,44,7,20],[7,28,63,28],[46,75,46,40],[46,19,46,0]]
	for e in strokes:
		paint_line(p, u, v, e[0], e[1], e[2], e[3], 15, ink)

func number(p: Vector3, facing: Vector3, height: float, index: int, ink: Color) -> void:
	var right := Vector3.UP.cross(facing) * height * 0.01
	var up := Vector3.UP * height * 0.01
	var at := p - right * 69 - up * 50
	stamp(at, right, up, 0, ink)
	stamp(at + right * 78, right, up, index, ink)

func arrow(p: Vector3, direction: Vector3, scale: float, ink: Color) -> void:
	var x := Vector3.UP.cross(direction) * scale
	var y := direction * scale
	etch.face(p-x, p-0.65*x-0.08*y, p+0.72*y, p+1.14*y, ink)
	etch.face(p+x, p+1.14*y, p+0.72*y, p+0.65*x-0.08*y, ink)
	etch.sheet(p-0.58*y, x*0.36, y*0.09, ink)

func safety(a: Vector3, b: Vector3, ink := ORANGE, h := 1.12) -> void:
	var count := maxi(1, ceili(a.distance_to(b) / 2.42))
	for i in count + 1:
		var step := a.lerp(b, float(i) / count)
		paint.block(step + Vector3.UP * h * 0.5, Vector3(0.064, h, 0.064), ink)
		paint.block(step + Vector3.UP * 0.061, Vector3(0.151, 0.122, 0.151), STEEL)
	paint.beam(a + Vector3.UP * h, b + Vector3.UP * h, 0.091, 0.082, ink)
	paint.beam(a + Vector3.UP * h * 0.53, b + Vector3.UP * h * 0.53, 0.048, 0.05, ink)
	paint.beam(a + Vector3.UP * 0.137, b + Vector3.UP * 0.137, 0.079, 0.141, STEEL)

func ladder(a: Vector3, height: float, across: Vector3) -> void:
	for s: int in [-1, 1]:
		var place := a + across * s * 0.33
		paint.block(place + Vector3.UP * (height * 0.5 + 0.4), Vector3(0.062, height + 0.8, 0.062), ORANGE)
	for j in int(height / 0.354):
		var place := a + Vector3.UP * (0.32 + j * 0.354)
		paint.beam(place - across * 0.33, place + across * 0.33, 0.05, 0.046, STEEL)

func glazing(p: Vector3, front: Vector3, width: float, height: float, panes: int, steel := SALT) -> void:
	var half := width * 0.5
	var right := Vector3.UP.cross(front)
	paint.beam(p - right * half, p + right * half, 0.28, height, GLASS)
	for i in panes:
		var mid := p + right * (width * (i + 0.5) / panes - half)
		var w := width / panes * 0.475
		etch.sheet(mid + front * 0.151 + Vector3.UP * height * 0.252, right * w, Vector3.UP * height * 0.214, GLINT if i % 4 != 0 else PIPE)
		etch.sheet(mid + front * 0.151 - Vector3.UP * height * 0.196, right * w, Vector3.UP * height * 0.206, BASE if i % 3 != 1 else GLASS)
		if i % 4 > 1:
			etch.sheet(mid + front * 0.154 + Vector3.UP * height * 0.361, right * w, Vector3.UP * 0.031, SALT)
		var join := p + right * (width * i / panes - half)
		paint.box(join.x, join.y, join.z, 0.1, height, 0.1, steel)
	for i: int in [-1, 1]:
		var line := p + Vector3.UP * height * i * 0.5
		paint.beam(line - right * half, line + right * half, 0.395, 0.106, steel)

func girder(start: Vector3, end: Vector3, h: float, w: float, ink: Color, bays: int) -> void:
	var up := Vector3.UP * h * 0.5
	for i: int in [-1, 1]:
		paint.beam(start + up * i, end + up * i, w, 0.154, ink)
	for i in bays:
		var a := start.lerp(end, float(i) / bays)
		var b := start.lerp(end, float(i + 1) / bays)
		var flip := 1 if i % 2 == 0 else -1
		paint.beam(a + up * flip, b - up * flip, w * 0.76, 0.171, ink)
		if i > 0 and i % 2 == 0:
			paint.beam(a - up, a + up, w * 0.63, 0.126, ink)
