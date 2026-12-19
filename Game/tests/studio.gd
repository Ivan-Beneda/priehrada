extends SceneTree
## Capture the real scene and each menu at the chosen dimensions.
## No user file is touched. PRIEHRADA_OUT must be an existing empty destination.

const Game := preload("res://main.gd")
const Pilot := preload("res://pilot.gd")
const Patrol := preload("res://patrol.gd")
const Tick := 1.0 / 60.0

var app := Game.new()
var pilot := Pilot.new()
var folder := OS.get_environment("PRIEHRADA_OUT")
var args := OS.get_cmdline_user_args()
var failed := 0
var count := 0

func _initialize() -> void:
	run.call_deferred()

func photo(label: String) -> void:
	app.ui.overflow = 0
	app.display(Tick)
	await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	var where := folder.path_join(label+".png")
	if FileAccess.file_exists(where) or pic.save_png(where) != OK or Image.load_from_file(where).get_size() != pic.get_size():
		failed += 1
	var hud := app.ui
	if hud.overflow != 0:
		print("PRIEHRADA layout failed ", label," ",hud.overflow)
		failed +=1
	for box in hud.hit_boxes:
		if box.position.y < 0 or box.end.y > hud.h or box.size.y < 33.0:
			print("PRIEHRADA menu item ",label," too small or clipped ",box)
			failed+=1
	count+=1

func fly(to: int) -> void:
	while pilot.age < to and app.ui.page == "play":
		pilot.poll(app.p)
		app.tick(pilot.direction,pilot.rotation,pilot.actions,pilot.age >= to-23)
		if pilot.age > to-23:
			app.display(Tick)

func run() -> void:
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	app.manual = true
	app.helm.touch = args.has("touch")
	app.cfg.detail = not args.has("eco")
	app.cfg.large = args.has("large")
	root.add_child(app)
	if app.cfg.allowed:
		quit(2)
		return
	await photo("title")
	if not args.has("quick"):
		for page in ["guide","tips","options","display","access","controls","audio","walk_keys","tool_keys"]:
			app.change(page)
			await photo(page)
		app.change("title")
	app.invoke("start")
	await photo("start")
	fly(5)
	await photo("pulse")
	fly(240)
	await photo("field")
	app.pause()
	await photo("pause")
	app.invoke("home")
	await photo("checkpoint")
	app.invoke("resume")
	if not args.has("quick"):
		pilot = Pilot.new()
		for value in [950,1927,3310,4560,5322,7120,9320,10640,10881,11785,12019,12263]:
			fly(value)
			await photo("run"+str(value))
	var yes := failed==0
	print("PRIEHRADA studio ",yes," ",count," screens ",root.size," ",app.cfg.t("sk","en")," failures ",failed)
	quit(0 if yes else 1)
