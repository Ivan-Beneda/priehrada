extends "res://tests/studio.gd"
## Walk through the actual upstream scenes using regular input only.
## Reuse the studio's checks on images, typography and touch bounds.

func run() -> void:
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		quit(2)
		return
	app.manual = true
	app.helm.touch = args.has("touch")
	app.cfg.detail = not args.has("eco")
	app.cfg.large = args.has("large")
	app.cfg.still = args.has("still")
	root.add_child(app)
	if app.cfg.allowed:
		quit(2)
		return
	pilot.collect = not args.has("direct")
	pilot.route_choice = Patrol.Watch.SIREN if args.has("siren") else Patrol.Watch.GATES
	await photo("title")
	app.invoke("night")
	await photo("night")
	app.invoke("fieldbook")
	await photo("fieldbook")
	app.back()
	app.invoke("kit")
	await photo("relief")
	if not args.has("relief"):
		app.invoke("kit")
	app.invoke("night_start")
	await photo("dock")
	fly(5)
	await photo("first")
	app.pause()
	await photo("pause")
	app.invoke("archive")
	await photo("empty_tapes")
	app.back()
	app.invoke("guide")
	await photo("guide")
	app.back()
	app.invoke("home")
	await photo("held")
	app.invoke("night")
	await photo("continue")
	app.invoke("night_start")
	await photo("confirm")
	app.back()
	app.invoke("night_resume")
	if not app.p.upstream() or app.p.index() != 8 or app.ui.page != "play":
		failed += 1
	pilot = Pilot.new()
	pilot.collect = not args.has("direct")
	pilot.route_choice = Patrol.Watch.SIREN if args.has("siren") else Patrol.Watch.GATES
	var extended := args.has("extended")
	var recent := ""
	var last_frame := 0
	var tested := {}
	var tick := 0
	while app.ui.page == "play" and pilot.age < 25000:
		var p := app.p
		var code := "%02d-%d-%d" % [p.index(),p.state,p.wave]
		if recent != code:
			recent = code
			last_frame = pilot.age
		var elapsed := pilot.age - last_frame
		var take := elapsed == 14 and (extended or p.state in [Patrol.RELAY, Patrol.REROUTE, Patrol.ARRIVAL] or (p.state==Patrol.DEFEND and p.wave==0))
		if extended and p.state==Patrol.DEFEND and (elapsed%83==34):
			take = true
		if p.state==Patrol.ARRIVAL and elapsed == 270:
			take = true
		if take:
			await photo(code+"-"+str(pilot.age))
			tested[p.index()] = true
		pilot.poll(p)
		app.tick(pilot.direction,pilot.rotation,pilot.actions)
		tick += 1
		if tick%3 == 0:
			app.display(Tick*3)
	await photo("end")
	if app.ui.page == "won":
		app.invoke("archive")
		await photo("tapes")
		for i in 8:
			app.invoke("tape")
			if extended:
				await photo("tape"+str(i))
		app.back()
	var yes := app.ui.page=="won" and failed==0 and tested.size()==8 and app.p.fallen == 52
	print("PRIEHRADA night studio ",yes," ",count," screens ",root.size," ",app.cfg.t("sk","en")," failures ",failed)
	quit(0 if yes else 1)
