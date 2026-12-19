extends "res://lockhouse.gd"
## The upper works are split by two channels. The final berth is open to
## the reservoir and the landing stage follows the same edges as Dock.

const TIMBER := Color("bd8259")
const PLANK := Color("cd9a6d")
const VARNISH := Color("915338")
const MOSS := Color("486755")
const LIME := Color("c4d2b1")

func quay(x: float, start: float, finish: float, w: float, thin := false) -> void:
	var z := (start + finish) * 0.5
	var d := start - finish
	shell.box(x, -0.462, z, w, 0.924, d, ASH if thin else SLAB)
	paint.box(x, -0.413, z, w + 0.06, 0.29, d + 0.03, BASE)
	paint.box(x, -0.19, z, w + 0.02, 0.079, d + 0.02, GOLD)
	if thin:
		paint.box(x, -1.02, z, w * 0.89, 0.24, d * 1.01, INK)
		return
	var count := ceili(w / 6.0)
	for i in count:
		var post := x + w * ((i + 0.5) / count - 0.5)
		shell.box(post, -3.1, z, 2.26, 4.65, d - 0.38, ASH)
		paint.box(post, -3.3, z, 2.31, 0.54, d - 0.29, TEAL)

func lane(x: float, start: float, finish: float, ink: Color, h := 0.0) -> void:
	var mid := Vector3(x, h + 0.018, (start + finish) / 2.0)
	for s: int in [-1, 1]:
		etch.sheet(mid + Vector3.RIGHT * s * 1.49, Vector3.RIGHT * 0.068, Vector3.FORWARD * (start - finish) * 0.5, ink)
	arrow(Vector3(x, h + 0.017, start - 1.1), Vector3.FORWARD, 0.73, ink)

func barrier(i: int, x: float) -> void:
	var z := Dock.SOUTH if i == 0 else Dock.NORTH
	var ink := GOLD if sector == 2 else PAPER
	for s: int in [-1, 1]:
		var edge := x + Dock.WIDTH * s
		safety(Vector3(13.91 * s, 0, z), Vector3(edge, 0, z), ink)
		paint.box(edge, 0.638, z, 0.178, 1.27, 0.181, BASE)
		bright.box(edge, 1.26, z, 0.199, 0.216, 0.21, GOLD)
	for j in 9:
		var centre := x + (j - 4.0) * 0.51
		etch.sheet(Vector3(centre, 0.019, z + (0.44 if i == 0 else -0.44)), Vector3.RIGHT * 0.103, Vector3.FORWARD * 0.36, ORANGE)

func gallery(i: int, model: Dock) -> void:
	var z := -33.0 * i
	var s := signf(model.stations[i].x)
	var start := Dock.FOYER if i == 0 else Dock.NORTH
	var finish := Dock.SOUTH if i == 0 else Dock.END
	var high := Dock.LOOP * s
	var low := -high
	quay(0, start, z - 8.0, 27.96)
	quay(0, z - 13.5, finish, 27.96)
	quay(low, z - 8.0, z - 13.5, 2.0 * Dock.SPAN, true)
	for x: float in [low, high]:
		var at := Vector3(x, 0.015, z + 1.55)
		arrow(at, Vector3.FORWARD, 0.98, GOLD if x == high else TEAL)
		for edge: int in [-1,1]:
			var rail := x + Dock.SPAN * edge
			if x == high:
				safety(Vector3(rail, 0, z - 1.0), Vector3(rail, Dock.HEIGHT, z - 8.0), GOLD)
				safety(Vector3(rail, Dock.HEIGHT, z - 8.0), Vector3(rail, Dock.HEIGHT, z - 17.87), GOLD)
				girder(Vector3(rail, 2.46, z - 7.97), Vector3(rail, 2.46, z - 18.9), 0.73, 0.16, TEAL, 11)
				for depth: float in [8.44, 14.19, 18.32]:
					var anchor := Vector3(rail, 2.22, z - depth)
					paint.box(rail, -1.17, anchor.z, 0.44, 6.58, 0.43, TEAL)
					paint.box(rail, 1.85, anchor.z, 0.53, 0.33, 0.57, PAPER)
			else:
				safety(Vector3(rail, 0, z - 8.0), Vector3(rail, 0, z - 13.5), BASE)
	for side: int in [-1, 1]:
		var edge := 13.91 * side
		safety(Vector3(edge, 0, start), Vector3(edge, 0, z - 8), GOLD)
		safety(Vector3(edge, 0, z - 13.5), Vector3(edge, 0, finish), GOLD)
		for limit: float in [8.0, 13.5]:
			safety(Vector3((Dock.LOOP + Dock.SPAN) * side, 0, z - limit), Vector3(edge, 0, z - limit), GOLD)
	for limit: float in [8.0, 13.5]:
		var to := Dock.LOOP - Dock.SPAN
		safety(Vector3(-to, 0, z - limit), Vector3(to, 0, z - limit), ORANGE)
		for j in range(-7, 8):
			paint.box(j * 0.78, -0.141, z - limit, 0.43, 0.24, 0.041, ORANGE)
	# Tall switchgear stands clear of both crossings. Nothing hangs above
	# the player below jump height, even on the gallery.
	for edge: int in [-1, 1]:
		var x := 14.83 * edge
		var point := Vector3(x, -4.5, z - 10.74)
		paint.tube(point, point + Vector3.UP * 21, 0.68, PIPE, 10, 0.31)
		for j in 5:
			var base := point + Vector3.UP * (10.3 + j * 2.17)
			paint.tube(base, base + Vector3.UP * 0.69, 0.62, ORANGE if j % 2 else PAPER, 10)
		for j in 3:
			var crosspiece := point + Vector3.UP * (17.43 + j * 1.44)
			paint.box(x, crosspiece.y, point.z, 0.36, 0.21, 8.17, INK)
			for k: int in [-1, 1]:
				var head := crosspiece + Vector3.BACK * k * (3.74 - 1.04 * j)
				paint.box(head.x, head.y + 0.46, head.z, 0.177, 0.93, 0.186, STEEL)
				if edge == 1:
					var last := head + Vector3.UP * 0.91
					for n in range(1, 15):
						var t := n / 14.0
						var b := Vector3(x * (1.0 - t * 2), head.y + 0.91 - 1.51 * sin(PI * t), head.z)
						paint.beam(last, b, 0.061, 0.059, INK)
						last = b
	if i == 0:
		safety(Vector3(13.91, 0, start), Vector3(-13.91, 0, start), STEEL)
	lane(high, z - 8.26, z - 15.61, GOLD, Dock.HEIGHT)
	lane(low, z - 6, z - 13.96, TEAL)
	barrier(i, model.gap_x)

func marina() -> void:
	liquid.sheet(Vector3(0, -4.25, -25), Vector3.RIGHT * 97, Vector3.FORWARD * 134, Color.WHITE)
	pontoon()
	# Ferry pavilion. A gabled waiting hall, flags and a flash of red at the
	# channel entrance replace the spillway wall.
	for i in 2:
		var x := 21.3
		var z := -9.0 - i * 31.7
		shell.box(x, -2.29, z, 9.84, 5.12, 21.4, STONE)
		shell.box(x, 3.2, z, 8.34, 6.42, 19.68, PAPER)
		paint.box(x, 1.14, z, 8.42, 2.29, 19.78, VERMILION)
		paint.box(x, 6.51, z, 9.55, 0.417, 21.13, INK)
		glazing(Vector3(x - 4.21, 4.29, z), Vector3.LEFT, 18.42, 3.12, 10)
		glazing(Vector3(x, 4.29, z + 9.92), Vector3.BACK, 7.32, 3.12, 4)
		for side: int in [-1, 1]:
			var mid := Vector3(x + side * 2.46, 7.47, z)
			paint.block(mid, Vector3(5.33, 0.34, 21.27), LIP, Basis(Vector3.BACK, -side * 0.31))
			for j in 11:
				paint.block(mid + Vector3(0, 0.18, 10.51 - 2.1 * j), Vector3(5.39, 0.093, 0.09), VERMILION, Basis(Vector3.BACK, -side * 0.31))
		for j in 4:
			paint.box(x - 4.81, 3.23, z - 8.87 + j * 5.92, 0.29, 6.47, 0.42, BASE)
	for i in 2:
		var x := -20.71 if i == 0 else 17.76
		var z := -47.2 if i == 0 else -61.9
		var h := 16.8 if i == 0 else 11.36
		var foot := Vector3(x, -4.74, z)
		paint.tube(foot, foot + Vector3.UP * 3.9, 4.1, STEEL, 14, 3.61)
		foot.y = -1
		for j in 5:
			var a := foot + Vector3.UP * j * h / 5
			paint.tube(a, a + Vector3.UP * h / 5, 2.61 - 0.236 * j, CARMINE if j % 2 else PAPER, 16, 2.61 - 0.236 * (j + 1))
		var top := foot + Vector3.UP * h
		paint.tube(top, top + Vector3.UP * 0.456, 2.42, INK, 16)
		bright.tube(top, top + Vector3.UP * 2.37, 1.39, Color("ffed8f"), 12)
		for j in 12:
			var a := top + Vector3(cos(j * TAU / 12), 0, sin(j * TAU / 12)) * 1.42
			paint.tube(a, a + Vector3.UP * 2.31, 0.072, INK, 6)
		paint.tube(top + Vector3.UP * 2.31, top + Vector3.UP * 3.68, 2.16, CARMINE, 16, 0.26)
		paint.tube(top + Vector3.UP * 3.51, top + Vector3.UP * 5.63, 0.068, STEEL, 6)
	# Triangular regatta pennants hung on a catenary.
	for i in 3:
		var z := -9.27 - 21.31 * i
		for side: int in [-1, 1]:
			var moor := Vector3(15.07 * side, -5.0, z)
			paint.tube(moor, moor + Vector3.UP * 16.43, 0.24, BASE, 9, 0.084)
			bright.tube(moor + Vector3.UP * 16.43, moor + Vector3.UP * 16.78, 0.15, GOLD, 7)
		var prev := Vector3(-15.07, 11.02, z)
		for j in range(1, 25):
			var t := j / 24.0
			var a := Vector3(30.14 * t - 15.07, 11.02 - 2.11 * sin(t * PI), z)
			var mid := (a + prev) * 0.5
			paint.beam(prev, a, 0.046, 0.047, STEEL)
			var ink: Color = [GOLD, CARMINE, TEAL, PAPER][(i+j)%4]
			etch.tri(prev.lerp(mid, 0.14), a.lerp(mid, 0.14), mid + Vector3(0.172, -1.06, 0.419 + sin(j) * 0.27), ink)
			prev = a
	# The final pump has no lift. Leave an uninterrupted view over the lake.
	for s: int in [-1, 1]:
		var x := 10.21 * s
		shell.box(x, -1.92, -57.09, 6.47, 6.37, 2.05, STONE)
		paint.box(x, 1.28, -57.12, 6.67, 0.37, 2.14, BASE)
		for j in 3:
			var post := Vector3(x - 2.21 + j * 2.21, 1.46, -57.19)
			paint.tube(post, post + Vector3.UP * 1.37, 0.33, CARMINE, 8)
			paint.tube(post + Vector3.UP * 1.31, post + Vector3.UP * 1.53, 0.48, INK, 8)
	# A rescue launch shed on the opposite bank.
	for i in 4:
		var x := -20.81 + i * 12.21
		shell.box(x, -3.24, -98.47, 11.98, 3.71, 8.86, ASH)
		paint.box(x, 0.46, -98.47, 10.21, 4.63, 8.15, VERMILION if i % 2 else TEAL)
		glazing(Vector3(x, 1.23, -94.34), Vector3.BACK, 8.91, 1.53, 4)
		paint.box(x, 2.84, -98.47, 10.98, 0.44, 9.32, INK)

func wharf(i: int, model: Dock) -> void:
	var start := -5.98 if i == 0 else Dock.NORTH
	var finish := Dock.SOUTH if i == 0 else Dock.END
	quay(0, start, finish, 27.94)
	if i == 0:
		quay(0, Dock.FOYER, start, Dock.JETTY * 2)
		for j in 23:
			var z := Dock.FOYER - (j + 0.5) * (Dock.FOYER - start) / 23
			paint.box(0, -0.042, z, Dock.JETTY * 2, 0.099, 0.444, TIMBER if (3 * j % 5) > 2 else PLANK)
		safety(Vector3(-Dock.JETTY, 0, Dock.FOYER), Vector3(Dock.JETTY, 0, Dock.FOYER), PAPER)
		lane(0, Dock.FOYER - 1.1, start - 6.3, PAPER)
	else:
		safety(Vector3(-13.91, 0, finish), Vector3(13.91, 0, finish), PAPER)
		# Mooring ring and compass rose on the open apron.
		var at := Vector3(0, 0.011, -46.4)
		for j in 32:
			var x := Vector3(cos(TAU * j / 32), 0, sin(TAU * j / 32))
			var y := Vector3(-x.z, 0, x.x)
			etch.sheet(at + x * 5.08, y * 0.37, x * (0.19 if j % 4 else 0.43), PAPER)
			if j % 4 == 0:
				var ink := VERMILION if j % 8 == 0 else BASE
				var head := at + x * (4.38 if j % 8 == 0 else 2.78)
				etch.tri(at + x * 0.91 - y * 0.61, at + x * 0.62, head, ink)
				etch.tri(at + x * 0.91 + y * 0.61, at + x * 0.62, head, PAPER)
	for s: int in [-1, 1]:
		var edge := 13.91 * s
		safety(Vector3(edge, 0, start), Vector3(edge, 0, finish), PAPER)
		if i == 0:
			safety(Vector3(edge, 0, start), Vector3(Dock.JETTY * s, 0, start), PAPER)
			safety(Vector3(Dock.JETTY * s, 0, Dock.FOYER), Vector3(Dock.JETTY * s, 0, start), VERMILION)
		for j in 4:
			var moor := Vector3(edge, 0, start - 1.69 - j * (start - finish - 2.1) / 4.0)
			paint.tube(moor - Vector3.UP * 5.43, moor + Vector3.UP * 1.32, 0.234, STEEL, 9)
			paint.tube(moor + Vector3.UP * 1.32, moor + Vector3.UP * 1.47, 0.318, INK, 9)
			paint.tube(moor + Vector3.UP * 1.03, moor + Vector3.UP * 1.26, 0.237, GOLD, 9)
			lifebuoy(moor + Vector3.UP * 0.81 - Vector3.RIGHT * 0.224 * s)
	barrier(i, model.gap_x)

func lifebuoy(at: Vector3) -> void:
	var prior := at + Vector3.UP * 0.411
	for j in range(1, 17):
		var cur := at + Vector3(0, cos(j * TAU / 16), sin(j * TAU / 16)) * 0.411
		paint.beam(prior, cur, 0.163, 0.17, PAPER if j % 4 == 2 else ORANGE)
		prior = cur
