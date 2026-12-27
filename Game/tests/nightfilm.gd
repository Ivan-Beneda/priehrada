extends "res://tests/replay.gd"
## Silent 30 fps sequence from the uninterrupted route with all tapes.
## Each cut advances normal simulation. The optional JPEG mode conserves disk space.

const TAKES := [
	["dock",0,96],
	["relay",350,72],
	["lantern",2820,114],
	["siren",4920,132],
	["viaduct",6140,120],
	["keeper",10842,225],
	["home",12640,138]
]

func sequence() -> void:
	var frames := 0
	var dry_run := DisplayServer.get_name()=="headless"
	var jpeg := OS.get_cmdline_user_args().has("jpeg")
	pilot.route_choice = Patrol.Watch.SIREN
	game.invoke("night")
	game.invoke("night_start")
	for take in TAKES:
		skip_to(float(take[1])/60.0)
		print("PRIEHRADA night take ",take[0]," frame ",frames," step ",pilot.age," section ",game.p.index())
		for j in int(take[2]):
			advance(true)
			advance(true)
			if not dry_run:
				game.display(1.0/30)
				await process_frame
				await RenderingServer.frame_post_draw
				var target := out.path_join(("night%04d.jpg" if jpeg else "night%04d.png")%frames)
				var image := root.get_texture().get_image()
				if FileAccess.file_exists(target) or (image.save_jpg(target,0.971) if jpeg else image.save_png(target)) != OK:
					printerr("Cannot create frame ",frames)
					quit(2)
					return
				if Image.load_from_file(target).get_size() != image.get_size():
					printerr("Cannot read back frame ",frames)
					quit(2)
					return
			frames+=1
	var valid := not failed and frames==897 and game.p.valves==8 and game.p.fallen==52
	valid = valid and game.p.hauled==8 and game.p.state==Patrol.ARRIVAL and game.p.watch.ending(game.p.hauled)==3
	print("PRIEHRADA night film ",valid," frames ",frames," ",game.p.index()," ",game.p.tick_time," ",game.p.total)
	quit(0 if valid else 1)
