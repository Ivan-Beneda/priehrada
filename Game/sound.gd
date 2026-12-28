extends Node
## A small positional voice pool. Never steal the music or water channels.

const Wire := preload("res://wire.gd")
const Patrol := preload("res://patrol.gd")
const DB := {
	"step": -20.0, "metal": -20.0, "land": -15.0, "pulse": -9.0,
	"blast": -10.0, "damage": -9.0, "wave": -11.0, "crash": -8.0,
	"dash": -13.0, "vent": -17.0, "hop": -21.0, "pump": -13.0,
	"wheel": -18.0, "shield": -16.0, "strike": -15.0, "clang": -15.0,
	"break": -11.0, "parry": -11.0, "tap": -22.0, "join": -14.0,
	"buoy": -12.0, "horn": -11.0, "clear": -14.0, "finish": -9.0,
	"fail": -13.0, "crest": -10.0, "warning": -16.0, "empty": -14.0,
	"rivet": -10.0, "hook": -12.0, "haul": -17.5, "ratchet": -16.5,
	"bell": -14.0, "wash": -12.5, "whistle": -16.0, "paper": -14.5
}
var cfg: Wire
var score := AudioStreamPlayer.new()
var water := AudioStreamPlayer.new()
var pool: Array[AudioStreamPlayer2D] = []
var sounds := {}
var cursor := 0
var active := false
var playing := false
var rng := RandomNumberGenerator.new()
var muted := false
var reflections: Array[Dictionary] = []
var hall := -1

func _ready() -> void:
	rng.seed = 49711
	for cue in DB:
		sounds[cue] = load("res://sound/" + cue + ".wav")
	score.stream = preload("res://sound/reservoir.ogg")
	water.stream = preload("res://sound/water.ogg")
	for bed: AudioStreamPlayer in [score, water]:
		bed.stream.loop = true
		add_child(bed)
	for i in 20:
		var voice := AudioStreamPlayer2D.new()
		add_child(voice)
		voice.panning_strength = 1.17
		pool.append(voice)

func level() -> void:
	if not active:
		return
	score.volume_db = -11.6 + linear_to_db(maxf(0.0001, cfg.music * 0.1))
	water.volume_db = -10.3 + linear_to_db(maxf(0.0001, cfg.ambient * 0.1))
	for bed: AudioStreamPlayer in [score, water]:
		if not bed.playing:
			bed.play()
		bed.stream_paused = cfg.mute or muted or not playing or (cfg.music == 0 if bed == score else cfg.ambient == 0)
	if cfg.mute or muted or cfg.effects == 0 or not playing:
		reflections.clear()
		for voice in pool:
			if voice.playing:
				voice.stop()

func finish() -> void:
	active = false
	for channel in pool:
		channel.stop()
		channel.stream = null
	for bed: AudioStreamPlayer in [score,water]:
		bed.stream_paused = false
		bed.stop()
		bed.stream = null

func _exit_tree() -> void:
	if active:
		finish()

func unlock() -> void:
	if not active:
		active = true
		level()

func scene(on: bool) -> void:
	playing = on
	level()

func silence(on: bool) -> void:
	muted = on
	level()

func emit(cue: String, pan := 0.0, gain := 0.0, rate := 1.0) -> void:
	if not active or muted or cfg.mute or cfg.effects == 0:
		return
	var voice := pool[cursor]
	cursor = (cursor + 1) % pool.size()
	voice.stop()
	voice.stream = sounds[cue]
	voice.volume_db = float(DB[cue]) + gain + 3.5 + linear_to_db(cfg.effects * 0.1)
	voice.pitch_scale = rng.randf_range(0.93, 1.07) if cue in ["step","land","metal","pulse","crash","strike","blast","clang","rivet"] else 1.0
	voice.pitch_scale *= rate
	var size := get_viewport().get_visible_rect().size
	voice.position = size * 0.5 + Vector2.RIGHT * (pan * 0.33 * size.x)
	voice.max_distance = maxf(2, size.x * 2)
	voice.play()

func ingest(p: Patrol) -> void:
	if not active or muted:
		return
	# Early returns in the two enclosed halls reuse the actual non-musical
	# transients. The quieter ambience tracks distance to open water.
	if hall!=p.sector:
		reflections.clear()
		hall = p.sector
	var enclosed := hall in [1,5] or (p is Wire.Courier and p.yard==0)
	var distance := clampf((absf(p.boots.x)-8.0)*0.81,0,4)
	var ambient := -10.3 + linear_to_db(maxf(0.0001,cfg.ambient*0.1))
	water.volume_db = move_toward(water.volume_db,ambient+distance-(5.0 if enclosed else 0.0),0.14)
	for i in range(reflections.size()-1,-1,-1):
		var echo := reflections[i]
		echo.wait -= 1
		if echo.wait<=0:
			emit(echo.cue,echo.pan,echo.gain,0.81)
			reflections.remove_at(i)
	var used := {}
	for event in p.events:
		if event[0] != "sound" or used.has(event[1]):
			continue
		var cue: String = event[1]
		var at: Vector3 = event[2]
		used[cue] = true
		if at == Vector3.INF:
			emit(cue)
		else:
			var pan := p.eye().direction_to(at).dot(p.right())
			var gain := clampf((p.eye().distance_to(at) - 6.0) * -0.317, -7, 0)
			emit(cue, pan, gain)
		if enclosed and playing and not cfg.mute and cfg.effects>0 and cue in ["pulse","crash","strike","blast","wheel","metal","rivet","hook"]:
			var spread := p.eye().direction_to(at).dot(p.right()) if at!=Vector3.INF else 0.28
			reflections.append({"cue":cue,"pan":-spread*0.91,"gain":-13.6 if hall==5 else -17.3,"wait":7 if hall==5 else 5})
