extends "res://tests/replay.gd"
## Render PNG candidates to a fresh folder outside the game.

const TIMES := [0.0,0.08,0.34,2.52,2.88,3.06,5.74,7.36,8.92,13.68,14.4,16.9,17.92,
	19.97,21.21,23.44,25.79,40.93,41.28,41.61,42.92,43.97,47.38,49.12,
	69.41,71.34,76.4,94.08,95.72,99.84,101.69,103.72,106.68,107.57,113.36,
	114.73,115.68,116.51,118.72,120.57,122.78,125.3,129.26,144.51,148.72,149.11,
	151.39,152.88,153.51,155.46,157.44,170.32,171.15,172.39,173.08,176.8,177.43,
	179.37,180.17,183.89,185.1,187.61,188.19,198.8,201.67,202.44]
var count := 0

func capture(label: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	var pic := root.get_texture().get_image()
	var path := out.path_join(label+".png")
	if FileAccess.file_exists(path) or pic.save_png(path)!=OK or Image.load_from_file(path).get_size()!=pic.get_size():
		failed = true
	count+=1

func sequence() -> void:
	await capture("title")
	game.invoke("start")
	var selected := OS.get_cmdline_user_args()
	for moment: float in TIMES:
		var frame := roundi(moment/STEP)
		var label := "shot%05d" % frame
		if not selected.is_empty() and not selected.has(label):
			continue
		var begin := maxi(pilot.age,frame-48)
		if begin>pilot.age:
			skip_to(begin*STEP)
		while pilot.age<frame:
			advance(true)
			game.display(STEP)
		game.display(0.0)
		await capture(label)
	print("PRIEHRADA SHOTS ",not failed," ",count," screens ",root.size)
	quit(1 if failed else 0)
