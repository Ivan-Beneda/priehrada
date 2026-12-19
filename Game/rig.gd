extends RefCounted
## Rigid mechanical animation. Pivots match the editable Blender collection.

const Patrol := preload("res://patrol.gd")
const BLUEPRINTS := {
	"induktor": preload("res://models/induktor.glb"),
	"vazka": preload("res://models/vazka.glb"),
	"raja": preload("res://models/raja.glb"),
	"rak": preload("res://models/rak.glb"),
	"karusel": preload("res://models/karusel.glb"),
	"rozvadzac": preload("res://models/rozvadzac.glb"),
	"boja": preload("res://models/boja.glb"),
	"prievoz": preload("res://models/prievoz.glb")
}

var root: Node3D
var shell := ShaderMaterial.new()
var lens := ShaderMaterial.new()
var pieces := {}
var origins := {}
var type: String

func _init(parent: Node3D, blueprint: String) -> void:
	type = blueprint
	var held := blueprint == "induktor"
	shell.shader = preload("res://shaders/induktor.gdshader") if held else preload("res://shaders/gear.gdshader")
	lens.shader = preload("res://shaders/gear.gdshader")
	lens.set_shader_parameter("lamp", true)
	root = BLUEPRINTS[blueprint].instantiate()
	parent.add_child(root)
	var meshes := root.find_children("*", "MeshInstance3D", true, false)
	if root is MeshInstance3D:
		meshes.push_front(root)
	for part in meshes:
		var tag := str(part.name)
		pieces[tag] = part
		origins[tag] = part.position
		part.material_override = lens if tag.ends_with("Eye") else shell
		if held:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.extra_cull_margin = 1.9

func machine(m: Patrol.Machine) -> void:
	root.position = m.pos
	var rot := atan2(m.facing.x, m.facing.z)
	var look := clampf(-m.facing.y, -0.5, 0.5)
	var bump := sin(m.age * 17.1) * 0.079 if m.stagger > 0 else 0.0
	root.rotation = Vector3(look + bump, rot, -m.slope)
	var spin := m.turn
	match m.role:
		0:
			pieces.VazkaFan0.rotation.y = spin * 4.6
			pieces.VazkaFan1.rotation.y = -spin * 4.6
		1:
			pieces.RajaFan0.rotation.z = spin * 3.92
			pieces.RajaFan1.rotation.z = -spin * 3.92
			var fin := 0.17 * sin(m.age * 4.11) - 0.25 * m.wind
			pieces.RajaWing0.rotation.z = fin
			pieces.RajaWing1.rotation.z = -fin
		2:
			pieces.RakFan0.rotation.y = spin * 4.65
			pieces.RakFan1.rotation.y = -spin * 4.65
			for i in 2:
				var s := 2 * i - 1
				var tag := "RakShield" + str(i)
				pieces[tag].rotation.y = -s * (1.0 - m.tint) * 1.09
				pieces[tag].position = origins[tag] + Vector3.RIGHT * s * (0.418 - m.tint * 0.494)
			shell.set_shader_parameter("locked", m.tint)
		3:
			pieces.KingFan0.rotation.y = spin * 3.12
			pieces.KingFan1.rotation.y = -spin * 3.12
			pieces.Crown.rotation.z = -spin * 0.15
			var sway := sin(m.age * 2.37) * 0.21 + m.wind * 0.51
			pieces.Claw0.rotation.z = -sway
			pieces.Claw1.rotation.z = sway
	shell.set_shader_parameter("charge", m.wind)
	lens.set_shader_parameter("charge", m.wind)
	shell.set_shader_parameter("struck", m.hurt / 0.132)

func tool(p: Patrol, t: float, aspect: float) -> void:
	var motion := 0.0 if p.reduced else 1.0
	var fire := p.trigger / Patrol.HOLD
	var vent := sin(p.hot / Patrol.VENT * PI)
	var charge := minf(1, p.shield_time * 7.6) if p.guard else 0.0
	var breathe := sin(t * 2.16) * 0.0028
	var bob := cos(p.gait * 2.0) * p.sway * 0.0084
	var weave := sin(p.gait) * p.sway * 0.011 + p.lean * 0.008
	var dip := p.landing * 0.078 + clampf(-p.velocity.y * 0.002, -0.021, 0.017)
	var kick := fire * fire * 0.038
	var service := sin(p.dial * PI) if p.servicing else 0.0
	var fraction := smoothstep(0.39, 1.44, aspect)
	var x := lerpf(0.149, 0.295, fraction)
	root.position = Vector3(x - charge * 0.038 + weave * motion, lerpf(-0.299, -0.223, fraction) - service * 0.254 + (bob + breathe - dip) * motion, -0.185 + kick * motion)
	root.rotation = Vector3(0.022 + kick * 0.88 * motion + vent * 0.095, 0.036 + (0.012 * p.lean + vent * 0.19) * motion, (weave * 1.87 - 0.211 * vent) * motion)
	pieces.Dial.rotation.z = deg_to_rad(126 - p.heat * 2.52)
	pieces.Armature.rotation.z = (t * 0.68 + p.heat * 0.026 + charge * t * 1.94) * motion
	pieces.Collar.position = origins.Collar + Vector3.BACK * (vent * 0.084 + fire * 0.036)
	for i in 2:
		var tag := "Fin" + str(i)
		var s := i * 2 - 1
		pieces[tag].rotation.y = -s * (charge * 0.84 + vent * 0.47)
		pieces[tag].position = origins[tag] + Vector3.RIGHT * s * (charge * 0.091 + vent * 0.027)
	shell.set_shader_parameter("heat", p.heat / 100)
	shell.set_shader_parameter("return_power", charge)
	shell.set_shader_parameter("spark", fire)
	shell.set_shader_parameter("snug", lerpf(0.85, 1.0, fraction))

func valve(setting: float) -> void:
	pieces.Wheel.rotation.z = setting * -TAU * 1.27
	shell.set_shader_parameter("active", setting)

func remove() -> void:
	if is_instance_valid(root):
		root.visible = false
		root.queue_free()
