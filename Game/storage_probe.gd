extends RefCounted
## Opt-in verification on release builds uses a separate, fixed test file.
## Every stage runs in a fresh process, or a fresh page on the same origin.
const Wire := preload("res://wire.gd")
const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")
const Watch := Patrol.Watch
const TEST_SAVE := "user://brezova-verification-1.json"

static func verify(stage: String) -> bool:
	var settings := Wire.new()
	settings.path = TEST_SAVE
	settings.allowed = true
	var p := Patrol.new()
	if stage == "seed":
		settings.still = true
		p.voyage(2)
		settings.remember(p)
		p.voyage(1, true, Watch.RELIEF)
		var pilot := Pilot.new()
		pilot.route_choice = Watch.SIREN
		while p.index() < 12 and pilot.age < 16000 and p.state != Patrol.DEAD:
			pilot.advance(p)
		if p.index() != 12 or p.hauled != 4 or p.watch.route != Watch.SIREN:
			return false
		var winner := Patrol.new()
		winner.voyage(2, true)
		winner.total = 22800
		settings.record(winner)
		settings.remember(p)
		return settings.writable
	settings.recover()
	if not settings.still or not settings.resume(p) or p.upstream() or p.level != 2:
		return false
	if settings.night_best != [0, 0, 22800] or settings.best != [0, 0, 0]:
		return false
	if stage == "fallback":
		return settings.night_slot.is_empty() and not settings.resume(p, true)
	if not settings.resume(p, true) or p.watch.kit != Watch.RELIEF or p.watch.route != Watch.SIREN:
		return false
	if p.level != 1 or p.index() != 12 or not p.pressing() or p.hauled != 4 or p.total <= 0:
		return false
	if stage == "damage":
		settings.night_slot.route = 0 # Invalid after 06B.
		settings.store()
		return settings.writable
	return stage == "read"
