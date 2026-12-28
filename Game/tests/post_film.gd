extends "res://tests/post_replay.gd"
## Eight cuts from a single uninterrupted input stream at 60 ticks per second.
## Movie Maker records every other state plus the actual Godot audio mix.
## Run with -- --quiet to leave radio text to the two external caption tracks.

const TAKES := [
	["hall",210,217],
	["rail",900,117],
	["choice",1890,133],
	["caisson",2527,96],
	["claw",3115,134],
	["stamp",3725,136],
	["eye",4481,190],
	["boat",5197,117]
]

func sequence() -> void:
	enter()
	game.menu_key(KEY_HOME)
	game.menu_key(KEY_ENTER)
	if game.ui.page!="play" or args.has("--en") or pilot.branch!=P.MAIL:
		fail_session()
		return
	if DisplayServer.get_name()!="headless":
		game.sound.unlock()
	var captured := 0
	for take in TAKES:
		skip_to(take[1])
		print("MAIL CUT ",take[0]," frame ",captured," step ",pilot.ticks," place ",player.index())
		for i in int(take[2]):
			advance(true)
			advance(true)
			game.display(1.0/30.0)
			captured+=1
			await process_frame
	var good := not failed and captured==1140 and pilot.ticks==5431 and reached==255
	good = good and player.state==P.ARRIVAL and player.hauled==3 and player.side==P.MAIL and player.fallen==8
	print("MAIL FILM ",good," ",captured," frames, ",pilot.ticks," inputs, ",player.total," points")
	game.sound.finish()
	# Leave a short tail so the final buffer can reach the offline mixer.
	for i in 12:
		await process_frame
	quit(0 if good else 1)
