extends RefCounted
## Local settings and a separate checkpoint for each patrol. Only primitive numbers,
## booleans and known bindings are accepted from the save file.

const Patrol := preload("res://patrol.gd")
const SAVE := "user://brezova-1.json"
const DEFAULT_KEYS := {
	"north": KEY_W, "west": KEY_A, "south": KEY_S, "east": KEY_D,
	"fire": KEY_F, "guard": KEY_Q, "hop": KEY_SPACE,
	"dash": KEY_SHIFT, "use": KEY_E, "aim": KEY_Z,
}
const RESERVED := [KEY_NONE, KEY_ESCAPE, KEY_ENTER, KEY_KP_ENTER, KEY_TAB,
	KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT, KEY_P, KEY_M, KEY_F1, KEY_F2,
	KEY_ALT, KEY_META, KEY_CTRL]
const BOUNDS := {
	"difficulty": [0,2], "aim_help": [0,2], "turn": [3,20], "fov": [54,84],
	"effects": [0,10], "music": [0,10], "ambient": [0,10], "pace": [6,10]
}
const FLAGS := ["english", "invert", "still", "large", "detail", "auto_use",
	"mute", "captions", "fixed_field", "fixed_fire", "contrast", "radar"]

var english := false
var invert := false
var still := false
var large := false
var detail := true
var auto_use := false
var mute := false
var captions := true
var fixed_field := false
var fixed_fire := false
var contrast := false
var radar := true
var difficulty := 1
var aim_help := 1
var turn := 10
var fov := 66
var effects := 8
var music := 5
var ambient := 5
var pace := 10
var bindings := DEFAULT_KEYS.duplicate()
var best := [0, 0, 0]
var slot := {}
var night_slot := {}
var path := SAVE
var night_best := [0,0,0]
var allowed := false
var writable := true

func bind(which: String, code: int) -> bool:
	if not bindings.has(which) or code in RESERVED or code <= 0 or code >= 0x02000000:
		return false
	var other: Variant = bindings.find_key(code)
	if other != null:
		bindings[other] = bindings[which]
	bindings[which] = code
	return true

func key(action: String) -> String:
	var name := OS.get_keycode_string(bindings[action])
	if name == "Space" and not english:
		return "Medzerník"
	return name

func number(value: Variant) -> bool:
	return typeof(value) in [TYPE_INT, TYPE_FLOAT] and is_finite(float(value))

func whole(value: Variant, limit := 9999999) -> bool:
	return number(value) and value >= 0 and value <= limit and value == floorf(value)

func usable(data: Variant, night := false) -> bool:
	if data is not Dictionary or not data.has_all(["part", "stats", "level", "elapsed", "retries"]):
		return false
	var offset := 8 if night else 0
	if not whole(data.part, offset+7) or data.part < offset or not whole(data.level, 2):
		return false
	if not whole(data.retries) or not number(data.elapsed) or data.elapsed < 0 or data.elapsed > 9999999:
		return false
	if night:
		if not whole(data.get("v"), 1) or data.v != 1 or not whole(data.get("kit"), Patrol.Watch.RELIEF):
			return false
		if not whole(data.get("route"), Patrol.Watch.SIREN) or (data.part < 12) != (data.route == 0):
			return false
	if data.stats is not Array or data.stats.size() != 11:
		return false
	for value in data.stats:
		if not whole(value):
			return false
	# Only buoy tapes from completed yards can be present at handover.
	var mask := int(data.stats[7])
	var count := 0
	for i in range(offset, int(data.part)):
		if mask & (1 << i):
			mask ^= 1 << i
			count += 1
	var completed := int(data.part) - offset
	return mask == 0 and data.stats[8] == count and data.stats[9] == completed and data.stats[10] <= completed

func validated(value: Variant, night: bool) -> Dictionary:
	if not usable(value, night):
		return {}
	# Rebuild from known fields only. JSON numbers are read as floats.
	var clean := {"part": int(value.part), "level": int(value.level), "elapsed": float(value.elapsed),
		"retries": int(value.retries), "stats": []}
	for scalar in value.stats:
		clean.stats.append(int(scalar))
	if night:
		clean.merge({"v": 1, "route": int(value.route), "kit": int(value.kit)})
	return clean

func scores(value: Variant) -> Array:
	var entries := [0, 0, 0]
	if value is Array and value.size() == entries.size():
		for i in entries.size():
			if whole(value[i]):
				entries[i] = int(value[i])
	return entries

func unpack(raw: String) -> bool:
	var loaded := JSON.new()
	if raw.length() > 8192 or loaded.parse(raw) != OK or loaded.data is not Dictionary:
		return false
	var data: Dictionary = loaded.data
	for name in FLAGS:
		if typeof(data.get(name)) == TYPE_BOOL:
			set(name, data.get(name))
	for name in BOUNDS:
		if number(data.get(name)):
			set(name, int(clampf(data[name], BOUNDS[name][0], BOUNDS[name][1])))
	if data.get("keys") is Dictionary:
		for name in DEFAULT_KEYS:
			var code: Variant = data.keys.get(name)
			if whole(code, 0x01ffffff):
				bind(name, int(code))
	best = scores(data.get("best"))
	night_best = scores(data.get("night_best"))
	slot = validated(data.get("slot"), false)
	night_slot = validated(data.get("night"), true)
	return true

func recover() -> void:
	if not allowed or not FileAccess.file_exists(path):
		return
	var f := FileAccess.open(path, FileAccess.READ)
	if f and f.get_length() <= 8192:
		unpack(f.get_as_text())
		f.close()

func pack() -> String:
	var data := {"keys": bindings, "slot": slot, "best": best, "night": night_slot, "night_best": night_best}
	for name in FLAGS:
		data[name] = get(name)
	for name in BOUNDS:
		data[name] = get(name)
	return JSON.stringify(data)

func store() -> void:
	if not allowed:
		return
	var data := pack()
	var f := FileAccess.open(path, FileAccess.WRITE)
	writable = f != null
	if f:
		writable = f.store_string(data)
		f.close()
		writable = writable and FileAccess.get_file_as_string(path) == data

func remember(p: Patrol) -> void:
	# Use the pre-combat snapshot, never part of a live encounter. A
	# decision on 06B is reversible until the lift reaches the viaduct.
	var saved := {"part": p.index(), "level": p.level, "elapsed": p.tick_time,
		"retries": p.attempts, "stats": p.backup.duplicate()}
	if p.upstream():
		saved.merge({"v": 1, "kit": p.watch.kit, "route": p.watch.route if p.index() >= 12 else 0})
		night_slot = saved
	else:
		slot = saved
	store()

func resume(p: Patrol, night := false) -> bool:
	var saved := night_slot if night else slot
	if not usable(saved, night):
		return false
	var index := int(saved.part)
	p.voyage(int(saved.level), night, int(saved.get("kit", 0)))
	if night:
		p.watch.route = int(saved.route)
	for i in p.backup.size():
		p.backup[i] = int(saved.stats[i])
	p.events.clear()
	p.enter(index >> 1, index % 2, true)
	p.attempts = int(saved.retries)
	p.tick_time = float(saved.elapsed)
	return true

func record(p: Patrol) -> void:
	if p.upstream():
		night_best[p.level] = maxi(night_best[p.level], p.total)
		night_slot = {}
	else:
		best[p.level] = maxi(best[p.level], p.total)
		slot = {}
	store()

func adjust(key_name: String, change: int) -> void:
	if key_name in FLAGS:
		set(key_name, not get(key_name))
	if BOUNDS.has(key_name):
		var r: Array = BOUNDS[key_name]
		var step := 3 if key_name == "fov" else 1
		var value := int(get(key_name)) + step * change
		if value > r[1]:
			value = r[0]
		elif value < r[0]:
			value = r[1]
		set(key_name, value)
	store()
