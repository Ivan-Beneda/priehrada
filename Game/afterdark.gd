extends "res://berth.gd"
## Four upstream sites. Structural steel ends at the painted guard rail.
## Hanging contacts are well above the highest accessible crate.

const Watch := preload("res://watch.gd")
const LANTERN := Color("ffcb73")
const AQUA := Color("81ead8")
const ROSE := Color("ff6451")
const DOCK_RED := Color("c23b31")
const NIGHT_BLUE := Color("162741")
const LIGHTHOUSE := Vector3(-21.7, -4.25, -36.1)

func upstream() -> void:
	liquid.sheet(Vector3(0, -4.25, -25), Vector3.RIGHT * 97, Vector3.FORWARD * 134, Color.WHITE)
	var accent: Color = [GOLD, AQUA, ROSE, ORANGE][sector - 4]
	end_wall(accent)
	match sector:
		4: dry_dock()
		5: gallery_roof()
		6: viaduct()
		7: lighthouse()
	for i in 2:
		if Watch.SEQUENCES.has(sector * 2 + i):
			contacts(i)
	for side: int in [-1, 1]:
		for i in 7:
			var z := 2.7 - 9.0 * i
			var a := Vector3(side * 16.8, -4.2, z)
			var b := a + Vector3.UP * 5.34
			paint.tube(a, b, 0.309, NIGHT_BLUE, 10)
			paint.tube(b - Vector3.UP * 0.56, b, 0.322, ORANGE, 10)
			bright.tube(b, b + Vector3.UP * 0.185, 0.223, ROSE if side < 0 else AQUA, 10)

func contacts(yard: int) -> void:
	var z := -19.13 - 33.0 * yard
	girder(Vector3(-15, 6.42, z), Vector3(15, 6.42, z), 0.52, 0.24, STEEL, 28)
	for s: int in [-1, 1]:
		paint.box(14.78*s, 1.27, z, 0.423, 11.07, 0.413, LIP)
		paint.beam(Vector3(14.78*s, 3.19, z), Vector3(11.9*s, 6.4, z), 0.159, 0.19, GOLD)
	var watch := Watch.new()
	for i in 3:
		var c := watch.relay(i, yard)
		var front := c + Vector3.BACK * 0.31
		for s: int in [-1, 1]:
			paint.box(c.x + s*0.36, (6.34+c.y)*0.5, z, 0.095, 6.3-c.y, 0.16, STEEL)
		paint.tube(c - Vector3.BACK * 0.384, c, 0.67, BASE, 16, 0.81)
		paint.tube(c, front, 0.864, GOLD, 16)
		paint.tube(front, front + Vector3.BACK * 0.131, 0.79, NIGHT_BLUE, 16)
		for j in 8:
			var angle := TAU*j/8
			var at := front + Vector3(cos(angle)*0.82, sin(angle)*0.82, 0.023)
			paint.box(at.x, at.y, at.z, 0.079, 0.081, 0.11, PAPER)
		var unit := 0.0098
		stamp(front + Vector3(-0.299,-0.477,0.14), Vector3.RIGHT*unit, Vector3.UP*unit, i+1, PAPER)

func dry_dock() -> void:
	# Barge under a hinged jib. Cargo boxes are ribbed on the exposed side.
	for k in 2:
		var z := -9.83 - k*31.31
		shell.box(22.69, -1.11, z, 10.64, 6.48, 23.88, ASH)
		paint.box(22.69, 1.99, z, 10.9, 0.871, 23.69, NIGHT_BLUE)
		for j in 4:
			for level in (1 + (j + k) % 3):
				var mid := Vector3(20.6, 3.743 + 2.52*level, z + 8.13 - 5.45*j)
				var ink: Color = [VERMILION, TEAL, STEEL, GOLD][(j + level + k)%4]
				paint.block(mid, Vector3(3.83, 2.45, 5.36), ink)
				for s: int in [-1, 1]:
					paint.box(mid.x - 1.92, mid.y + s*1.14, mid.z, 0.15, 0.131, 5.33, NIGHT_BLUE)
					paint.box(mid.x - 1.93, mid.y, mid.z + s*2.59, 0.15, 2.41, 0.144, PIPE)
				for rib in range(-5,6):
					paint.box(mid.x - 1.966, mid.y, mid.z + 0.432*rib, 0.147, 2.14, 0.17, ink.lightened(0.13))
	for s: int in [-1, 1]:
		var z := -7.18 if s > 0 else -39.8
		var pivot := Vector3(s*20.8, 12.26, z)
		var top := pivot + Vector3(0, 9.44, 0)
		var tip := pivot + Vector3(-s*29.31, 3.72, 0)
		var weight := pivot + Vector3(s*6.6, -0.84, 0)
		shell.box(pivot.x, 0.68, z, 5.7, 10.03, 6.41, STONE)
		paint.tube(pivot - Vector3.UP*6.86, pivot, 1.73, LIP, 12, 1.2)
		paint.tube(pivot, pivot + Vector3.UP*1.43, 2.2, GOLD, 12)
		paint.block(weight - Vector3.UP*0.9, Vector3(3.6, 3.68, 3.63), ASH)
		for side: int in [-1, 1]:
			var offset := Vector3.BACK * side
			girder(tip + offset, weight + offset, 1.63, 0.24, ORANGE, 21)
			paint.beam(pivot + offset*1.79, top, 0.32, 0.37, GOLD)
			paint.beam(top, tip + offset, 0.088, 0.096, NIGHT_BLUE)
			paint.beam(top, weight + offset, 0.105, 0.118, NIGHT_BLUE)
			paint.beam(tip + offset*0.357, tip + offset*0.357 - Vector3.UP*5.61, 0.058, 0.063, NIGHT_BLUE)
		bright.box(top.x, top.y + 0.23, z, 0.35, 0.47, 0.37, ROSE)
		paint.block(tip - Vector3.UP*5.76, Vector3(1.23, 0.74, 1.1), GOLD)
		paint.block(pivot + Vector3(-s*1.81, 2.23, 0.28), Vector3(2.42,2.1,2.23), ORANGE)
		bright.box(pivot.x-s*1.81,pivot.y+2.36,z+1.41,2.09,0.98,0.081,LANTERN)
	tower(-18.69, -19.16, Vector3.RIGHT, 11.13, GOLD)
	pylons()

func gallery_roof() -> void:
	# Boiler gallery. Perforations between each rib admit a band of moonlight.
	for side: int in [-1,1]:
		var face := Vector3.RIGHT * -side
		shell.box(19.72*side, 2.8, -25, 4.93, 14.14, 71.4, ASH)
		paint.box(17.25*side, 5.2, -25, 0.32, 0.48, 71.39, GOLD)
		for i in 9:
			var z := 5.43 - i * 7.72
			var wall := Vector3(17.24*side, 2.81, z)
			var spring := Vector3(16.59*side, 9.37, z)
			var apex := Vector3(0, 16.39, z)
			var edge := spring.lerp(apex, 0.43) + Vector3.UP*1.48
			paint.box(spring.x, 2.46, z, 0.55, 14.56, 0.61, BASE)
			paint.beam(spring, edge, 0.52, 0.63, STEEL)
			paint.beam(edge, apex, 0.52, 0.63, STEEL)
			if i < 8:
				var d := Vector3.FORWARD*7.26
				if side > 0:
					paint.face(edge, edge+d, spring+d, spring, NIGHT_BLUE)
					paint.face(apex, apex+d, edge+d, edge, BASE)
				else:
					paint.face(spring, spring+d, edge+d, edge, NIGHT_BLUE)
					paint.face(edge, edge+d, apex+d, apex, BASE)
			glazing(wall + Vector3.UP*4.43 + Vector3.FORWARD*3.84, face, 6.31, 2.1, 5)
			var tube := wall + Vector3.FORWARD*3.84
			paint.tube(tube + face*0.23, tube + face*1.24, 2.29, TEAL, 16)
			paint.tube(tube + face*1.241, tube + face*1.33, 1.86, INK, 16)
			for k in 4:
				var stripe := tube + face*1.38 + Vector3.UP*(k-1.5)*0.68
				bright.box(stripe.x, stripe.y, stripe.z, 0.09, 0.126, 2.88-0.42*absf(k-1.5), AQUA)
			var lamp := edge - Vector3.UP * 2.43
			paint.beam(lamp, edge, 0.063, 0.069, INK)
			paint.tube(lamp, lamp + Vector3.UP*0.46, 0.63, GOLD, 12, 0.18)
			bright.tube(lamp - Vector3.UP*0.123, lamp, 0.539, LANTERN, 12)
	# Two separately labelled cut-outs. Left is the hydraulic ram, right a horn.
	for i in 2:
		var center: Vector3 = Watch.SWITCHES[i]
		var at := center + Vector3.UP*1.41
		var ink := AQUA if i == 0 else LANTERN
		paint.box(at.x, at.y, at.z, 1.69, 0.119, 1.29, INK)
		bright.box(at.x, at.y+0.12, at.z+0.49, 1.51, 0.114, 0.14, ink)
		if i == 0:
			for j in 3:
				var ram := at + Vector3((j-1)*0.464,0.1,0)
				paint.tube(ram, ram + Vector3.UP*0.514, 0.19, TEAL, 10)
				bright.tube(ram + Vector3.UP*0.51, ram + Vector3.UP*0.87, 0.132, AQUA, 10)
			paint.box(at.x, at.y+1.074, at.z, 1.58, 0.297, 0.43, BASE)
		else:
			var horn := at + Vector3.UP * 0.87
			paint.tube(at, horn, 0.127, STEEL, 10)
			paint.tube(horn - Vector3.BACK*0.33, horn + Vector3.BACK*0.51, 0.194, GOLD, 14, 0.51)
			bright.tube(horn + Vector3.BACK*0.51, horn + Vector3.BACK*0.57, 0.433, LANTERN, 14)
			paint.tube(horn + Vector3.BACK*0.571, horn + Vector3.BACK*0.69, 0.172, INK, 12)

func viaduct() -> void:
	for z: float in [-5.47, -47.67]:
		var peak := 24.62
		girder(Vector3(-17.41, peak-1.1, z), Vector3(17.41, peak-1.1, z), 1.98, 1.06, LIP, 16)
		girder(Vector3(-17.41, 10.13, z), Vector3(17.41, 10.13, z), 0.96, 0.51, VERMILION, 24)
		for s: int in [-1, 1]:
			var base := Vector3(s*17.67, -4.27, z)
			var high := Vector3(s*17.67, peak, z)
			shell.box(base.x, 0.1, z, 5.1, 8.79, 5.05, STONE)
			paint.tube(base, high, 1.76, VERMILION, 8, 1.19)
			paint.tube(high, high + Vector3.UP*0.531, 1.31, PAPER, 8)
			bright.tube(high + Vector3.UP*0.54, high + Vector3.UP*1.04, 0.293, ROSE, 8)
			var far := Vector3(19.24*s, -2.0, z + (20.0 if z > -26 else -20.0))
			paint.beam(high, far, 0.3, 0.3, INK)
	for s: int in [-1,1]:
		var old := Vector3.ZERO
		for i in 25:
			var f := i/24.0
			var p := Vector3(s*17.67, 7.38 + 17.24*pow(f*2.0-1.0, 2), -5.47 - 42.2*f)
			if i > 0:
				paint.beam(old, p, 0.23, 0.26, INK)
				bright.beam(old, p, 0.056, 0.296, LANTERN)
			if i%2 == 0:
				paint.box(p.x, p.y*0.5, p.z, 0.071, p.y, 0.083, PIPE)
			old = p
	tower(24.4, -26.0, Vector3.LEFT, 15.26, LIP)
	switchyard()

func lighthouse() -> void:
	var foot := LIGHTHOUSE
	var center := foot + Vector3.UP * 22.8
	for i in 6:
		var a := foot + Vector3.UP * (3.8*i)
		paint.tube(a, a+Vector3.UP*3.8, 4.4-0.36*i, PAPER if i%2 else DOCK_RED, 18, 4.04-0.36*i)
	paint.tube(center - Vector3.UP*0.51, center, 2.41, INK, 20, 3.33)
	paint.tube(center, center + Vector3.UP*0.31, 3.41, GOLD, 20)
	bright.tube(center + Vector3.UP*0.31, center + Vector3.UP*3.26, 1.89, LANTERN, 16)
	paint.tube(center + Vector3.UP*3.23, center + Vector3.UP*4.89, 2.64, VERMILION, 20, 0.23)
	paint.tube(center + Vector3.UP*4.84, center + Vector3.UP*6.37, 0.11, INK, 8)
	bright.tube(center + Vector3.UP*6.36, center + Vector3.UP*6.82, 0.19, ROSE, 8)
	for i in 16:
		var angle := TAU * i / 16.0
		var dir := Vector3(cos(angle), 0, sin(angle))
		var at := center + dir * 1.93
		paint.tube(at, at + Vector3.UP*3.37, 0.093, STEEL, 6)
		var next := center + Vector3(cos(angle+TAU/16.0),0,sin(angle+TAU/16.0))*3.23
		safety(center + dir * 3.23, next, INK)
	for i in 4:
		var z := -5.17 - 13.57*i
		var base := Vector3(24.6, 0, z)
		shell.box(base.x, 0.4, z, 13.1, 9.4, 12.76, ASH)
		paint.box(base.x, 5.12, z, 13.24, 0.592, 12.96, LIP)
		glazing(base + Vector3(-6.64, 2.46, 0), Vector3.LEFT, 10.1, 2.78, 6)
		paint.tube(base + Vector3.UP*5.2, base + Vector3.UP*14.63, 0.127, SALT, 8)
		bright.box(base.x, 14.69, z, 0.29, 0.49, 0.31, ROSE)
	tower(19.8, -18.51, Vector3.LEFT, 12.58, ORANGE)
