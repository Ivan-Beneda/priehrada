extends "res://tests/replay.gd"
## Windows Movie Maker reel. Consecutive frames are two simulation ticks.
## An offline cue sheet in docs accompanies the selected in-engine footage.

const TAKES := [
	["patrol",0.0,103],
	["switch",13.1,84],
	["bridge",17.1,101],
	["coil",40.616667,126],
	["stairs",113.28,126],
	["berth",148.55,116],
	["carousel",171.4,102],
	["return",184.3,124],
	["ferry",197.25,141]
]
var frames := 0

func sequence() -> void:
	for i in 45:
		game.display(1.0/30)
		frames+=1
		await process_frame
	if DisplayServer.get_name()!="headless":
		game.sound.unlock()
	game.invoke("start")
	for take in TAKES:
		skip_to(take[1])
		print("PRIEHRADA take ",take[0]," frame ",frames," step ",pilot.age," section ",game.p.index())
		for j in int(take[2]):
			advance(true)
			advance(true)
			game.display(1.0/30)
			frames+=1
			await process_frame
	var valid := not failed and game.p.valves==8 and game.p.fallen==41 and game.p.hauled==8 and game.p.state==Patrol.ARRIVAL
	print("PRIEHRADA FILM ",valid," frames ",frames," ",game.p.index()," ",game.p.tick_time," ",game.p.total)
	game.sound.finish()
	# Let the mixer release its playback instances before Movie Maker closes.
	for i in 12:
		await process_frame
	quit(0 if valid else 1)
