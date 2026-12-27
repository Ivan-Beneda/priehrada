extends "res://engrave.gd"
## Visual equivalents of shots, incoming salvos, pressure and radio traffic.
## The reticle is on the physical centre ray. No cosmetic camera roll.

var offbeat := ""
var notice_age := 0.0
var saved_title := ""
var jump_warning := false
var mortar_warning := false
var mouse_free := false

func announce(text: String, seconds := 1.7) -> void:
	saved_title = text
	notice_age = seconds

func meter(x: float, y: float, width: float, value: float, ink: Color, d := 6.0, count := 1) -> void:
	var gap := 2.0 if count > 1 else 0.0
	var part := (width + gap) / count - gap
	for j in count:
		var left := x + j * (part + gap)
		block(left, y, part, d, FAINT)
		var fill := clampf(value * count - j, 0, 1)
		if fill > 0.001:
			block(left, y, fill * part, d, ink)

func reticle(centre: Vector2) -> void:
	var target := p.closest(p.look())
	var powered := p.coil_target(p.look()) or p.watch.visible_lamp(p.eye(),p.look(),p.dock,p.yard,p.assist) >= 0
	var blocked := not powered and target and (p.dynamo > 0 or target.armoured() or (target == p.captain and p.linked()))
	var active := powered or (target and not blocked)
	var ink := BRASS if blocked else AQUA if active or p.guard else WHITE
	if cfg.contrast and not active and not blocked:
		ink = Color("fff850")
	var thickness := 3.21 if cfg.contrast else 2.17
	var spread := 5.32 + (0.0 if cfg.still else 3.19 * p.trigger / Patrol.HOLD)
	if active or blocked:
		spread += 1.21
	if helm.focus:
		spread -= 1.4
	if blocked:
		ring(centre, 12.2, INK, thickness + 2.0)
		ring(centre, 12.2, ink, thickness)
	for j in 4:
		var arm := Vector2.RIGHT.rotated(j * TAU / 4.0)
		var a := centre + arm * spread
		var b := centre + arm * (spread + 6.12)
		line(a - arm, b + arm, INK, thickness + 2.46)
		line(a, b, ink, thickness)
		if p.hit_time > 0:
			var diagonal := arm.rotated(PI / 4.0)
			line(centre + diagonal * 9.0, centre + diagonal * 17.0, INK, 4.36)
			line(centre + diagonal * 10.0, centre + diagonal * 16.3, WHITE, 2.13)
	dot(centre, thickness + 0.58, INK)
	dot(centre, thickness - 0.5, ink)
	if p.guard or p.saved > 0:
		for j in 2:
			var lower := j * PI - 0.91
			arc(centre, 33, lower, lower + 1.82, INK, 6.12)
			arc(centre, 33, lower, lower + p.strength * 0.0182, AQUA, 3.63)
	if p.servicing or (p.state == Patrol.REROUTE and p.watch.pad > 0.0):
		var ratio := p.dial if p.servicing else p.watch.pad
		arc(centre, 31, -PI/2, TAU-PI/2, INK, 7)
		arc(centre, 31, -PI/2, ratio*TAU-PI/2, AQUA, 4.33)
	if p.hurt_time > 0.0:
		var diff := p.damage_from - p.eye()
		var angle := atan2(diff.x, -diff.z) - p.yaw - PI * 0.5
		var size := minf(96, h * 0.18)
		arc(centre, size, angle - .49, angle + .49, INK, 8.0)
		arc(centre, size, angle - .49, angle + .49, RED, 4.7)
		var out := Vector2.from_angle(angle)
		poly([centre + out * (size + 15), centre + out * size + out.orthogonal() * 6,
			centre + out * size - out.orthogonal() * 6], RED)

func code_strip(x: float, y: float, width: float, compact: bool) -> void:
	var size_px := 20.0 if compact else 27.0
	for i in p.watch.sequence.size():
		var ink := BRASS if i == p.watch.pointer else AQUA if i < p.watch.pointer else FAINT
		if i == p.watch.pointer and p.watch.mistake > 0:
			ink = RED
		var cell := width / p.watch.sequence.size()
		var start := x + cell*i
		block(start, y, cell-4, size_px, ink)
		if i == p.watch.pointer:
			block(start, y+size_px+1, cell-4, 2.4, WHITE)
		elif i < p.watch.pointer:
			line(Vector2(start+2,y+size_px-2),Vector2(start+cell-6,y+2),INK,1.8)
		var digit := str(1 + int(p.watch.sequence[i]))
		write(start + (cell-4)*0.5,y + size_px*0.79,digit,size_px*0.85,INK if i <= p.watch.pointer else MIST,MONO,CENTRE,cell-5)

func status() -> void:
	var pad := 11.0 if narrow or squat else 22.0
	var x := pad
	var y := pad
	var compact := squat or narrow
	var tall := 47.0 if compact else 67.0
	var span := 191.0 if compact else 251.0
	var plate_ink := INK if cfg.contrast else GLASS
	plate(x, y, span, tall, plate_ink, 10)
	block(x, y, 4.0, tall, ORANGE)
	write(x+13,y+(17 if compact else 22),cfg.code(p.index()),15 if compact else 17,BRASS,MONO)
	write(x+(52 if compact else 61), y+(17 if compact else 22), cfg.area(p).to_upper(), 16 if compact else 19, MIST, FACE, LEFT, span-72)
	if p.state == Patrol.RELAY:
		code_strip(x+11,y+(22 if compact else 30),span-19,compact)
	else:
		write(x+13,y+(38 if compact else 53),cfg.task(p),21 if compact else 27,WHITE,HEAVY,LEFT,span-19)
	if p.watch.active():
		meter(x+6, y+tall-3, span-22, p.watch.ratio(), AQUA if p.watch.nearby else BRASS, 3)
	elif p.state == Patrol.REROUTE:
		var outer := compact or w < 926
		var left := x if outer else x+span+8
		var top := y+tall+5 if outer else y
		if not outer:
			plate(left, top, 213, tall, plate_ink)
			write(left+12,top+23,t("1   STAVIDLÁ","1   GATES"),18,AQUA,MONO)
			write(left+12,top+50,t("2   SIRÉNA","2   SIREN"),18,BRASS,MONO)
	if p.state == Patrol.CROSS and p.bridge < 1:
		meter(x+6, y+tall-3, span-22, p.bridge, AQUA, 3)
	if not compact:
		var end_x: float = w - pad - (helm.buttons.pause[1] * 2.92 / unit if helm.touch else 0.0)
		var top_w := 167.0
		plate(end_x-top_w, y, top_w, tall, plate_ink)
		write(end_x-13, y+32, "%06d" % p.total, 29, PAPER, MONO, RIGHT)
		symbol("buoy", Vector2(end_x-top_w+21, y+49), 9, BRASS)
		write(end_x-top_w+37, y+55, str(p.hauled)+"/8", 15, WHITE, MONO)
		write(end_x-13, y+55, cfg.duration(p.tick_time), 15, MIST, MONO, RIGHT)
		if not helm.touch:
			var hint := t("P  PAUZA", "P  PAUSE") if not helm.pad else t("START  PAUZA", "START  PAUSE")
			write(end_x-6, y+tall+22,hint,15,WHITE,MONO,RIGHT,171,4)
	else:
		var edge: float = w - pad - (helm.buttons.pause[1] * 2.97 / unit if helm.touch else 0.0)
		var right_w := minf(123.0, edge - x - span - 6)
		plate(edge-right_w,y,right_w,tall,plate_ink)
		write(edge-9,y+19,"%06d" % p.total,17,WHITE,MONO,RIGHT,right_w-14)
		symbol("buoy", Vector2(edge-right_w+13,y+32),7,BRASS)
		write(edge-9,y+37,str(p.hauled)+"/8",14,MIST,MONO,RIGHT)
	if p.captain:
		var width := minf(w-(34 if compact else 541),328.0)
		x = (w-width)*0.5
		y = tall+pad+5 if compact else pad
		plate(x, y, width, 34, plate_ink, 5)
		var boss := t("STRÁŽCA", "LOCK KEEPER") if p.upstream() else t("KARUSEL", "CAROUSEL")
		write(w/2, y+19,boss + "    " + str(1+p.captain.phase) + "/3",17,WHITE,HEAVY,CENTRE,width-13)
		meter(x+9,y+23,width-18,p.captain.health/p.captain.maximum,ORANGE,6,3)

func instruments() -> void:
	var pad := 11.0 if squat or narrow else 22.0
	var x := pad
	var y := h - pad - 67
	var plate_ink := INK if cfg.contrast else GLASS
	var hp := BRASS if p.armour <= 35 else WHITE
	var power := AQUA if p.lock <= 0 else ORANGE
	var heat := ORANGE if p.hot > 0 else BRASS
	var heat_ratio := p.heat / 100.0
	if helm.touch or narrow:
		var inset: float = helm.buttons.fire[1] * 5.6 / unit if helm.touch else 0.0
		var width := minf(335, w - pad * 2.0)
		var height := 39.0
		y = h - pad - height
		if helm.touch and (narrow or w - inset * 1.64 < 279):
			y = pad + 53.0 + (38.0 if p.captain else 0.0)
		elif helm.touch:
			width = minf(295,w - inset * 1.68)
		x = (w-width)*0.5
		plate(x,y,width,height,plate_ink,6)
		var d := width / 3.0
		for i in 3:
			var colour: Color = [hp,power,heat][i]
			var key: String = ["armour","guard","heat"][i]
			var val: float = [p.armour, p.strength, p.heat][i]
			symbol(key, Vector2(x+15+i*d,y+15),8,colour)
			write(x+d*(i+1)-10,y+22,str(ceili(val)),18,colour,MONO,RIGHT,d-29)
			meter(x+10+i*d,y+27,d-20,val*0.01,colour,5)
		return
	var ww := 234.0 if squat else 286.0
	var tall := 53.0 if squat else 67.0
	y = h-pad-tall
	plate(x,y,ww,tall,plate_ink)
	symbol("armour",Vector2(x+25,y+tall*.5),13,hp)
	write(x+48, y+tall*.5+14,str(ceili(p.armour)),39,hp,HEAVY)
	var offset := 115.0
	var margin := ww-offset-13
	symbol("guard",Vector2(x+offset,y+tall*.27),9,power)
	meter(x+offset+19,y+tall*.27-4,margin-18,p.strength*.01,power,8,5)
	symbol("dash",Vector2(x+offset,y+tall*.68),8,PAPER)
	meter(x+offset+19,y+tall*.68-3,margin-18,1.0-p.rest/Patrol.RECHARGE,PAPER,5)
	var panel := 168.0 if squat else 193.0
	x = w-pad-panel
	plate(x,y,panel,tall,plate_ink)
	symbol("heat",Vector2(x+23,y+tall*.39),10,heat)
	var name := cfg.outfit(p.watch.kit).to_upper() if p.upstream() else t("TEPLO","HEAT")
	write(x+44,y+tall*.39+6,name,17,MIST,FACE)
	if p.upstream() and p.watch.kit == Patrol.Watch.ARC and p.state == Patrol.DEFEND:
		meter(x+13,y+tall-6,panel-29,p.circuit/4.0,AQUA,3,4)
	write(x+panel-14,y+tall*.39+7,str(ceili(p.heat))+"%",20,heat,MONO,RIGHT)
	meter(x+13,y+tall*.64,panel-29,heat_ratio,heat,9,10)

func touch_keys() -> void:
	var r := unit
	unit = 1.0
	for name in helm.buttons:
		var at: Vector2 = helm.buttons[name][0]
		var size_px: float = helm.buttons[name][1]
		if name == "stick":
			at = helm.centre
			dot(at, size_px, Color("07212369"))
			ring(at, size_px, Color("fff9d6c5"), 2.2)
			dot(at + helm.stick * size_px * 0.69, size_px * 0.39, Color("fffbe6ef"))
		else:
			var active: bool = helm.down.has(name) or (name == "guard" and p.guard)
			var tone := ORANGE if name == "fire" else AQUA if name == "guard" else PAPER
			dot(at,size_px, tone if active else Color("082531be"))
			ring(at,size_px,INK if active else tone,2.1)
			symbol(name,at,size_px*0.53,INK if active else tone)
			if name == "dash" and p.rest > 0:
				arc(at, size_px - 4.0, -PI*0.5, TAU * (1.0 - p.rest / Patrol.RECHARGE) - PI*0.5, BRASS, 2.3)
	unit = r

func direction_marker(point: Vector3, ink: Color, objective: bool, label := "") -> void:
	var centre := Vector2(w,h)*0.5
	var diff := point - p.eye()
	var yaw := wrapf(atan2(diff.x, -diff.z) - p.yaw, -PI, PI)
	var dir := Vector2(sin(yaw), -cos(yaw))
	var at := lens.unproject_position(point) / unit
	var bounds := Rect2(48, 101 if not narrow else 148, w-96, h-(209 if not narrow else 298))
	if lens.is_position_behind(point) or not bounds.has_point(at):
		var radius := minf(w * 0.37, h * 0.315)
		var edge := centre + dir * radius
		if helm.touch and dir.x > 0.3 and dir.y > .18:
			edge = centre + dir * (radius * 0.75)
		var side := dir.orthogonal()
		dot(edge, 13.9 if objective else 10.8, GLASS)
		var tip := 9.7 if objective else 7.7
		poly([edge + dir*tip,edge-dir*tip*.62+side*tip*.69,edge-dir*tip*.24,edge-dir*tip*.62-side*tip*.69],ink)
		if objective:
			write(edge.x,edge.y+30,"%d m" % ceili(diff.length()),14,WHITE,MONO,CENTRE,52,4)
	elif objective:
		var axis := 13.8 if squat else 17.7
		if at.distance_to(centre) < 33:
			at.y -= 36
		at.x = clampf(at.x,40,w-40)
		at.y = maxf(at.y,65)
		var a := Vector2.RIGHT * axis
		var b := Vector2.DOWN * axis
		poly([at-a,at-b,at+a,at+b],INK)
		stroke([at-a,at-b,at+a,at+b,at-a],ink,2.2)
		if not label.is_empty():
			write(at.x,at.y+6,label,18,ink,HEAVY,CENTRE)
		elif p.state == Patrol.DEFEND:
			symbol("buoy" if p.watch.active() else "coil",at,axis*0.51,ink)
		elif p.state == Patrol.REPAIR:
			symbol("use",at,axis*0.51,ink)
		else:
			symbol("flag",at,axis*.53,ink)
		write(at.x,at.y-axis-7,"%d m" % ceili(diff.length()),15,WHITE,MONO,CENTRE,61,4)

func locate() -> void:
	var objective := p.objective()
	if p.state == Patrol.REROUTE:
		for i in 2:
			direction_marker(Patrol.Watch.SWITCHES[i]+Vector3.UP*3.1,AQUA if i == 0 else BRASS,true,str(i+1))
	elif objective != Vector3.INF and not p.nearby and not (p.watch.active() and p.watch.nearby):
		if p.state == Patrol.RELAY:
			var id := int(p.watch.sequence[p.watch.pointer])
			if lens.is_position_behind(objective) or not lens.is_position_in_frustum(objective):
				direction_marker(objective, BRASS, true, str(1+id))
		else:
			direction_marker(objective, AQUA, true)
	if not p.rescued(p.yard) and cfg.radar and p.state in [Patrol.REPAIR,Patrol.CROSS,Patrol.EXIT]:
		var place: Vector3 = p.dock.beacons[p.yard] + Vector3.UP * 0.91
		if not lens.is_position_behind(place):
			var mark := lens.unproject_position(place) / unit
			if Rect2(24,104,w-48,h-211).has_point(mark) and mark.distance_to(Vector2(w,h)*0.5)>37:
				dot(mark,12.5,GLASS)
				symbol("buoy",mark,8.5,BRASS)
	jump_warning = false
	mortar_warning = false
	for bolt in p.bolts:
		if bolt.fuse > 0 and bolt.pos.distance_to(p.boots) <= bolt.radius:
			mortar_warning = true
			if bolt.left < 0.47:
				jump_warning = true
		if not bolt.ring or bolt.spent:
			continue
		var diff := Vector2(p.boots.x-bolt.pos.x,p.boots.z-bolt.pos.z).length() - bolt.range_m
		if diff > 0 and diff < (6.7+1.5*p.level)*0.52:
			jump_warning = true
	for bot in p.bots:
		var visible := not lens.is_position_behind(bot.pos)
		var top := bot.pos + Vector3.UP*(bot.radius+0.32)
		var at := lens.unproject_position(top) / unit
		var bounds := Rect2(22,53,w-44,h-103)
		if not visible or not bounds.has_point(at):
			if cfg.radar:
				direction_marker(bot.pos, RED if bot.warning() else BRASS, false)
			continue
		if not p.dock.sight(p.eye(), bot.pos):
			continue
		var margin := 22.0 if squat else 27.0
		at.x = clampf(at.x,margin+3,w-margin-3)
		if bot != p.captain and (bot.warning() or bot.health < bot.maximum or cfg.radar):
			block(at.x-margin,at.y-3,2*margin,6,INK)
			block(at.x-margin+1.3,at.y-1.6,(2*margin-2.6)*bot.health/bot.maximum,3.2,BRASS if bot.armoured() else ORANGE)
		if bot.warning():
			var origin := at-Vector2.DOWN*16
			dot(origin,10.2,INK)
			if bot.arc:
				symbol("hop",origin,7,BRASS)
			else:
				write(origin.x,origin.y+6,"!",18,BRASS,HEAVY,CENTRE)
			arc(origin,11.4,-PI*0.5,bot.wind*TAU-PI*0.5,ORANGE,2.37)
		elif bot.tether > 0:
			dot(at-Vector2.DOWN*14,9.42,INK)
			symbol("armour",at-Vector2.DOWN*14,6.19,AQUA)
		elif bot.armoured():
			dot(at-Vector2.DOWN*14,9.42,INK)
			symbol("guard",at-Vector2.DOWN*14,6.19,AQUA)

func cue() -> String:
	if jump_warning:
		return t("SKOČ", "JUMP")
	if mortar_warning:
		return t("Opusť kruh", "Leave the ring")
	if p.state == Patrol.REROUTE:
		if p.watch.spot < 0:
			if not narrow and not squat and w >= 926:
				return ""
			return t("1   Stavidlá     /     2   Siréna","1   Gates     /     2   Siren")
		var name := t("Stavidlá", "Gates") if p.watch.spot == 0 else t("Siréna", "Siren")
		var key := "X" if helm.pad else cfg.key("use")
		return name if p.automatic else t("Podrž ","Hold ") + key + "    " + name
	if p.state == Patrol.RELAY:
		if p.watch.mistake > 0:
			return t("Traf relé ", "Hit relay ") + str(1 + int(p.watch.sequence[p.watch.pointer]))
		var id := int(p.watch.sequence[p.watch.pointer])
		if not p.dock.sight(p.eye(),p.watch.relay(id,p.yard)):
			return t("Relé je za prekážkou", "Relay behind cover")
	if p.primed:
		return t("Tlaková vlna", "Pressure wave")
	if p.nearby and p.state == Patrol.REPAIR:
		if p.servicing:
			return t("Zapájam", "Connecting")
		var hand := "X" if helm.pad else cfg.key("use")
		return hand + t("   Zapnúť rozvádzač","   Start switchgear")
	if p.hot > 0:
		return t("Chladenie pušky", "Rifle venting")
	if p.saved > 0:
		return t("Odraz", "Reflected")
	if p.blocked > 0:
		if p.dynamo > 0:
			return t("Traf cievku", "Hit the coil")
		if p.linked():
			return t("Znič sprievod", "Disable escort")
		return t("Počkaj na otvorenie panciera", "Wait for the armour to open")
	if p.lock > 0:
		return t("Pole sa nabíja", "Recharging field")
	if p.watch.active() and not p.watch.nearby and p.awakened:
		return t("Vráť sa k Lucerne", "Return to the Lantern")
	return ""

func toast(text: String, y: float, px: float, tone: Color, span: float, emblem := false) -> void:
	var factor := 38.0 if emblem else 0.0
	var extent := minf(text_width(text,px) + 32 + factor, span)
	var tall := px + 13.0
	var x := (w-extent)*0.5
	plate(x,y,extent,tall,INK if cfg.contrast else GLASS,7)
	if emblem:
		symbol("radio",Vector2(x+20,y+tall*.5),10,AQUA)
		block(x+38,y+7,1,tall-14,STEEL)
	write(w*.5 + factor*.5,y + tall*.5 + px*.327,text,px,tone,FACE,CENTRE,extent-22-factor)

func instructions() -> void:
	var y := h - 54
	var width := w-40
	var px := 22
	if helm.touch or narrow:
		y = 118 if narrow else 71 if squat else 101
		if p.captain:
			y += 39
		width = minf(w-21, 534)
		px = 18
	elif squat:
		y = 66
		if p.captain:
			y += 39
		width = minf(w-21,510)
		px = 18
	else:
		width = maxf(241,w-651)
	var story := cfg.notice(p)
	if notice_age > 0:
		story = saved_title
	if not p.awakened and p.index() in [0,8]:
		if helm.touch:
			story = t("Vľavo kráčaj, vpravo mier. Podrž terč na streľbu.", "Move on the left. Aim on the right. Hold the target to fire.")
		elif helm.pad:
			story = t("Ľavá páčka pohyb    RT streľba    LT odraz","Left stick move    RT fire    LT reflect")
		else:
			var move := cfg.key("north")+cfg.key("west")+cfg.key("south")+cfg.key("east")
			story = move + t(" pohyb    Ľavé streľba    Pravé odraz"," move    Left fire    Right reflect")
			if mouse_free:
				story = move + t(" pohyb    Ťahaj myšou alebo mier šípkami    "," move    Drag or aim with arrows    ")
				story += cfg.key("fire") + t(" streľba    "," fire    ") + cfg.key("guard") + t(" odraz"," reflect")
	elif not cfg.captions and notice_age <= 0:
		story = ""
	if not story.is_empty():
		var marker := not (narrow or squat or width < 381)
		if text_width(story, px) > width - (67 if marker else 24) and not helm.touch and not narrow and not squat:
			y = h-137
			width = minf(w-36,694.0)
		toast(story,y,px,WHITE,width,marker)
	offbeat = cue()
	if offbeat != "":
		var at := h*.5 + minf(h*.116,79.0)
		toast(offbeat,at,21 if not squat else 17,BRASS if p.saved<=0 else AQUA, minf(w-46,350))

func hud() -> void:
	if p.state in [Patrol.WON, Patrol.ARRIVAL]:
		var text := t("Prvý spoj po búrke. Brezová, koniec hlásenia.", "First crossing after the storm. Brezová signing off.")
		if p.upstream():
			text = t("Nina, dispečing. Vidím svetlá na móle.", "Nina at dispatch. I see lights on the pier.")
			if p.hauled == 8:
				text = t("Mám spojenie. Počujem ich oboch!", "Radio is up. I can hear both of them!")
		if cfg.captions:
			toast(text, h-66, 23, PAPER, minf(w-42,622), true)
		return
	if helm.touch:
		helm.layout(Vector2(w,h)*unit)
	locate()
	status()
	instruments()
	instructions()
	reticle(Vector2(w,h)*.5)
	if helm.touch:
		touch_keys()
