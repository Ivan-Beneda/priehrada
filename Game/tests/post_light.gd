extends SceneTree
## Inspect the continuous lift in the renderer with the interface removed.
## Portfolio captures use post_replay.gd and the full game instead.

const P := preload("res://post_runner.gd")
const River := preload("res://river.gd")
const Pilot := preload("res://post_pilot.gd")
var p := P.new()
var world := River.new()
var pilot := Pilot.new()
var out := OS.get_environment("PRIEHRADA_OUT")
var failed := false
var logbook := {}
var last := 0

func _initialize() -> void:
	study.call_deferred()

func snapshot(name: String) -> void:
	if logbook.has(name):
		return
	logbook[name] = true
	for i in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	var file := out.path_join(name+".png")
	if FileAccess.file_exists(file) or pic.save_png(file)!=OK or Image.load_from_file(file).get_size()!=pic.get_size():
		failed = true

func study() -> void:
	p.begin(1)
	pilot.branch = P.BELL if "--bell" in OS.get_cmdline_user_args() else P.MAIL
	pilot.collect = false
	pilot.patient = true
	root.add_child(world)
	root.msaa_3d = Viewport.MSAA_2X
	world.view = 1
	var before := Time.get_ticks_usec()
	world.show_frame(p,0)
	print("Site ",(Time.get_ticks_usec()-before)/1000.0," ms")
	await snapshot("title")
	world.view = 0
	var old := -1
	for tick in 15400:
		pilot.advance(p)
		var changed := p.yard != old
		old = p.yard
		if tick%8==0 or changed:
			world.flux.ingest(p)
			world.show_frame(p,Pilot.STEP*(tick-last))
			last = tick
			var key := str(p.yard)
			if changed:
				await snapshot(key+"a")
			if pilot.timer>91:
				await snapshot(key+"b")
			if p.travel_time>0 and p.travel_time<p.travel_total*0.42:
				await snapshot(key+"c")
			if p.position>0.494:
				await snapshot(key+"d")
			if p.ending_time>=1.51:
				await snapshot("8a")
			if p.ending_time>=4.24:
				await snapshot("8b")
			if p.ending_time>=7.32:
				await snapshot("8c")
			if p.ending_time>=10.39:
				await snapshot("8d")
		if p.state in [P.WON,P.DEAD] or pilot.timer>2800:
			break
	print("POST LIGHT ",p.state==P.WON and not failed," ",logbook.size()," panels, ",p.yard," ",pilot.what)
	quit(0 if p.state==P.WON and not failed else 1)
