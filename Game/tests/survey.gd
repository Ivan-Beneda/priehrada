extends SceneTree

const Patrol := preload("res://patrol.gd")
const River := preload("res://river.gd")

var p := Patrol.new()
var scene := River.new()
var out := OS.get_environment("PRIEHRADA_OUT")

func _initialize() -> void:
	call_deferred("start")

func picture(label: String) -> void:
	scene.show_frame(p, 0.016)
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var path := out.path_join(label + ".png")
	if FileAccess.file_exists(path) or image.save_png(path) != OK or Image.load_from_file(path).get_size() != image.get_size():
		quit(1)
	print("PRIEHRADA ", label, " draws ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), " triangles ", Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))

func start() -> void:
	var args := OS.get_cmdline_user_args()
	p.voyage()
	root.add_child(scene)
	scene.fine = not args.has("simple")
	for i in (1 if args.has("quick") else 4):
		if i > 0:
			p.enter(i, 0)
		scene.view = 1
		await picture("title" + str(i))
		scene.view = 0
		await picture("start" + str(i))
		p.boots = Vector3(-6, 0, -14)
		p.yaw = 0.67
		await picture("valve" + str(i))
		p.enter(i, 1, true)
		p.boots = Vector3(0, 0, -35.2)
		p.pitch = 0.14
		await picture("machines" + str(i))
	scene.view = 2
	await picture("bridge")
	p.state = Patrol.ARRIVAL
	scene.view = 0
	p.ending_time = 3.6
	await picture("ferry")
	print("PRIEHRADA survey true")
	quit(0)
