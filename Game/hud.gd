extends "res://kit.gd"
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

func bulb(at: Vector2, r: float, ink: Color, lit: bool) -> void:
	dot(at,r+1.3,GRAPHITE)
	dot(at,r,BEZEL)
	dot(at,r*0.78,GRAPHITE)
	dot(at,r*0.64,ink if lit else ink.darkened(0.64))
	arc(at,r*0.47,3.54,4.87,Color("fffff68c"),r*0.17)

func code_strip(at: Vector2, small: bool) -> void:
	# Lamps become outlined numbers in the same order as the physical relays.
	var slots := p.watch.sequence.size()
	var interval := 32.0 if small else 40.0
	for i in slots:
		var live := i == p.watch.pointer
		var done := i < p.watch.pointer
		var ink := AMBER if live else SEA if done else SILVER
		if live and p.watch.mistake > 0:
			ink = HOT
		var centre := at+Vector2.RIGHT*interval*(i-0.5*(slots-1))
		if i<slots-1:
			line(centre,centre+Vector2.RIGHT*interval,GRAPHITE,4.1)
			line(centre,centre+Vector2.RIGHT*interval,BEZEL,1.9)
		var r := 13.79 if small else 16.3
		bezel(centre,r,ink if done or live else RUBBER)
		if live:
			poly([centre+Vector2(-5,r+7),centre+Vector2(5,r+7),centre+Vector2(0,r+1)],ink)
		if done:
			stroke([centre+Vector2(-5,0),centre+Vector2(-0.2,4.5),centre+Vector2(5.5,-4.5)],GRAPHITE,2.52)
		else:
			write(centre.x,centre.y+5.9,str(1+int(p.watch.sequence[i])),17,GRAPHITE if live else WHITE,MONO,CENTRE,16.0)

func status() -> void:
	var small := squat or narrow
	var x := w*0.5
	var y := 18.5 if small else 30.0
	var radio_label := cfg.code(p.index())+"   "+cfg.area(p).to_upper()
	var task := cfg.task(p)
	var width := minf(270.0 if small else 344.0,w-139)
	if small:
		radio_label = cfg.code(p.index())+"   "+task
	else:
		write(x,y+26.0,task,23.5,WHITE,HEAVY,CENTRE,width,4)
	var px := 16.0 if small else 14.6
	var half := minf(text_width(radio_label,px,MONO),width)*0.5+13.0
	var ink := WHITE if small else ECRU
	write(x,y,radio_label,px,ink,MONO,CENTRE,width,4)
	if not small:
		# Each pair represents a pump station. The current contact glows amber.
		for i in 8:
			var side := -1.0 if i<4 else 1.0
			var index := 3-i if i<4 else i-4
			var lamp_at := Vector2(x+side*(half+index*11+floori(index*0.5)*3),y-6)
			var active := i==p.index()%8
			var passed := i<p.valves
			bulb(lamp_at,4.6 if active else 3.1,SEA if passed else AMBER if active else OXIDE,passed or active)
	if p.state==Patrol.RELAY:
		code_strip(Vector2(x,y+(24 if small else 53)),small)
	elif p.state==Patrol.REROUTE:
		var text := t("1  STAVIDLÁ      2  SIRÉNA","1  GATES      2  SIREN")
		write(x,y+(23 if small else 48),text,15 if small else 17,AMBER,MONO,CENTRE,w-104,4)
	elif p.watch.active() or (p.state==Patrol.CROSS and p.bridge<1.0):
		var value := p.watch.ratio() if p.watch.active() else p.bridge
		var pos := Vector2(x,y+(9 if small else 35))
		for i in 17:
			var offset := pos+Vector2((i-8)*6.52,0)
			var end := offset+Vector2.DOWN*(7 if i%4==0 else 4)
			var filled := i <= floori(value*16.0)
			line(offset,end,GRAPHITE,4.0)
			line(offset,end,SEA if filled else BEZEL,2.4)
	if p.captain:
		var bot := p.captain
		var mark := t("STRÁŽCA", "LOCK KEEPER") if p.upstream() else t("KARUSEL", "CAROUSEL")
		var at := lens.unproject_position(bot.pos+Vector3.UP*(bot.radius+0.38))/unit
		if not lens.is_position_behind(bot.pos) and Rect2(69,113,w-138,h-236).has_point(at):
			at.y -= 32
		else:
			at = Vector2(x,y+(28 if small else 61))
		var number := "   %d/3" % (1+bot.phase)
		write(at.x,at.y,mark+number,16,AMBER,HEAVY,CENTRE,124,4)
		var ratio := bot.health/bot.maximum
		for i in 12:
			var start := at+Vector2(-51 + i*8+(i>>2)*4,8)
			line(start,start+Vector2(6.6,0),GRAPHITE,6.12)
			line(start,start+Vector2(5.4,0),ORANGE if i < 12*ratio else BEZEL,3.1)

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
			if name=="use":
				ring(at,size_px-3.63,BRASS,1.87)
			symbol("hook" if name=="use" else name,at,size_px*0.53,INK if active else BRASS if name=="use" else tone)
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
			return ""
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

func transmission(story: String, closing := false) -> void:
	var small := narrow or squat or helm.touch
	var px := 17.8 if small else 21.0
	var x := 22.0 if small else 226.0
	var width := minf(w-44,506) if small else minf(w*0.63-x,436)
	var y := h-34.0
	if not small and not display_heat:
		x += 37.0
		width = maxf(221,width-37.0)
	if small or closing:
		x = w*0.5
		width = minf(w-36.0,607.0)
		y = h-41.0 if closing else (112.0 if narrow else 86.0 if squat else 145.0)
	if closing:
		px = 19.0 if small else 25.0
	var lines: Array[String] = []
	var last := ""
	for word in story.split(" ",false):
		var trial := word if last.is_empty() else last+" "+word
		if text_width(trial,px)>width and not last.is_empty():
			lines.append(last)
			last = word
		else:
			last = trial
	if not last.is_empty():
		lines.append(last)
	if not small or closing:
		y -= (lines.size()-1)*px*1.12
	if not small and not closing:
		var at := Vector2(x+8,y-px*1.4)
		var channel := t("DISPEČING","DISPATCH") if p.awakened else t("SPOJENIE","COMMS")
		symbol("radio",at,10.3,GRAPHITE,5.1)
		symbol("radio",at,9.7,AMBER,2.31)
		var count := t(" Z 3 LISTOV"," OF 3 CARDS") if p is Wire.Courier else t(" Z 8 BÓJÍ"," OF 8 BUOYS")
		write(x+29,at.y+4.9,channel+"   /   "+str(p.hauled)+count,14,AMBER,MONO,LEFT,width-36,4)
	for message in lines:
		write(x,y,message,px,WHITE,FACE,CENTRE if small or closing else LEFT,width,5)
		y += px*1.12

func instructions() -> void:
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
		transmission(story)
	offbeat = cue()
	if offbeat != "":
		var at := h*.5+minf(h*.116,79.0)
		var critical := jump_warning or mortar_warning
		var ink := SEA if p.saved>0 else AMBER
		if critical:
			ink = Color("ffe28a")
			var warning := Vector2(w*0.5,at-28)
			var tri := [warning+Vector2(-10,7),warning+Vector2(10,7),warning+Vector2(0,-10)]
			poly(tri,AMBER)
			stroke([tri[0],tri[1],tri[2],tri[0]],GRAPHITE,2.14)
			write(warning.x,warning.y+5,"!",14,GRAPHITE,HEAVY,CENTRE)
		write(w*0.5,at,offbeat,18 if squat else 23,ink,HEAVY,CENTRE,minf(w-50,362),4)

func hud() -> void:
	if p.state in [Patrol.WON, Patrol.ARRIVAL]:
		var text := t("Prvý spoj po búrke. Brezová, koniec hlásenia.", "First crossing after the storm. Brezová signing off.")
		if p.upstream():
			text = t("Nina, dispečing. Vidím svetlá na móle.", "Nina at dispatch. I see lights on the pier.")
			if p.hauled == 8:
				text = t("Mám spojenie. Počujem ich oboch!", "Radio is up. I can hear both of them!")
		if cfg.captions:
			transmission(text,true)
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
