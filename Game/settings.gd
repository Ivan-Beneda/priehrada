extends RefCounted
## Local settings and one resumable checkpoint. Only primitive numbers,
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

func usable(data: Variant) -> bool:
	if data is not Dictionary or not data.has_all(["part", "stats", "level", "elapsed", "retries"]):
		return false
	for field in ["part", "level", "elapsed", "retries"]:
		if typeof(data[field]) not in [TYPE_INT, TYPE_FLOAT] or data[field] < 0 or data[field] > 9999999:
			return false
	if data.part > 7 or data.level > 2 or data.stats is not Array or data.stats.size() != 11:
		return false
	for value in data.stats:
		if typeof(value) not in [TYPE_INT, TYPE_FLOAT] or value < 0 or value > 9999999:
			return false
	return data.stats[7] < 256 and data.stats[8] <= 8 and data.stats[9] == data.part and data.stats[10] <= data.part

func unpack(raw: String) -> bool:
	var loaded := JSON.new()
	if raw.length() > 8192 or loaded.parse(raw) != OK or loaded.data is not Dictionary:
		return false
	var data: Dictionary = loaded.data
	for name in FLAGS:
		if typeof(data.get(name)) == TYPE_BOOL:
			set(name, data.get(name))
	for name in BOUNDS:
		if typeof(data.get(name)) in [TYPE_FLOAT, TYPE_INT]:
			set(name, clampi(int(data[name]), BOUNDS[name][0], BOUNDS[name][1]))
	if data.get("keys") is Dictionary:
		for name in DEFAULT_KEYS:
			var code: Variant = data.keys.get(name)
			if typeof(code) in [TYPE_INT, TYPE_FLOAT]:
				bind(name, int(code))
	if data.get("best") is Array and data.best.size() == 3:
		for i in 3:
			if typeof(data.best[i]) in [TYPE_INT, TYPE_FLOAT]:
				best[i] = clampi(int(data.best[i]), 0, 9999999)
	if usable(data.get("slot")):
		slot = data.slot
	return true

func recover() -> void:
	if not allowed or not FileAccess.file_exists(SAVE):
		return
	var f := FileAccess.open(SAVE, FileAccess.READ)
	if f and f.get_length() <= 8192:
		unpack(f.get_as_text())
		f.close()

func pack() -> String:
	var data := {"keys": bindings, "slot": slot, "best": best}
	for name in FLAGS:
		data[name] = get(name)
	for name in BOUNDS:
		data[name] = get(name)
	return JSON.stringify(data)

func store() -> void:
	if not allowed:
		return
	var data := pack()
	var f := FileAccess.open(SAVE, FileAccess.WRITE)
	writable = f != null
	if f:
		writable = f.store_string(data)
		f.close()
		writable = writable and FileAccess.get_file_as_string(SAVE) == data

func remember(p: Patrol) -> void:
	# Use the pre-combat snapshot, never part of a live encounter.
	slot = {"part": p.index(), "level": p.level, "elapsed": p.tick_time,
		"retries": p.attempts, "stats": p.backup.duplicate()}
	store()

func resume(p: Patrol) -> bool:
	if not usable(slot):
		return false
	var index := int(slot.part)
	p.voyage(int(slot.level))
	for i in p.backup.size():
		p.backup[i] = int(slot.stats[i])
	p.events.clear()
	p.enter(index >> 1, index % 2, true)
	p.attempts = int(slot.retries)
	p.tick_time = float(slot.elapsed)
	return true

func record(p: Patrol) -> void:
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
