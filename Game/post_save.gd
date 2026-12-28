extends "res://settings.gd"
## Uses the same checkpoint fields as the original route. Never opens its path.
## An unreadable or newer envelope makes the third slot read-only in this session.

const Courier := preload("res://post_runner.gd")
const ENVELOPE := "user://brezova-posta-1.json"

func _init() -> void:
	path = ENVELOPE

func usable(data: Variant, _night := false) -> bool:
	if data is not Dictionary or not data.has_all(["part", "stats", "level", "elapsed", "retries"]):
		return false
	if data.size() != 5 or not whole(data.part, 23) or data.part < 16 or not whole(data.level, 2):
		return false
	if not whole(data.retries) or not number(data.elapsed) or data.elapsed < 0 or data.elapsed > 9999999:
		return false
	if data.stats is not Array or data.stats.size() != 11:
		return false
	for value in data.stats:
		if not whole(value):
			return false
	var stage := int(data.part) - 16
	var bits := int(data.stats[7])
	var count := 0
	for i in stage:
		var j := Courier.Plan.card(i)
		if j >= 0 and bits & (1 << j):
			count += 1
			bits ^= 1 << j
	var route := int(data.stats[9])
	if route > (4 if stage == Courier.TOWERS else 2) or (route==0) != (stage<4):
		return false
	return bits == 0 and data.stats[8] == count and data.stats[10] <= stage and data.stats[6] <= data.stats[2] and data.stats[3] <= data.stats[1]

func unpack(raw: String) -> bool:
	var loaded := JSON.new()
	if raw.length() > 8192 or loaded.parse(raw) != OK or loaded.data is not Dictionary:
		return false
	var data: Dictionary = loaded.data
	if not data.has_all(["slot","best"]) or data.size() != 2 or data.slot is not Dictionary:
		return false
	if data.best is not Array or data.best.size() != 3:
		return false
	for entry in data.best:
		if not whole(entry):
			return false
	if not data.slot.is_empty() and not usable(data.slot):
		return false
	best = scores(data.best)
	slot = validated(data.slot, false)
	return true

func recover() -> void:
	if not allowed or not FileAccess.file_exists(path):
		return
	writable = false
	var f := FileAccess.open(path, FileAccess.READ)
	if f and f.get_length() <= 8192:
		writable = unpack(f.get_as_text())
		f.close()

func pack() -> String:
	return JSON.stringify({"slot": slot, "best": best})

func store() -> void:
	if writable and path != SAVE and (slot.is_empty() or usable(slot)):
		super()

func resume(p: Patrol, _night := false) -> bool:
	if p is not Courier or not usable(slot):
		return false
	var player := p as Courier
	player.begin(int(slot.level))
	player.events.clear()
	player.backup = slot.stats.duplicate()
	player.enter(8, int(slot.part) - 16, true)
	player.attempts = int(slot.retries)
	player.tick_time = float(slot.elapsed)
	return true
