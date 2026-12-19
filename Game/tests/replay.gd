extends SceneTree
## The input pilot traverses every area in order. Even cuts advance the
## ordinary simulation. No health, camera position, score or time edits.

const Game := preload("res://main.gd")
const Pilot := preload("res://pilot.gd")
const Patrol := preload("res://patrol.gd")
const STEP := 1.0 / 60.0

var game := Game.new()
var pilot := Pilot.new()
var out := OS.get_environment("PRIEHRADA_OUT")
var failed := false

func _initialize() -> void:
	session.call_deferred()

func session() -> void:
	if out.is_empty() or not DirAccess.dir_exists_absolute(out):
		quit(2)
		return
	game.manual = true
	root.add_child(game)
	if game.cfg.allowed:
		quit(2)
		return
	await process_frame
	await sequence()

func advance(visible: bool) -> void:
	pilot.poll(game.p)
	game.tick(pilot.direction,pilot.rotation,pilot.actions,visible)
	if game.p.state == Patrol.DEAD or game.ui.overflow > 0:
		failed = true

func skip_to(seconds: float) -> void:
	var tick := roundi(seconds / STEP)
	if tick < pilot.age:
		push_error("Replay must run forward")
		failed = true
		return
	while pilot.age < tick:
		advance(false)
	game.river.flux.shards.clear()
	game.river.flux.track=0.0
	game.river.clock = seconds
	game.display(0.0)

func sequence() -> void:
	quit(2)
