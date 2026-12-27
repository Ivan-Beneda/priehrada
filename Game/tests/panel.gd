extends "res://tests/studio.gd"
## Keyboard selection, targets and dial projection. Run on a real display at
## desktop and compact sizes. Local preferences remain disabled.

var checks := 0

func expect(value: bool, label: String) -> void:
	checks += 1
	if not value:
		printerr("Panel failed: ",label)
		failed += 1

func paint() -> void:
	app.ui.overflow = 0
	app.display(Tick)
	await process_frame
	await RenderingServer.frame_post_draw
	expect(app.ui.overflow==0,app.ui.page+" bounded text")

func survey() -> void:
	var ui := app.ui
	expect(ui.rows.size()==ui.hit_boxes.size(),ui.page+" control count")
	for i in ui.hit_boxes.size():
		var rect: Rect2 = ui.hit_boxes[i]
		var point := rect.get_center()*ui.unit
		expect(rect.size.y*ui.unit>=22,ui.page+" target "+str(i))
		expect(ui.at_point(point)==i,ui.page+" active "+str(i))
		if ui.rows[i].cycle:
			var left := Vector2(rect.end.x-clampf(rect.size.x*0.401,132.0,172)+35,rect.get_center().y)
			var right := Vector2(rect.end.x-9,rect.get_center().y)
			expect(ui.direction_at(left*ui.unit)==-1,ui.page+" decrement "+str(i))
			expect(ui.direction_at(right*ui.unit)==1,ui.page+" increment "+str(i))

func run() -> void:
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	app.manual = true
	app.helm.touch = args.has("touch")
	app.cfg.large = args.has("large")
	root.add_child(app)
	expect(not app.cfg.allowed,"sandbox")
	app.ui.visible = false
	await photo("yard")
	app.ui.visible = true
	for page in ["title","options","display","audio","controls","access","guide","tips","walk_keys","tool_keys","fieldbook","archive","night_confirm","night","confirm"]:
		app.change(page)
		await paint()
		survey()
		app.menu_key(KEY_END)
		expect(app.ui.selection==app.ui.rows.size()-1,page+" End")
		app.menu_key(KEY_HOME)
		expect(app.ui.selection==0,page+" Home")
	app.change("title")
	app.menu_key(KEY_2)
	expect(app.ui.rows[app.ui.selection].id=="night","second selector")
	app.menu_key(KEY_ENTER)
	expect(app.ui.page=="night","night opened")
	app.back()
	app.invoke("start")
	await photo("bore")
	var anchor := app.ui.project_bore(Vector3(0,-0.012,-0.284))
	app.helm.focus = true
	app.display(1.0)
	expect(app.ui.project_bore(Vector3(0,-0.012,-0.284)).distance_to(anchor)<app.ui.h*0.016,"fixed rifle FOV")
	wait_for_damage()
	await photo("offline")
	expect(app.ui.page=="dead","defeat through normal gameplay")
	app.invoke("retry")
	expect(app.ui.page=="play" and app.p.armour>0,"retry")
	app.pause()
	await paint()
	survey()
	app.invoke("home")
	await photo("checkpoint")
	expect(app.ui.rows.front().id=="resume","checkpoint selector")
	var yes := failed==0
	print("PRIEHRADA panel ",yes," ",checks," checks ",root.size," ",app.cfg.t("sk","en")," failures ",failed)
	quit(0 if yes else 1)

func wait_for_damage() -> void:
	app.helm.focus = false
	app.tick(Vector2(0,1.0),Vector2.ZERO,0)
	for i in 7200:
		if app.ui.page!="play":
			return
		app.tick(Vector2.ZERO,Vector2.ZERO,0,false)
