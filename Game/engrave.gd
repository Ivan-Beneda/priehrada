extends Control
## Painted metal, dial faces, letterpress rules and instrument symbols.
## Draw type at native resolution so neither the reticle nor the body copy
## follows 3D resolution scaling.

const Patrol := preload("res://patrol.gd")
const Wire := preload("res://wire.gd")
const Helm := preload("res://helm.gd")
const NAVY := Color("102b34")
const INK := Color("09202a")
const PAPER := Color("fff3d3")
const WHITE := Color("fffdf5")
const MIST := Color("bdcfcb")
const STEEL := Color("779798")
const FAINT := Color("3c6066")
const BRASS := Color("ffcf68")
const ORANGE := Color("ff7838")
const RED := Color("ff5e39")
const AQUA := Color("65e9ca")
const GLASS := Color("08222fe8")
const GREEN := Color("00574f")
const DIAL := Color("0d3641")
const FACE := preload("res://type/saira-condensed-latin-600-normal.woff2")
const HEAVY := preload("res://type/saira-condensed-latin-900-normal.woff2")
const MONO := preload("res://type/ibm-plex-mono-latin-600-normal.woff2")
const EXT := preload("res://type/saira-condensed-latin-ext-600-normal.woff2")
const EXT_B := preload("res://type/saira-condensed-latin-ext-900-normal.woff2")
const EXT_M := preload("res://type/ibm-plex-mono-latin-ext-600-normal.woff2")
const RIGHT := HORIZONTAL_ALIGNMENT_RIGHT
const LEFT := HORIZONTAL_ALIGNMENT_LEFT
const CENTRE := HORIZONTAL_ALIGNMENT_CENTER

var cfg: Wire
var helm: Helm
var p: Patrol
var lens: Camera3D
var unit := 1.0
var w := 1280.0
var h := 720.0
var narrow := false
var squat := false
var elapsed := 0.0
var overflow := 0

func _ready() -> void:
	var normal: Font = FACE
	var heavy: Font = HEAVY
	var numeric: Font = MONO
	normal.fallbacks = [EXT]
	heavy.fallbacks = [EXT_B]
	numeric.fallbacks = [EXT_M]
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func measure(menu: bool) -> void:
	var canvas := get_viewport_rect().size
	var ratio := canvas.x / maxf(1, canvas.y)
	narrow = ratio < 1.147
	squat = not narrow and canvas.y < 540.0
	if menu:
		if narrow:
			unit = minf(canvas.x / 421, canvas.y / 644)
		else:
			unit = minf(canvas.x / 756.0, canvas.y / (526 if squat else 708))
	else:
		var factor := 1.15 if cfg.large else 1.0
		if narrow:
			unit = minf(canvas.x / (390 if cfg.large else 421), canvas.y / 443)
		elif squat:
			unit = minf(canvas.x / 701.0, canvas.y / (391 if cfg.large else 427))
		else:
			unit = minf(canvas.x / 788, canvas.y / 691 * factor)
	unit = maxf(0.01, unit)
	w = canvas.x / unit
	h = canvas.y / unit

func t(sk: String, en: String) -> String:
	return cfg.t(sk, en)

func block(x: float, y: float, width: float, height: float, ink: Color) -> void:
	draw_rect(Rect2((Vector2(x,y) * unit).round(), (Vector2(width,height) * unit).round()), ink)

func line(a: Vector2, b: Vector2, ink: Color, d := 1.6) -> void:
	draw_line(a * unit, b * unit, ink, maxf(1.0, unit * d), true)

func stroke(points: PackedVector2Array, ink: Color, d := 2.0) -> void:
	var path := PackedVector2Array()
	for point in points:
		path.append(point * unit)
	draw_polyline(path, ink, maxf(1, d * unit), true)

func poly(points: PackedVector2Array, ink: Color) -> void:
	var path := PackedVector2Array()
	for point in points:
		path.append(point * unit)
	draw_colored_polygon(path, ink)

func dot(at: Vector2, r: float, ink: Color) -> void:
	draw_circle(at * unit, r * unit, ink, true, -1, true)

func arc(at: Vector2, r: float, a: float, b: float, ink: Color, d := 1.8) -> void:
	draw_arc(at * unit, r * unit, a, b, 48, ink, maxf(1, d * unit), true)

func ring(at: Vector2, r: float, ink: Color, d := 1.8) -> void:
	arc(at, r, 0, TAU, ink, d)

func plate(x: float, y: float, width: float, height: float, ink: Color, cut := 9.0) -> void:
	var r := minf(minf(width, height) * 0.49, cut)
	poly([Vector2(x, y), Vector2(x+width, y), Vector2(x+width, y+height-r),
		Vector2(x+width-r, y+height), Vector2(x, y+height)], ink)

func chevron(at: Vector2, ink: Color, r := 6.0, d := 2.6, side := 1.0) -> void:
	stroke([at + Vector2(-0.49*side,-1) * r, at + Vector2(side*0.49,0) * r, at + Vector2(-0.49*side,1) * r], ink, d)

func text_width(label: String, px: float, font: Font = FACE) -> float:
	var point := maxi(1, roundi(px * unit))
	return font.get_string_size(label, LEFT, -1, point).x / unit

func write(x: float, y: float, label: String, px: float, ink: Color = PAPER,
		font: Font = FACE, align := LEFT, max_width := 9999.0, halo := 0) -> void:
	var height := maxi(1, roundi(px * unit))
	var len_px := font.get_string_size(label, LEFT, -1, height).x
	if len_px > max_width * unit:
		height = maxi(1, floori(height * max_width * unit / len_px))
		len_px = font.get_string_size(label, LEFT, -1, height).x
	var at := Vector2(x, y) * unit
	if align == CENTRE:
		at.x -= len_px * 0.5
	elif align == RIGHT:
		at.x -= len_px
	if at.x < -2 or at.x + len_px > w * unit + 2 or at.y > h * unit + 1 or at.y < 0:
		overflow += 1
	at = at.round()
	if halo:
		draw_string_outline(font, at, label, LEFT, -1, height, maxi(1, roundi(halo * unit)), INK)
	draw_string(font, at, label, LEFT, -1, height, ink)

func paragraph(x: float, y: float, label: String, px: float, width: float, ink: Color, gap := 1.12) -> float:
	var acc := ""
	for piece in label.split(" "):
		var trial := piece if acc.is_empty() else acc + " " + piece
		if text_width(trial, px) <= width or acc.is_empty():
			acc = trial
		else:
			write(x, y, acc, px, ink, FACE, LEFT, width)
			y += px * gap
			acc = piece
	if not acc.is_empty():
		write(x, y, acc, px, ink, FACE, LEFT, width)
	return y

func symbol(key: String, c: Vector2, r: float, ink: Color, bold := 2.6) -> void:
	var u := Vector2.RIGHT * r
	var v := Vector2.DOWN * r
	var weight := maxf(1.4, r * bold * 0.091)
	match key:
		"difficulty":
			for j in 3:
				var p0 := c+u*(j-1)*0.63+v*0.68
				line(p0,p0-v*(0.62+j*0.53),ink,weight)
		"english":
			ring(c,r*0.91,ink,weight*0.8)
			line(c-u*0.86,c+u*0.86,ink,weight*0.7)
			arc(c+u*0.73,r*1.14,PI-0.8,PI+0.8,ink,weight*0.56)
			arc(c-u*0.73,r*1.14,-0.8,0.8,ink,weight*0.56)
		"kit":
			stroke([c-v,c-u*0.84+v*0.08,c+u*0.83+v*0.08,c+v],ink,weight)
		"guard":
			stroke([c-v, c+u*.88-v*.62, c+u*.69+v*.39, c+v, c-u*.69+v*.39, c-u*.88-v*.62, c-v], ink, weight)
			line(c-v*.49, c+v*.48, ink, weight*.87)
		"hop":
			stroke([c-u*.79+v*.07, c-v*.78, c+u*.79+v*.07], ink, weight)
			line(c-v*.55, c+v*.69, ink, weight)
			line(c-u*.88+v*.91, c+u*.88+v*.91, ink, weight)
		"dash":
			chevron(c-u*.42, ink, r*.82, weight)
			chevron(c+u*.37, ink, r*.82, weight)
		"pause":
			line(c-u*.36-v*.74, c-u*.36+v*.74, ink, weight*1.6)
			line(c+u*.36-v*.74, c+u*.36+v*.74, ink, weight*1.6)
		"armour":
			line(c-v*.86, c+v*.86, ink, weight*2.19)
			line(c-u*.86, c+u*.86, ink, weight*2.19)
		"fire","aim":
			ring(c, r*.69, ink, weight*.8)
			for i in 4:
				var arm := u.rotated(i * PI / 2)
				line(c+arm*.52, c+arm*1.09, ink, weight*.79)
			dot(c,r*.141,ink)
		"buoy":
			ring(c, r*.71, ink, weight*.84)
			line(c-u, c+u, ink, weight*.8)
			line(c-v*1.04, c-v*.72, ink, weight)
		"coil":
			for i in 3:
				line(c-u*.81+v*(i-1)*.52, c+u*.81+v*(i-1)*.52, ink, weight)
		"hook":
			ring(c-v*0.69,r*0.268,ink,weight*0.816)
			line(c-v*0.47,c+v*0.29,ink,weight)
			arc(c-u*0.416+v*0.284,r*0.416,0,PI,ink,weight)
			stroke([c-u*1.019+v*0.427,c-u*0.831,c-u*0.489+v*0.211],ink,weight)
		"use":
			ring(c, r*.86, ink, weight*.83)
			for j in 3:
				line(c, c+v.rotated(j * TAU / 3)*.84, ink, weight*.69)
			dot(c, r*.19, ink)
		"heat":
			stroke([c+u*.47-v, c-u*.49+v*.067, c+u*.39+v*.067, c-u*.42+v],ink,weight)
		"radio":
			dot(c,r*.18,ink)
			for i in 2:
				arc(c,r*.57, PI*i-0.77, PI*i+0.77,ink,weight*.71)
				arc(c,r*.95, PI*i-0.77, PI*i+0.77,ink,weight*.71)
		"menu":
			for i in 3:
				var off := v * (i-1) * .67
				line(c-u+off, c+u+off, ink, weight*.79)
				dot(c+off+u*(0.39 if i%2 else -0.37),r*.24,ink)
		"go":
			line(c-u, c+u, ink, weight)
			stroke([c+u*.22-v*.75, c+u, c+u*.22+v*.75], ink, weight)
		"back":
			line(c-u, c+u, ink, weight)
			stroke([c-u*.22-v*.75, c-u, c-u*.22+v*.75], ink, weight)
		"book":
			stroke([c-u-v*.78, c-v*.59, c+u-v*.78, c+u+v*.73, c+v*.93, c-u+v*.73, c-u-v*.78],ink,weight*.79)
			line(c-v*.56,c+v*.92,ink,weight*.68)
		"flag":
			line(c-u*.66-v,c-u*.66+v,ink,weight)
			poly([c-u*.51-v*.91,c+u-v*.41,c-u*.51+v*.23],ink)
		"sound":
			poly([c-u-v*.31,c-u*.55-v*.31,c+u*.09-v*.88,c+u*.09+v*.88,c-u*.55+v*.31,c-u+v*.31],ink)
			arc(c,r*.79,-.91,.91,ink,weight*.79)
		_:
			dot(c, r*.32, ink)

func brand(at: Vector2, r: float, ink: Color) -> void:
	var u := Vector2.RIGHT * r
	var v := Vector2.DOWN * r
	var gap := r * 0.115
	for i in 3:
		var point := at + u * (i-1) * .644
		poly([point-u*.292-v*.79,point+u*.292-v*.79,point+u*.249+v*.02,
			point-u*.14+v*.52,point-u*.51+v*.52,point-u*.29+v*.02],ink)
	line(at-u*1.04-v,at+u*1.04-v,ink,gap)
	line(at-u*1.16+v*.77,at+u*.91+v*.77,ink,gap)
	line(at-u*.88+v*1.0,at+u*.66+v*1.0,ink,gap)
