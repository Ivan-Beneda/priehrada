extends "res://patina.gd"
## Beyond the rails. The white spillway alternates with a machine hall,
## an overhead substation and a lower ferry berth.

func turbine_house() -> void:
	var s := high_wall
	# Lower river continues below both the work decks and the power house.
	liquid.sheet(Vector3(0, -4.25, -25), Vector3.RIGHT * 97, Vector3.FORWARD * 134, Color.WHITE)
	var front := -Vector3.RIGHT * s
	var ink := [VERMILION, TEAL, ORANGE, LIP][sector] as Color
	for i in range(-2, 8):
		var z := 3.0 - i * 10.1
		var h := 13.8 if sector != 2 else 9.2
		var x := 24.9 * s
		shell.box(x, h * 0.5 - 2.6, z, 4.82, h + 5.2, 1.94, STONE)
		shell.box(x - s * 1.65, 0.15, z, 3.88, 10.4, 2.48, ASH)
		paint.box(x - s * 1.77, h - 0.98, z, 1.23, 1.97, 2.08, ink)
		paint.box(x, h - 0.156, z, 5.4, 0.314, 2.34, INK)
		paint.box(x, h + 0.17, z, 4.79, 0.34, 2.117, STONE)
		paint.box(x - s * 3.6, 0.29, z, 0.16, 8.84, 0.24, STEEL)
		if i >= 7:
			continue
		var mid := Vector3(x, h - 0.53, z - 5.05)
		shell.box(x, mid.y, mid.z, 3.21, 1.08, 8.46, STONE)
		safety(mid + front * 1.29 + Vector3(0, 0.53, 4.26), mid + front * 1.29 + Vector3(0, 0.53, -4.26), ink)
		if (i + sector + 4) % 4 == 2 or sector == 1:
			# Stationary pressure tubes with expansion joints and insulated collars.
			shell.box(x + s * 2.3, h * 0.5 - 3.6, mid.z, 3.1, h + 3.6, 8.48, ASH)
			for j in 2:
				var upper := Vector3(x + s * 1.86, h - 1.77, mid.z + (j - 0.5) * 3.8)
				var lower := Vector3(x - s * 5.82, -4.58, upper.z)
				paint.tube(lower, upper, 1.76, TEAL if i % 2 else PIPE, 16)
				for k in range(1, 7):
					var t := k / 7.0
					paint.tube(lower.lerp(upper, t - 0.009), lower.lerp(upper, t + 0.009), 1.861, BASE, 16, -1, false)
				paint.tube(lower.lerp(upper, 0.68), lower.lerp(upper, 0.749), 1.809, PAPER, 16, -1, false)
		else:
			var width := Vector3.UP.cross(front) * 4.11
			var foot := Vector3(x - s * 5.99, -4.29, mid.z)
			var head := Vector3(x + s * 0.87, h - 2.21, mid.z)
			drops.face(foot - width, foot + width, head + width, head - width, Color.WHITE)
			paint.box(x + 1.05 * s, h - 1.97, mid.z, 0.68, 1.25, 8.63, BASE)
			for j in 4:
				var froth := foot + front * (0.32 + j * 0.43)
				bright.sheet(froth + Vector3.UP * 0.13, width * (1.0 - 0.119 * j), front * 0.16, Color("b7f4df"))
	# Operator tower set back from the rail.
	tower(19.03 * s, -15.7 if sector != 3 else -8.7, front, 15.18, ink)
	tower(18.86 * s, -48.9, front, 13.47, ink)
	end_wall(ink)
	if sector in [0, 1, 3]:
		gantry(-18.69 if sector != 1 else -11.2, 8.94, ORANGE if sector != 3 else GOLD)
	if sector in [1, 2]:
		gantry(-42.58, 9.28, STEEL if sector == 1 else ORANGE)
	if sector in [0, 2, 3]:
		pylons()
	if sector == 1:
		machine_hall()
	if sector == 2:
		switchyard()
	if sector == 3:
		pontoon()

func tower(x: float, z: float, face: Vector3, height: float, ink: Color) -> void:
	var at := Vector3(x, 0, z)
	shell.box(x, height * 0.5 - 3.0, z, 6.3, height + 6.0, 6.8, STONE)
	paint.box(x, 1.37, z, 6.41, 0.143, 6.89, INK)
	paint.box(x, 2.62, z, 6.49, 2.19, 6.92, ink)
	paint.box(x, height - 4.39, z, 6.57, 0.22, 7.11, BASE)
	paint.box(x, height - 4.18, z, 7.44, 0.26, 7.81, ASH)
	var top := at + Vector3.UP * (height - 2.58)
	glazing(top + face * 3.2, face, 6.87, 2.27, 5)
	glazing(top + Vector3.BACK * 3.45, Vector3.BACK, 6.39, 2.27, 5)
	glazing(top - Vector3.BACK * 3.45, Vector3.FORWARD, 6.39, 2.27, 5)
	paint.box(x, height - 0.74, z, 6.46, 0.48, 7.03, ink)
	paint.box(x, height, z, 7.38, 0.33, 7.94, INK)
	paint.box(x, height + 0.28, z, 7.33, 0.26, 7.86, PAPER)
	var sign_y := (height - 0.6) * 0.5
	number(at + face * 3.192 + Vector3.UP * sign_y, face, minf(4.09, height - 8.78), sector + 1, ink)
	var stile := at + Vector3(0, sign_y, 3.439)
	for k in range(-2, 3):
		var unit := stile + Vector3.RIGHT * k * 0.83
		paint.box(unit.x, unit.y, unit.z, 0.399, 3.12, 0.119, ink)
		paint.box(unit.x, unit.y, unit.z + 0.067, 0.259, 2.92, 0.08, BASE)
	var cable := at + Vector3.UP * (height + 0.39) + Vector3.BACK * 1.41
	paint.tube(cable, cable + Vector3.UP * 5.4, 0.088, INK, 7, 0.043)
	for i in 3:
		var arm := cable + Vector3.UP * (2.12 + i * 1.064)
		paint.beam(arm - Vector3.RIGHT * 1.61, arm + Vector3.RIGHT * 1.61, 0.052, 0.087, STEEL)
	bright.box(x, height + 5.89, z + 1.41, 0.157, 0.31, 0.157, GOLD)
	var line := at + face * 3.62 + Vector3.UP * (height - 4.03)
	safety(line + Vector3.BACK * 3.6, line - Vector3.BACK * 3.6, ink)
	ladder(at + face * 2.65 + Vector3.FORWARD * 3.67, height + 0.3, Vector3.RIGHT)

func end_wall(ink: Color) -> void:
	var front := Vector3.BACK
	for i in 2:
		var s := 2 * i - 1
		shell.box(9.43 * s, 2.59, -58.61, 12.62, 15.29, 4.87, STONE)
		paint.box(9.43 * s, 1.48, -56.14, 12.62, 2.96, 0.18, ink)
		glazing(Vector3(s * 10.31, 7.91, -56.14), front, 9.17, 2.41, 6)
		shell.box(s * 3.19, 2.13, -56.31, 0.56, 13.12, 0.72, ASH)
		paint.box(s * 2.76, 2.41, -56.27, 0.38, 4.81, 0.45, INK)
		for j in 5:
			paint.box(s * 2.76, 0.52 + j * 0.96, -56.01, 0.39, 0.37, 0.093, GOLD)
	shell.box(0, 7.73, -58.64, 6.89, 5.69, 4.89, STONE)
	paint.box(0, 5.07, -55.94, 6.89, 0.45, 0.42, INK)
	paint.box(0, 10.61, -58.59, 32.87, 0.72, 5.96, STEEL)
	number(Vector3(0, 7.94, -56.13), front, 3.82, 1 + sector, ink)
	bright.box(0, 4.97, -55.68, 3.09, 0.089, 0.154, PAPER)
	safety(Vector3(-16.29, 10.99, -55.88), Vector3(16.29, 10.99, -55.88), ink)
	# Behind the exit, a covered corridor catches the light from the river.
	shell.box(0, -0.32, -60.29, 6.31, 0.51, 9.96, SLAB)
	paint.box(0, 2.33, -63.29, 6.39, 4.91, 0.6, BASE)
	for j in 3:
		bright.box(0, 3.96, -57.11 - j * 2.38, 2.71, 0.09, 0.106, PAPER)
	# Rear dock and the folded maintenance ladder behind the starting point.
	shell.box(0, -1.73, 7.82, 29.7, 6.08, 4.86, ASH)
	for j in 6:
		paint.tube(Vector3(-11.21 + j * 4.47, 0.42, 8.73), Vector3(-11.21 + j * 4.47, 4.82, 8.73), 1.51, BASE, 12)
		paint.tube(Vector3(-11.21 + j * 4.47, 4.56, 8.73), Vector3(-11.21 + j * 4.47, 4.91, 8.73), 1.67, ORANGE, 12)

func gantry(z: float, top: float, ink: Color) -> void:
	for i in 2:
		var s := 2 * i - 1
		var x := 14.76 * s
		shell.box(x, -1.6, z, 2.71, 4.82, 5.86, ASH)
		paint.box(x, 0.91, z, 1.48, 0.53, 5.49, INK)
		for j in 2:
			var side := 2 * j - 1
			var foot := Vector3(x, 0.72, z + side * 2.14)
			var head := Vector3(x, top, z + side * 0.87)
			paint.beam(foot, head, 0.65, 0.41, ink)
			paint.beam(foot.lerp(head, 0.07), foot.lerp(head, 0.15), 0.681, 0.479, PAPER)
			paint.beam(foot.lerp(head, 0.23), foot.lerp(head, 0.27), 0.681, 0.479, PAPER)
		paint.box(x, top, z, 1.22, 0.69, 3.73, LIP)
		ladder(Vector3(x - s * 0.39, 0.21, z), top + 1.09, Vector3.BACK)
		girder(Vector3(-15.27, top + 0.2, z + s * 0.78), Vector3(15.27, top + 0.2, z + s * 0.78), 1.26, 0.36, ink, 19)
		paint.box(0, top + 0.89, z + s * 0.78, 31.52, 0.16, 0.49, PAPER)
	paint.box(0, top - 0.527, z, 31.74, 0.176, 2.89, INK)
	safety(Vector3(-15.4, top + 1.0, z + 0.79), Vector3(15.4, top + 1.0, z + 0.79), ink, 0.87)
	# Balanced hook, pulley ropes and glass cab.
	var lead := -6.73 * high_wall
	paint.box(lead, top - 0.756, z, 3.77, 0.58, 2.76, GOLD)
	paint.box(lead - 1.34, top - 1.83, z + 0.93, 1.58, 1.94, 1.73, GOLD)
	glazing(Vector3(lead - 1.34, top - 1.736, z + 1.86), Vector3.BACK, 1.41, 1.16, 2, INK)
	for i in 2:
		var x := lead + 0.81 + i * 0.51
		paint.box(x, top - 2.08, z, 0.047, 2.79, 0.047, INK)
	paint.box(lead + 1.066, top - 3.37, z, 1.124, 0.68, 0.62, LIP)
	for i in 3:
		paint.block(Vector3(lead + 0.733 + i * 0.331, top - 3.37, z + 0.318), Vector3(0.155, 0.58, 0.043), GOLD, Basis(Vector3.BACK, -0.46))
	var hook := Vector3(lead + 1.066, top - 3.65, z)
	paint.beam(hook, hook - Vector3.UP * 0.642, 0.169, 0.153, INK)
	paint.beam(hook - Vector3.UP * 0.642, hook + Vector3(0.382, -0.513, 0), 0.169, 0.153, INK)

func pylons() -> void:
	var side := -high_wall
	var prior := Vector3.ZERO
	for i in 5:
		var x := side * (47.41 + sin(i * 1.14) * 3.58)
		var z := 18.46 - 27.54 * i
		var hub := Vector3(x, -5.0, z)
		var top := hub + Vector3.UP * (22.68 + sin(i * 1.63) * 2.17)
		for s: int in [-1, 1]:
			var a := hub + Vector3.RIGHT * s * 2.98
			var b := top + Vector3.RIGHT * s * 0.48
			paint.beam(a, b, 0.19, 0.226, STEEL)
			for j in 8:
				var p := a.lerp(b, j / 8.0)
				var q := a.lerp(b, (j + 1) / 8.0)
				q.x = x - (q.x - x)
				paint.beam(p, q, 0.114, 0.106, STEEL)
		for j in 3:
			var crosspiece := top - Vector3.UP * j * 2.28
			paint.box(x, crosspiece.y, z, 10.77 - j * 1.38, 0.241, 0.211, INK)
			for s: int in [-1, 1]:
				var offset := Vector3(s * (5.03 - j * 0.69), -j * 2.28, 0)
				paint.box(x + offset.x, crosspiece.y + 0.38, z, 0.184, 0.72, 0.191, PAPER)
				if i == 0:
					continue
				var line := prior + offset + Vector3.UP * 0.74
				for k in range(1, 9):
					var v := k / 8.0
					var end := prior.lerp(top, v) + offset + Vector3.UP * (0.74 - 1.57 * sin(v * PI))
					paint.beam(line, end, 0.033, 0.033, INK)
					line = end
		prior = top

func machine_hall() -> void:
	var x := -18.85 * high_wall
	var front := Vector3.RIGHT * high_wall
	shell.box(x, 2.58, -26.36, 8.36, 15.06, 68.7, STONE)
	paint.box(x, 1.29, -26.36, 8.43, 2.58, 68.9, TEAL)
	paint.box(x, 10.28, -26.36, 9.46, 0.75, 69.64, INK)
	for i in 8:
		var at := Vector3(x, 6.5, 3.16 - i * 8.53)
		glazing(at + front * 4.25, front, 7.41, 4.72, 5, STEEL)
		paint.block(at + front * 4.39 + Vector3.BACK * 4.09, Vector3(0.56, 9.3, 0.618), STONE)
		if i % 2:
			var fan := at + Vector3.UP * 3.93
			paint.tube(fan, fan + Vector3.UP * 1.63, 1.84, TEAL, 12, 1.47)
			paint.tube(fan + Vector3.UP * 1.43, fan + Vector3.UP * 1.79, 1.58, SALT, 12)
	for i in 4:
		var z := 3.46 - i * 15.31
		girder(Vector3(-20, 10.8, z), Vector3(23, 10.8, z), 1.21, 0.32, STEEL, 23)
		paint.tube(Vector3(-19, 11.9, z), Vector3(24, 11.9, z), 0.46, ORANGE, 9)

func switchyard() -> void:
	for i in 7:
		var x := -19.3 * high_wall
		var z := 4.1 - i * 9.1
		shell.box(x, -1.69, z, 7.91, 4.17, 7.84, ASH)
		paint.box(x, 2.53, z, 4.39, 4.8, 5.09, PIPE)
		for j in 13:
			paint.box(x, 2.76, z - 2.46 + j * 0.403, 4.781, 3.29, 0.151, BASE)
		for j in 3:
			var mid := Vector3(x, 4.98, z - 1.42 + j * 1.42)
			paint.tube(mid, mid + Vector3.UP * 2.3, 0.137, STEEL, 7)
			for k in 6:
				paint.tube(mid + Vector3.UP * (0.31 + k * 0.297), mid + Vector3.UP * (0.481 + k * 0.297), 0.41, ASH, 8, 0.22, false)
			paint.tube(mid + Vector3.UP * 1.9, mid + Vector3.UP * 2.46, 0.214, ORANGE, 8)

func pontoon() -> void:
	var x := -21.2 * high_wall
	shell.box(x, -4.02, -14.1, 11.8, 1.81, 43.68, ASH)
	paint.box(x, -3.08, -14.1, 11.85, 0.23, 43.73, INK)
	for i in 10:
		var z := 6.76 - i * 4.39
		paint.box(x, -2.91, z, 11.76, 0.215, 4.32, SLAB)
		paint.tube(Vector3(x - high_wall * 4.97, -3.1, z), Vector3(x - high_wall * 4.97, -1.56, z), 0.29, ORANGE, 8)
