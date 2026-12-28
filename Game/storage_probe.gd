extends RefCounted
## Opt-in verification on release builds uses a separate, fixed test file.
## Every stage runs in a fresh process, or a fresh page on the same origin.
const Wire := preload("res://wire.gd")
const Patrol := preload("res://patrol.gd")
const Pilot := preload("res://pilot.gd")
const Watch := Patrol.Watch
const TEST_SAVE := "user://brezova-verification-1.json"
const TEST_MAIL := "user://brezova-verification-mail.json"
const POST := preload("res://post_runner.gd")
const PostPilot := preload("res://post_pilot.gd")

static func verify(stage: String) -> bool:
	var settings := Wire.new()
	settings.path = TEST_SAVE
	settings.post.path = TEST_MAIL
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
	if stage.begins_with("mail-"):
		var old := FileAccess.get_sha256(TEST_SAVE)
		var ok := verify_mail(stage,settings)
		return ok and old.length()==64 and old==FileAccess.get_sha256(TEST_SAVE)
	return stage == "read"

static func verify_mail(stage: String, settings: Wire) -> bool:
	var courier := POST.new()
	var driver := PostPilot.new()
	driver.branch = POST.BELL
	if stage=="mail-seed":
		courier.begin(1)
		while courier.yard<POST.TALONS and driver.ticks<8000:
			driver.advance(courier)
		if courier.yard!=POST.TALONS or courier.hauled!=3 or courier.side!=POST.BELL:
			return false
		settings.remember(courier)
		return settings.post.writable and settings.post.allowed and FileAccess.file_exists(TEST_MAIL)
	if stage=="mail-finished":
		return settings.post.slot.is_empty() and settings.post.best[1]>0 and not settings.post.resume(courier)
	if stage!="mail-read" or not settings.post.resume(courier):
		return false
	if courier.side!=POST.BELL or courier.yard!=POST.TALONS or courier.hauled!=3 or courier.perfect>5:
		return false
	while courier.state not in [POST.DEAD,POST.WON] and driver.ticks<7200:
		driver.advance(courier)
	if courier.state!=POST.WON or courier.index()!=23 or courier.side!=POST.BELL:
		return false
	settings.record(courier)
	return settings.post.writable and settings.post.slot.is_empty() and settings.post.best[1]>0
