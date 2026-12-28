extends SceneTree
## The Last Mailboat via the real menu. Never writes a personal save.
## Select --bell, --return, --en, --still, --touch, --large, --quiet, --all
## or any number of tick indices. No overridden player or camera transforms.

const Game := preload("res://main.gd")
const P := preload("res://post_runner.gd")
const Pilot := preload("res://post_pilot.gd")
const STEP := 1.0 / 60.0
var game := Game.new()
var pilot := Pilot.new()
var output := OS.get_environment("PRIEHRADA_OUT")
var args := OS.get_cmdline_user_args()
var failed := false
var logbook := {}
var frames := {}
var player: P
var reached := 0

func _initialize() -> void:
	session.call_deferred()

func session() -> void:
	if output.is_empty() or not DirAccess.dir_exists_absolute(output):
		quit(2)
		return
	game.manual = true
	game.helm.touch = args.has("--touch")
	game.cfg.large = args.has("--large")
	game.cfg.still = args.has("--still")
	game.cfg.contrast = args.has("--contrast")
	game.cfg.captions = not args.has("--quiet")
	root.add_child(game)
	if game.cfg.allowed or game.cfg.post.allowed:
		quit(2)
		return
	pilot.branch = P.BELL if args.has("--bell") else P.MAIL
	pilot.reflect = args.has("--return")
	pilot.collect = not args.has("--fast")
	pilot.patient = not args.has("--swift")
	for arg in args:
		if arg.is_valid_int():
			frames[int(arg)]=true
	await process_frame
	await sequence()

func advance(visible: bool) -> void:
	pilot.pilot(player)
	game.tick(pilot.motion,pilot.camera,pilot.keys,visible)
	reached |= 1 << player.yard
	if player.state == P.DEAD or game.ui.overflow>0:
		failed = true

func skip_to(tick: int) -> void:
	if tick<pilot.ticks:
		failed = true
		return
	while pilot.ticks<tick:
		advance(false)
	game.river.flux.shards.clear()
	game.river.flux.track=0.0
	game.river.clock = tick*STEP
	game.display(0.0)

func capture(label: String) -> void:
	if logbook.has(label):
		return
	logbook[label] = pilot.ticks
	game.display(0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	var path := output.path_join(label+".png")
	if FileAccess.file_exists(path) or pic.save_png(path)!=OK or Image.load_from_file(path).get_size()!=pic.get_size():
		failed = true
	if game.ui.overflow>0:
		failed = true
	print(label," ",pilot.ticks," ",game.ui.page," ",game.ui.overflow)

func enter() -> void:
	game.menu_key(KEY_3)
	game.menu_key(KEY_ENTER)
	if game.ui.page!="mail":
		failed = true
	player = game.p as P
	game.display(0.0)

func sequence() -> void:
	var all := frames.is_empty()
	if all:
		await capture("00title")
	enter()
	if all:
		await capture("00mail")
		game.invoke("postbook")
		await capture("00book")
		game.back()
	game.menu_key(KEY_HOME)
	game.menu_key(KEY_ENTER)
	if game.ui.page!="play":
		fail_session()
		return
	var last := ""
	for tick in 16000:
		advance(true)
		game.display(STEP)
		var room := str(player.yard+1)
		var current := str(room," ",pilot.what," ",player.seals," ",player.state," ",player.selected," ",player.sweep_age>0)
		if current != last:
			last=current
			print("AT ",pilot.ticks," ",current," ",int(player.armour))
		if frames.has(pilot.ticks):
			await capture("post%05d" % pilot.ticks)
		if all:
			await capture(room+"a")
			if pilot.timer>91:
				await capture(room+"b")
			if player.travel_time>0 and player.travel_time<player.travel_total*0.415:
				await capture(room+"c")
			if player.position>0.523:
				await capture(room+"d")
			if player.sweep_age>0.01:
				await capture(room+"alert")
			if player.state==P.ARRIVAL:
				await capture("9-"+str(floori(player.ending_time/2.0)))
			if player.yard==P.OFFICE and not logbook.has("4pause"):
				game.pause()
				await capture("4pause")
				game.invoke("letters")
				await capture("4letters")
				game.back()
				game.back()
		if player.state in [P.WON,P.DEAD] or pilot.timer>2800:
			break
	if all:
		await capture("9won")
	failed = failed or game.ui.page!="won" or reached!=255 or player.side!=pilot.branch or game.ui.overflow!=0
	if not all and frames.size()!=logbook.size():
		failed=true
	print("POST PLAY ",not failed," ",pilot.ticks," inputs, ",logbook.size()," panels ",root.size," ",player.yard," ",pilot.what," ",game.ui.overflow)
	quit(1 if failed else 0)

func fail_session() -> void:
	printerr("Post menu failed ",game.ui.page)
	quit(2)
