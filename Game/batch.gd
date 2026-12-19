extends RefCounted
## A small mesh press for static architectural details. Clockwise indices,
## shared vertices within a face, one surface per material for the whole yard.

var points := PackedVector3Array()
var normals := PackedVector3Array()
var paint := PackedColorArray()
var index := PackedInt32Array()
var tex := PackedVector2Array()

func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ink: Color, uv_scale := Vector2.ONE) -> void:
	var n := (b - a).cross(c - a).normalized()
	var i := points.size()
	points.append(a)
	points.append(b)
	points.append(c)
	points.append(d)
	for j in 4:
		normals.append(n)
		paint.append(ink)
	tex.append(Vector2.ZERO)
	tex.append(Vector2(uv_scale.x, 0))
	tex.append(uv_scale)
	tex.append(Vector2(0, uv_scale.y))
	index.append(i)
	index.append(i + 2)
	index.append(i + 1)
	index.append(i)
	index.append(i + 3)
	index.append(i + 2)

func tri(a: Vector3, b: Vector3, c: Vector3, ink: Color) -> void:
	var n := (b - a).cross(c - a).normalized()
	var i := points.size()
	points.append(a)
	points.append(b)
	points.append(c)
	for j in 3:
		normals.append(n)
		paint.append(ink)
		tex.append(Vector2.ZERO)
	index.append(i)
	index.append(i + 2)
	index.append(i + 1)

func sheet(p: Vector3, a: Vector3, b: Vector3, ink: Color) -> void:
	face(p - a - b, p + a - b, p + a + b, p - a + b, ink)

func block(pos: Vector3, size: Vector3, ink: Color, axes := Basis.IDENTITY) -> void:
	var w := axes.x * size.x * 0.5
	var h := axes.y * size.y * 0.5
	var d := axes.z * size.z * 0.5
	sheet(pos + d, w, h, ink)
	sheet(pos - d, -w, h, ink)
	sheet(pos + w, -d, h, ink)
	sheet(pos - w, d, h, ink)
	sheet(pos + h, w, -d, ink)
	sheet(pos - h, w, d, ink)

func box(x: float, y: float, z: float, w: float, h: float, d: float, ink: Color) -> void:
	block(Vector3(x, y, z), Vector3(w, h, d), ink)

func beam(a: Vector3, b: Vector3, width: float, thick: float, ink: Color) -> void:
	var side := Vector3.RIGHT if absf((b - a).normalized().y) > 0.99 else Vector3.UP
	var axes := Basis.looking_at(b - a, side)
	block((a + b) * 0.5, Vector3(width, thick, a.distance_to(b)), ink, axes)

func tube(a: Vector3, b: Vector3, radius: float, ink: Color, sides := 12, end_radius := -1.0, sealed := true) -> void:
	var end := radius if end_radius < 0 else end_radius
	var w := (b - a).normalized()
	var u := w.cross(Vector3.UP if absf(w.y) < 0.99 else Vector3.RIGHT).normalized()
	var v := w.cross(u)
	var prev := u
	for j in range(1, sides + 1):
		var angle := TAU * j / sides
		var edge := u * cos(angle) + v * sin(angle)
		face(a + prev * radius, a + edge * radius, b + edge * end, b + prev * end, ink)
		if sealed:
			tri(a, a + edge * radius, a + prev * radius, ink)
			tri(b, b + prev * end, b + edge * end, ink)
		prev = edge

func build(parent: Node3D, material: Material, title: String, shadows := true) -> MeshInstance3D:
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = paint
	arrays[Mesh.ARRAY_TEX_UV] = tex
	arrays[Mesh.ARRAY_INDEX] = index
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var display := MeshInstance3D.new()
	display.name = title
	display.mesh = mesh
	display.material_override = material
	if not shadows:
		display.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(display)
	return display
