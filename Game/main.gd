extends Node3D
## Session owner. Input and the renderer never set scores, machine states or
## transforms in the patrol. A manual clock is reserved for repeatable QA.

const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")
const Courier := preload("res://post_runner.gd")
const Wire := preload("res://wire.gd")
const River := preload("res://river.gd")
const Helm := preload("res://helm.gd")
const Sound := preload("res://sound.gd")
const Front := preload("res://front.gd")
const STEP := 1.0 / 60.0

var p := Patrol.new()
var cfg := Wire.new()
var helm := Helm.new(cfg)
var river := River.new()
var sound := Sound.new()
var ui := Front.new()
var manual := false
var checking := false
var initialised := false
var credit := 0
var journey := "title"
var resume_menu := "title"
var web: JavaScriptObject
var callback: JavaScriptObject
var previous_report := ""
var report_time := 0.0
var mouse_grace := 0.0
var focus_factor := 0.0
var dragged := -1
var last_touch := -1

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	checking = args.has("--verify-patrol") or args.has("--verify-night") or args.has("--verify-storage") or args.has("--verify-mail")
	manual = manual or checking
	cfg.allowed = not manual and DisplayServer.get_name() != "headless"
	cfg.detail = not OS.has_feature("web") or not DisplayServer.is_touchscreen_available()
	cfg.recover()
	if args.has("--en") or args.has("--sk"):
		cfg.english = args.has("--en")
	if OS.has_feature("web"):
		web = JavaScriptBridge.get_interface("brezova")
		if web:
			if web.language in ["sk","en"]:
				cfg.english = web.language == "en"
			if web.still:
				cfg.still = true
			helm.touch = web.touch
			callback = JavaScriptBridge.create_callback(web_action)
			web.bindGame(callback)
	p.voyage(cfg.difficulty)
	river.fine = cfg.detail
	add_child(river)
	sound.cfg = cfg
	add_child(sound)
	ui.cfg = cfg
	ui.p = p
	ui.helm = helm
	ui.lens = river.lens
	ui.gun = river.tool.root
	add_child(ui)
	apply_choices()
	change("title")
	display(0.0)
	initialised = true
	if web:
		report(true)
		web.ready()
	if checking:
		check_release.call_deferred()

func apply_choices() -> void:
	p.reduced = cfg.still
	p.automatic = cfg.auto_use or helm.touch
	p.assist = maxi(cfg.aim_help, 2 if cfg.aim_help > 0 and helm.touch else 0)
	river.quality(cfg.detail)
	var window := get_viewport()
	window.msaa_3d = Viewport.MSAA_2X if cfg.detail else Viewport.MSAA_DISABLED
	window.scaling_3d_scale = 1.0 if cfg.detail else 0.93
	sound.level()

func capture(on: bool) -> void:
	if manual:
		return
	if on and not helm.touch:
		if web:
			web.capture()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		mouse_grace = 0.12
	else:
		helm.web_locked = false
		if web:
			web.release()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		mouse_grace = 0

func change(screen: String, chosen := "") -> void:
	helm.clear()
	helm.line = p is Courier
	credit = 0
	dragged = -1
	ui.rebinding = ""
	ui.present(screen, chosen)
	var active := screen == "play"
	river.view = 1 if screen in ["title","confirm","night","night_confirm","mail","mail_confirm"] or (screen in ["guide","tips","options","display","access","controls","audio","walk_keys","tool_keys","fieldbook","postbook"] and resume_menu in ["title","night","mail"]) else 0
	sound.scene(active or screen in ["won","dead"])
	capture(active and p.state != Patrol.ARRIVAL)
	if not active:
		focus_factor = 0.0
	if screen == "title":
		resume_menu = "title"
		journey = "title"
	report(true)

func select_day() -> void:
	if p is Courier:
		p = Patrol.new()
		ui.p = p
	p.voyage(cfg.difficulty)
	apply_choices()
	river.flux.ingest(p)

func mailroom() -> void:
	p = Courier.new()
	ui.p = p
	(p as Courier).begin(cfg.difficulty)
	apply_choices()
	river.flux.ingest(p)
	resume_menu = "mail"
	change("mail")

func launch_mail(continued: bool) -> void:
	if p is not Courier:
		return
	if not continued or not cfg.post.resume(p):
		(p as Courier).begin(cfg.difficulty)
	apply_choices()
	focus_factor = 0
	ui.notice_age = 0
	journey = "pause"
	resume_menu = "pause"
	cfg.remember(p)
	river.flux.ingest(p)
	change("play")

func launch(continued: bool, night := false) -> void:
	if not continued or not cfg.resume(p, night):
		p.voyage(cfg.difficulty, night, ui.kit)
	apply_choices()
	focus_factor = 0.0
	ui.notice_age = 0
	journey = "pause"
	resume_menu = "pause"
	cfg.remember(p)
	river.flux.ingest(p)
	change("play")

func pause() -> void:
	if ui.page != "play" or p.state == Patrol.ARRIVAL:
		return
	cfg.remember(p)
	change("pause")

func back() -> void:
	if ui.rebinding != "":
		var id := "key:" + ui.rebinding
		ui.rebinding = ""
		ui.present(ui.page,id)
		report(true)
		return
	match ui.page:
		"pause":
			change("play")
		"play":
			pause()
		"guide", "options":
			change(resume_menu, ui.page)
		"tips":
			change("guide","tips")
		"fieldbook":
			change(ui.fieldbook_parent, "fieldbook")
		"archive":
			change(ui.archive_parent, "archive")
		"letters":
			change(ui.archive_parent,"letters")
		"postbook":
			change(ui.fieldbook_parent,"postbook")
		"mail":
			select_day()
			change("title","mail")
		"mail_confirm":
			change("mail","mail_start")
		"night":
			p.voyage(cfg.difficulty)
			river.flux.ingest(p)
			change("title","night")
		"controls","access","display","audio":
			change("options",ui.page)
		"walk_keys":
			change("controls","walk_keys")
		"tool_keys":
			change("walk_keys","tool_keys")
		"night_confirm":
			change("night","night_start")
		"confirm":
			change(journey,"start")
		"dead","won":
			invoke("home")

func invoke(id: String, direction := 1) -> void:
	if id.is_empty():
		return
	if not manual or sound.active:
		sound.unlock()
		sound.emit("tap")
	if id in cfg.FLAGS or id in cfg.BOUNDS:
		cfg.adjust(id, direction)
		apply_choices()
		ui.present(ui.page,id)
		if id in ["effects","mute"]:
			sound.emit("clear")
		report(true)
		return
	if id.begins_with("key:"):
		ui.rebinding = id.get_slice(":",1)
		ui.present(ui.page,id)
		report(true)
		return
	match id:
		"start":
			if not cfg.slot.is_empty():
				journey = ui.page
				change("confirm")
			else:
				launch(false)
		"night":
			if not cfg.night_slot.is_empty():
				ui.kit = int(cfg.night_slot.kit)
			p.voyage(cfg.difficulty, true, ui.kit)
			river.flux.ingest(p)
			resume_menu = "night"
			change("night")
		"mail":
			mailroom()
		"mail_start":
			if not cfg.post.slot.is_empty():
				change("mail_confirm")
			else:
				launch_mail(false)
		"mail_new":
			launch_mail(false)
		"mail_resume":
			launch_mail(true)
		"letters":
			ui.archive_parent = ui.page
			ui.tape = maxi(0,(p as Courier).last_letter)
			change("letters")
		"letter":
			ui.tape = posmod(ui.tape+direction,3)
			ui.present("letters","letter")
			report(true)
		"postbook":
			ui.fieldbook_parent = ui.page
			change("postbook")
		"kit":
			ui.kit = 1 - ui.kit
			ui.present(ui.page, "kit")
			report(true)
		"archive":
			ui.archive_parent = ui.page
			ui.tape = p.index() % 8
			for i in 8:
				if p.mask & (1 << (p.index() - p.index()%8 + ui.tape)):
					break
				ui.tape = posmod(ui.tape-1,8)
			change("archive")
		"tape":
			ui.tape = posmod(ui.tape + direction, 8)
			ui.present("archive", "tape")
			report(true)
		"fieldbook":
			ui.fieldbook_parent = ui.page
			change("fieldbook")
		"night_start":
			if not cfg.night_slot.is_empty():
				change("night_confirm")
			else:
				launch(false, true)
		"night_new":
			launch(false,true)
		"night_resume":
			launch(true,true)
			ui.kit = p.watch.kit
		"new":
			launch(false)
		"resume":
			launch(true)
		"continue":
			change("play")
		"retry":
			p.restart()
			river.flux.ingest(p)
			cfg.remember(p)
			ui.notice_age = 0.0
			change("play")
		"back":
			back()
		"home":
			var mail := p is Courier
			select_day()
			change("title","mail" if mail else "")
		"pause":
			pause()
		"options","guide":
			resume_menu = ui.page
			change(id)
		"controls","access","display","audio","walk_keys","tool_keys","tips":
			change(id)
		"restore":
			cfg.bindings = Wire.DEFAULT_KEYS.duplicate()
			cfg.store()
			ui.present(ui.page,"restore")
		"full":
			if not manual and not web:
				var active := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if active else DisplayServer.WINDOW_MODE_FULLSCREEN)
		"quit":
			if not manual and not OS.has_feature("web"):
				get_tree().quit()

func bind_key(code: int) -> void:
	if code == KEY_ESCAPE:
		back()
		return
	if cfg.bind(ui.rebinding,code):
		ui.last_hover = -1
		var id := "key:" + ui.rebinding
		ui.rebinding = ""
		cfg.store()
		ui.present(ui.page,id)
		sound.emit("tap")
		report(true)

func menu_key(code: int) -> void:
	if ui.rows.is_empty():
		return
	if code>=KEY_1 and code<=KEY_9 and code-KEY_1<ui.rows.size():
		ui.selection = code-KEY_1
		ui.queue_redraw()
		sound.emit("tap")
		return
	if code in [KEY_HOME,KEY_END]:
		ui.selection = 0 if code==KEY_HOME else ui.rows.size()-1
		ui.queue_redraw()
		sound.emit("tap")
		return
	var current: Dictionary = ui.rows[ui.selection]
	match code:
		KEY_UP, KEY_DOWN:
			ui.select_move(1 if code==KEY_DOWN else -1)
			sound.emit("tap")
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			invoke(current.id)
		KEY_LEFT, KEY_RIGHT:
			if current.cycle:
				invoke(current.id,1 if code==KEY_RIGHT else -1)
			else:
				ui.select_move(1 if code==KEY_RIGHT else -1)
				sound.emit("tap")
		KEY_ESCAPE:
			back()

func pointer(pos: Vector2, pushed: bool, touch_index := -1) -> void:
	var index := ui.at_point(pos)
	if pushed:
		if index < 0:
			return
		ui.selection = index
		dragged = index
		last_touch = touch_index
		ui.queue_redraw()
	elif touch_index == last_touch and dragged >= 0:
		var old := dragged
		dragged = -1
		if old == index and index < ui.rows.size():
			invoke(ui.rows[index].id,ui.direction_at(pos))

func detect(input: InputEvent) -> void:
	var old := helm.touch
	if input is InputEventScreenTouch:
		helm.touch = true
		ui.mouse_free = false
		helm.pad = false
	elif input is InputEventJoypadButton or (input is InputEventJoypadMotion and absf(input.axis_value)>0.26):
		helm.pad = true
		helm.touch = false
	elif input is InputEventKey or (input is InputEventMouseButton and not input.device == -1 and input.pressed):
		if helm.contacts.is_empty():
			helm.touch = false
			helm.pad = false
	if old != helm.touch:
		apply_choices()
		if ui.page == "play":
			capture(true)
		if ui.page == "guide":
			ui.present("guide")
		helm.clear()

func _input(e: InputEvent) -> void:
	if not initialised or checking:
		return
	detect(e)
	if e is InputEventKey and e.pressed and not e.echo:
		if ui.rebinding != "":
			bind_key(e.physical_keycode if e.physical_keycode != 0 else e.keycode)
			return
		if e.keycode == KEY_M:
			cfg.adjust("mute",1)
			sound.level()
			if ui.page == "play":
				ui.announce(cfg.t("Zvuk vypnutý","Muted") if cfg.mute else cfg.t("Zvuk zapnutý","Sound on"))
			else:
				ui.present(ui.page, ui.rows[ui.selection].id)
			report(true)
			return
		if e.keycode in [KEY_P, KEY_ESCAPE] and ui.page in ["play","pause"]:
			back()
			return
		if e.keycode == KEY_F1 and ui.page in ["title","play","pause","dead","night","mail"]:
			pause()
			if ui.page != "play":
				invoke("guide")
			return
		if ui.page != "play":
			menu_key(e.keycode)
			return
	if e is InputEventJoypadButton and e.pressed:
		if e.button_index == JOY_BUTTON_START and ui.page in ["play","pause"]:
			back()
			return
		if ui.page != "play":
			var buttons := {JOY_BUTTON_DPAD_UP:KEY_UP,JOY_BUTTON_DPAD_DOWN:KEY_DOWN,
				JOY_BUTTON_DPAD_LEFT:KEY_LEFT,JOY_BUTTON_DPAD_RIGHT:KEY_RIGHT,
				JOY_BUTTON_B:KEY_ESCAPE,JOY_BUTTON_A:KEY_ENTER,JOY_BUTTON_START:KEY_ENTER}
			if buttons.has(e.button_index):
				menu_key(buttons[e.button_index])
			return
	if ui.page == "play":
		if e is InputEventMouseMotion and mouse_grace > 0:
			return
		if helm.collect(e,get_viewport().get_visible_rect().size):
			pause()
		return
	if not ui.rebinding.is_empty():
		if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
			back()
		return
	if e is InputEventMouseMotion and not helm.touch and not e.screen_relative.is_zero_approx():
		var current := ui.at_point(e.position)
		if current >= 0 and current != ui.last_hover:
			ui.last_hover = current
			ui.selection = current
			ui.queue_redraw()
	elif e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		pointer(e.position,e.pressed)
	elif e is InputEventScreenTouch:
		if e.canceled:
			dragged = -1
			return
		pointer(e.position,e.pressed,e.index)

func web_action(args: Array) -> void:
	if args.is_empty() or not initialised:
		return
	var id := str(args[0])
	if id == "lost":
		helm.web_locked = false
		pause()
		return
	if id == "free":
		helm.web_locked = false
		ui.mouse_free = true
		return
	if id == "locked":
		helm.web_locked = true
		ui.mouse_free = false
		return
	if id == "blur":
		blur()
		return
	if id == "focus":
		sound.silence(false)
		return
	if id == "pause":
		pause()
		return
	if id == "back" and ui.rebinding != "":
		back()
		return
	if ui.page != "play":
		for row in ui.rows:
			if row.id == id:
				invoke(id,-1 if args.size()>1 and str(args[1])=="-1" else 1)
				break

func report(force := false) -> void:
	if not web:
		return
	if not force and report_time > 0.0:
		return
	report_time = 0.112
	var data := JSON.stringify(ui.report())
	if data != previous_report:
		web.report(data)
		previous_report = data

func blur() -> void:
	if not initialised or manual:
		return
	sound.silence(true)
	pause()

func _notification(what: int) -> void:
	if not initialised or manual:
		return
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT:
			blur()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_WM_WINDOW_FOCUS_IN:
			sound.silence(false)
		NOTIFICATION_WM_CLOSE_REQUEST:
			if ui.page == "play":
				cfg.remember(p)

func tick(walk: Vector2, turn: Vector2, actions: int, effects := true) -> void:
	if ui.page != "play":
		return
	var before := p.state
	var yard := p.index()
	p.step(STEP,walk,turn,actions)
	if effects:
		river.flux.ingest(p)
		sound.ingest(p)
	if p.index() != yard:
		cfg.remember(p)
		ui.notice_age = 0
		if p.yard == 0:
			helm.clear()
			focus_factor = 0.0
	if before != p.state:
		if p.state == Patrol.DEAD:
			change("dead")
		elif p.state == Patrol.ARRIVAL:
			helm.clear()
			capture(false)
		elif p.state == Patrol.WON:
			cfg.record(p)
			change("won")

func _physics_process(_dt: float) -> void:
	if manual or ui.page != "play":
		return
	credit += cfg.pace
	if credit < 10:
		return
	credit -= 10
	helm.poll(p,STEP)
	tick(helm.gait,helm.view,helm.keys)

func display(dt: float) -> void:
	ui.elapsed += dt
	mouse_grace = maxf(0,mouse_grace-dt)
	report_time = maxf(0,report_time-dt)
	var real := dt
	if ui.page == "play":
		ui.notice_age = maxf(0,ui.notice_age-dt)
		var focus := 1.0 if helm.focus and p.state != Patrol.ARRIVAL else 0.0
		focus_factor = focus if cfg.still else move_toward(focus_factor,focus,dt*6.37)
		real *= 0.1 * cfg.pace
	elif not ui.page in ["title","night","mail"] and not (ui.page == "won" and (p.upstream() or p is Courier) and not p.reduced):
		real = 0.0
	river.fov = lerpf(cfg.fov,cfg.fov*0.68,focus_factor)
	river.show_frame(p,real,helm.touch)
	ui.gun = river.line.root if p is Courier else river.tool.root
	ui.queue_redraw()
	report()

func _process(dt: float) -> void:
	if not manual:
		display(minf(dt,0.12))

func check_release() -> void:
	var args := OS.get_cmdline_user_args()
	if args.has("--verify-storage"):
		await get_tree().process_frame
		var stage := args[args.find("--verify-storage") + 1] if args[-1] != "--verify-storage" else ""
		var valid := preload("res://storage_probe.gd").verify(stage)
		await get_tree().process_frame
		print("PRIEHRADA storage ",stage," ",valid)
		get_tree().quit(0 if valid else 1)
		return
	if args.has("--verify-mail"):
		var check := preload("res://post_pilot.gd").new()
		check.branch = Courier.BELL if args.has("--bell") else Courier.MAIL
		check.reflect = args.has("--return")
		check.patient = true
		var reached := 0
		invoke("mail")
		invoke("mail_start")
		for batch in 331:
			for j in 35:
				reached |= 1 << p.yard
				if p.state in [Patrol.DEAD,Patrol.WON]:
					break
				check.pilot(p)
				tick(check.motion,check.camera,check.keys)
			display(STEP)
			await get_tree().process_frame
			if p.state in [Patrol.DEAD,Patrol.WON]:
				break
		var won := reached==255 and ui.page=="won" and p.fallen==8 and p.hauled==3 and ui.overflow==0
		won = won and (p as Courier).side==check.branch and cfg.post.slot.is_empty()
		print("PRIEHRADA mail ",won," branch ",check.branch," lang ",cfg.t("sk","en")," steps ",check.ticks,
			" machines ",p.fallen," seals ",p.hauled," score ",p.total," returns ",p.returned," overflow ",ui.overflow)
		get_tree().quit(0 if won else 1)
		return
	var pilot := Pilot.new()
	p.voyage()
	cfg.difficulty = 1
	var night := args.has("--verify-night")
	if night:
		invoke("night")
		invoke("night_start")
		pilot.route_choice = Patrol.Watch.SIREN
	else:
		invoke("start")
	var stages := 0
	for batch in 288:
		for j in 59:
			stages |= 1 << (p.index()%8)
			if p.state in [Patrol.DEAD,Patrol.WON]:
				break
			pilot.poll(p)
			tick(pilot.direction,pilot.rotation,pilot.actions)
		display(STEP)
		await get_tree().process_frame
		if p.state in [Patrol.DEAD,Patrol.WON]:
			break
	var valid := stages == 255 and ui.page=="won" and p.fallen==(52 if night else 41) and p.valves==8 and p.hauled==8 and p.returned>0 and ui.overflow==0
	print("PRIEHRADA night " if night else "PRIEHRADA release ",valid," lang ",cfg.t("sk","en")," steps ",pilot.age,
		" machines ",p.fallen," valves ",p.valves," buoys ",p.hauled," score ",p.total,
		" returns ",p.returned," overflow ",ui.overflow)
	get_tree().quit(0 if valid else 1)
