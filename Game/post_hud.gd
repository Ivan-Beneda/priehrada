extends "res://hud.gd"
## V-9 sights. The dial and cable cursor are projected through the held lens.
## The pressure gauge stays in the same place as on the older service rifle.
## Floor warnings and off-screen grips have both shape and colour cues.

const Mail := preload("res://post_runner.gd")
const PORCELAIN := Color("fbf6e1")
const LEMON := Color("ffd451")
const CYAN := Color("69ffe9")
const SHADOW := Color("09202aeb")
var xhair := Vector2.ZERO

func keycap(action: String) -> String:
	if helm.touch:
		match action:
			"use": return t("HÁK","HOOK")
			"fire": return t("TERČ","FIRE")
			"guard": return t("ŠTÍT","GUARD")
			"hop": return t("SKOK","JUMP")
			"dash": return t("ÚHYB","DASH")
	if helm.pad:
		return {"use":"X","fire":"RT","guard":"LT","hop":"A","dash":"B"}[action]
	return cfg.key(action)

func cue() -> String:
	if p is not Mail:
		return super()
	var run := p as Mail
	var hook := keycap("use")
	var fire := t("Podrž terč","Hold fire") if helm.touch else keycap("fire")+t("   Páliť","   Fire")
	if p.state==Mail.ARRIVAL:
		return hook+t("   Preskočiť","   Skip")
	if run.travel_time>0:
		return ""
	if notice_age>0:
		return saved_title
	if run.sweep_age>0:
		if p.yard==Mail.TOWERS:
			if run.bait==run.balcony:
				return hook+t("   Hneď na druhú lávku","   Get across now")
			return t("Razník klesá","Stamp falling")
		if helm.touch:
			return t("Skok alebo úhyb","Jump or dash")
		return keycap("hop")+t("   Skok","   Jump")+"   /   "+keycap("dash")+t("   Úhyb","   Dash")
	var grip := run.trace(false,p.look())
	var hit := run.trace(true,p.look())
	if grip:
		match grip.kind:
			Mail.CHOOSE:
				if run.selected==grip.which:
					return hook+t("   Potvrdiť náklad","   Confirm load")
				return hook+t("   Listy · kryt","   Mail · cover") if grip.which<0 else hook+t("   Zvon · rušenie","   Bell · disrupt")
			Mail.PLATE,Mail.CLAW: return hook+t("   Strhnúť pancier","   Pull armour")
			Mail.HOOK:
				return hook+t("   Pritiahnuť sa","   Reel across")
			Mail.EXTRACT: return hook+t("   Vytiahnuť jadro","   Pull core")
	if p.hot>0:
		return t("Chladenie pušky","Rifle venting")
	if p.saved>0: return t("Odraz","Returned")
	if p.lock>0: return t("Štít sa dobíja","Recharging field")
	if hit or (not p.awakened and p.yard==Mail.GATE):
		return fire
	if p.yard==Mail.TOWERS and not run.completed and run.marks.is_empty():
		return t("Počkaj na znamenie","Wait for the signal")
	if p.yard==Mail.EYELET and not run.completed and run.rotor[0]+run.rotor[1]>0 and run.overload_time<=0:
		return keycap("guard")+t("   Odraz do oka","   Return to eye")
	if p.blocked>0:
		return t("Zamier na značku","Aim at a marker")
	if not run.marks.is_empty():
		var marker := run.marks[0]
		for visible in run.marks:
			if run.dock.sight(run.eye(),visible.at):
				marker = visible
				break
		if not run.dock.sight(run.eye(),marker.at):
			return t("Vykroč spoza krytu","Step out of cover")
		if not marker.shoots():
			return t("Zamier a stlač ","Aim and press ")+hook
		if helm.touch:
			return t("Mier pravým palcom","Aim with your right thumb")
		return t("Zamier na terč","Aim at the target")
	if not p.bots.is_empty() and p.closest(p.look()):
		return fire
	return ""

func line_pin(at: Vector2, symbol_: String, ink: Color, radius_: float) -> void:
	dot(at,radius_+1.031,SHADOW)
	ring(at,radius_-0.96,ink,1.83)
	if symbol_=="letter":
		var u := Vector2.RIGHT*radius_*0.606
		var v := Vector2.DOWN*radius_*0.39
		stroke([at-u-v,at+u-v,at+u+v,at-u+v,at-u-v,at,at+u-v],ink,1.69)
	else:
		symbol(symbol_,at,radius_*0.553,ink)

func post_marker(run: Mail, point: Vector3, icon: String, ink: Color, important: bool, action: String) -> void:
	var direction := lens.to_local(point)
	var size := 13.86 if compact else 15.58
	var dest := lens.unproject_position(point)/unit if direction.z<0 else xhair
	var route := Vector2(direction.x,-direction.y)
	if route.length_squared()<0.0001:
		route = Vector2.RIGHT
	var keep: float = (helm.buttons.use[1]+w*unit-helm.buttons.use[0].x)/unit+21 if helm.touch and w>=0.812*h else 11.0
	var sx := maxf(0.055,w*0.49-size-keep)
	var sy := maxf(0.055,h*0.5-size-(96 if squat else 126))
	if narrow:
		sy = maxf(61,h*0.5-size-189)
	var ratio := maxf(absf(route.x)/sx,absf(route.y)/sy)
	var visible := direction.z<0 and absf(dest.x-xhair.x)<sx and absf(dest.y-xhair.y)<sy
	if not visible:
		if not important:
			return
		var edge := route/ratio
		if absf(edge.y)>0.93*sy and absf(edge.x)<57 and edge.y>0:
			edge.x = 94.0 if edge.x >= 0 else -94.0
		dest = xhair+edge
		var ray := route.normalized()
		var right := ray.orthogonal()
		var top := dest+ray*(size+10.71)
		stroke([top-ray*7+right*8,top,top-ray*7-right*8],INK,5.87)
		stroke([top-ray*7+right*8,top,top-ray*7-right*8],ink,2.77)
		line_pin(dest,icon,ink,size)
		return
	var diff := dest-xhair
	if diff.length()<maxf(32,size*2.7):
		return
	if icon=="letter":
		line_pin(dest-Vector2.DOWN*16.11,"letter",LEMON,size-1)
		return
	if not important and icon=="fire":
		ring(dest,12.33,INK,2.93)
		ring(dest,12.33,WHITE,1.48)
		return
	var armed := run.dock.sight(run.eye(),point)
	var tone := ink if armed else PORCELAIN
	var spread := clampf((19.24*17.392)/maxf(2.0,run.eye().distance_to(point)),19,43)
	for i in 4:
		var theta := TAU*i/4
		arc(dest,spread,theta-0.296,theta+0.296,INK,4.637)
		arc(dest,spread,theta-0.277,theta+0.277,tone,2.363)
	var pin := dest-Vector2.UP*(spread+size+4)
	if dest.y>=xhair.y:
		pin = dest-Vector2.DOWN*(spread+size+4)
	if pin.distance_to(xhair)<47:
		pin = dest+Vector2.RIGHT*signf(diff.x)*(spread+size+5)
	pin.x = clampf(pin.x,size+5,w-size-5)
	if pin.distance_to(xhair)>32:
		line_pin(pin,icon,tone,size)
	if important and action!="" and not compact and pin.y>126 and pin.y<h-152:
		var x := pin.x+size+5
		if pin.x>w-126:
			x -= 2*size+11
		if absf(pin.x-xhair.x)>147 or absf(pin.y-xhair.y)>103:
			write(x,pin.y+5,action,16.3,tone,HEAVY,RIGHT if pin.x>w-126 else LEFT,86,4)

func post_markers(run: Mail) -> void:
	if run.travel_time>0:
		return
	for marker in run.marks:
		var action := ""
		if marker.kind==Mail.CHOOSE:
			action = t("LISTY","LETTERS") if marker.which<0 else t("ZVON","BELL")
		elif marker.kind==Mail.HOOK:
			action = t("KOTVA","ANCHOR")
		var fire := marker.shoots()
		post_marker(run,marker.at,"fire" if fire else "hook",CYAN if fire else LEMON,true,action)
	if cfg.radar:
		if run.card()>=0:
			post_marker(run,Mail.Plan.STAMPS[run.card()],"letter",LEMON,false,"")
		for bot in p.bots:
			if bot.role!=Mail.Machine.SHIELD or bot.open>0:
				post_marker(run,bot.pos,"fire",CYAN,run.marks.is_empty(),"")
	for bot in p.bots:
		if bot.wind>0:
			var dir := lens.to_local(bot.pos)
			var ray := Vector2(dir.x,-dir.y).normalized()
			if ray.length_squared()<0.01:
				ray = Vector2.RIGHT
			var at := xhair+ray*minf(91,h*0.175)
			dot(at,10.333,SHADOW)
			write(at.x,at.y+6.85,"!",21,ORANGE,HEAVY,CENTRE,16)

func sight_line(run: Mail) -> void:
	var picked := run.trace(false,p.look())
	var live := run.trace(true,p.look()) or p.closest(p.look())
	var tone := LEMON if picked else CYAN if live or p.guard else PORCELAIN
	if cfg.contrast and not picked and not live:
		tone = Color("fff638")
	var width := 3.27 if cfg.contrast else 2.13
	var gap := 9.314 + (0.0 if cfg.still else 3.119*p.trigger/0.164)
	for i in 4:
		var theta := PI*0.5*i
		arc(xhair,gap,theta-0.497,theta+0.497,INK,width+2.333)
		arc(xhair,gap,theta-0.459,theta+0.459,tone,width)
		var ray := Vector2.from_angle(theta)
		line(xhair+ray*gap,xhair+ray*(gap+5.33),INK,width+2.034)
		line(xhair+ray*gap,xhair+ray*(gap+4.41),tone,width)
		if p.hit_time>0:
			var angled := ray.rotated(0.7854)
			line(xhair+angled*12.69,xhair+angled*18.864,INK,4.583)
			line(xhair+angled*13.31,xhair+angled*18.36,CYAN,2.352)
	dot(xhair,width+0.963,INK)
	dot(xhair,width-0.323,tone)
	if run.spool>0.0 or run.travel_time>0:
		var fraction_ := run.travel_time/run.travel_total if run.travel_time>0 else run.spool/0.64
		arc(xhair,20.23,-PI/2,1.5*PI,INK,4.4)
		arc(xhair,20.23,-PI/2,(1.0-fraction_)*TAU-PI/2,LEMON,2.3)
	if p.guard or p.saved>0:
		for i in 2:
			var a := PI*i-0.862
			arc(xhair,31,a,a+1.724,INK,6.12)
			arc(xhair,31,a,a+p.strength*0.01724,CYAN,3.54)
	if p.hurt_time>0:
		var d := p.damage_from-p.eye()
		var angle := atan2(d.x,-d.z)-p.yaw-PI/2
		var radius_ := minf(91,h*0.183)
		arc(xhair,radius_,angle-0.511,angle+0.511,INK,9.3)
		arc(xhair,radius_,angle-0.511,angle+0.511,HOT,5.3)

func bore_gauge() -> bool:
	if p is not Mail:
		return super()
	if not gun or not gun.visible or helm.touch or narrow:
		return false
	var dial := Vector3(0,-0.011,-0.292)
	var point := gun.transform*dial
	var snug := lerpf(0.683,1.0,smoothstep(0.41,1.58,w/h))
	var scale_ := 0.73*h*snug/maxf(0.04,-point.z)
	var at := xhair+Vector2(point.x,-point.y)*scale_
	var r := 0.072*scale_
	if at.y+r>h-3 or at.x+r>w-6 or r*unit<42:
		return false
	var tone := HOT if p.heat>70 or p.hot>0 else PORCELAIN
	var read := str(ceili(p.heat))+"%"
	dot(at+Vector2.DOWN*r*0.449,r*0.234,Color("193043"))
	write(at.x,at.y+r*0.546,read,r*0.231,tone,MONO,CENTRE,r*0.832,2)
	return true

func masthead(run: Mail) -> void:
	var y := 21.0 if compact else 31.0
	var py := 14.2 if compact else 16.3
	var width := minf(w-(127 if helm.touch else 58),296.0)
	var prefix := cfg.code(p.index())+"   /   "+cfg.area(p).to_upper()
	write(xhair.x,y,prefix,py,PORCELAIN,MONO,CENTRE,width,4)
	var height := 24.7 if compact else 31.0
	y += height*0.969
	var warning := run.sweep_age>0
	var title := cfg.task(p)
	write(xhair.x,y,title,height,LEMON if warning else WHITE,HEAVY,CENTRE,width+36,5)
	if warning:
		var ratio := run.sweep_age/run.wash_time()
		var left := xhair.x-87.0
		var stamp := p.yard==Mail.TOWERS
		var text := ("%.1f s" % run.sweep_age).replace(".",t(",","."))
		line(Vector2(left,y+8.8),Vector2(left+174,y+8.8),INK,6.33)
		line(Vector2(left,y+8.8),Vector2(left+174*ratio,y+8.8),ORANGE if stamp else CYAN,3.44)
		write(xhair.x,y+28.6,text,16.1,LEMON,MONO,CENTRE,86,4)
		return
	if p.yard<Mail.TALONS:
		for i in 8:
			var at := Vector2(xhair.x+(i-3.5)*12,y+10.5)
			dot(at,3.86,INK)
			dot(at,2.131,LEMON if p.yard==i else AQUA if p.yard>i else SILVER)
	else:
		var done := 0
		var max_units := 2
		match p.yard:
			Mail.TALONS:
				max_units = Mail.JAW*2
				done = max_units-run.cuffs[0]-run.cuffs[1]
			Mail.TOWERS:
				max_units = Mail.RING_HP*2
				done = max_units-run.rotor[0]-run.rotor[1]
			Mail.EYELET:
				max_units = Mail.EYE_HP
				done = max_units-run.iris
		for i in max_units:
			var spot := xhair+Vector2((i-0.5*(max_units-1))*11,0)
			block(spot.x-4.989,y+7,9.977,7.26,INK)
			block(spot.x-3.323,y+8.56,6.646,3.979,AQUA if i<done else ORANGE)

func post_instruments() -> void:
	if helm.touch and not narrow:
		var k := minf(1.0,w/773.0)
		var pin := Vector2(38,h-151-(helm.buttons.stick[1]/unit)*2.1)
		var r := 22.72*k
		for i in 3:
			var tone: Color = [HOT if p.armour<35 else ECRU,CYAN if p.lock<=0 else HOT,HOT if p.hot>0 else AMBER][i]
			auxiliary(pin+Vector2.DOWN*r*2.08*i,["armour","guard","heat"][i],[p.armour,p.strength,p.heat][i],tone,r)
		return
	instruments()

func radio_shadow(x: float, y: float, width: float, px: float, centred: bool) -> void:
	# A short falloff follows each line. Keep the world visible outside
	# the lettering even when the horizon or the sun is right behind it.
	var a := x-width*0.5 if centred else x
	var b := a+width
	var top := (y-px*0.906)*unit
	var foot := (y+px*0.315)*unit
	var base := Color(0.012,0.058,0.081,0.871 if cfg.contrast else 0.705)
	var edge := base
	edge.a = 0.0
	a = (a-0.276*px)*unit
	b = (b+0.276*px)*unit
	var span := minf(0.609*px*unit, maxf(0.0,minf(a,w*unit-b)))
	draw_rect(Rect2(a,top,b-a,foot-top),base)
	if span>0.1:
		draw_polygon([Vector2(a-span,top),Vector2(a,top),Vector2(a,foot),Vector2(a-span,foot)],[edge,base,base,edge])
		draw_polygon([Vector2(b,top),Vector2(b+span,top),Vector2(b+span,foot),Vector2(b,foot)],[base,edge,edge,base])

func post_radio(story: String, closing := false) -> void:
	if story.is_empty():
		return
	var centred := compact or closing
	var px := (19.9 if compact else 25.7) if closing else (18.9 if compact else 22.8)
	if cfg.large:
		px *= 1.127
	var x := w*0.5 if centred else 228.0 if display_heat else 268.0
	var width := minf(w-43,676.0) if centred else minf(w*0.647-x,492.0)
	var y := (117.0 if narrow else 91.0 if squat else 126.0) if compact else h-34.0
	if closing:
		y = h-46.0
		if helm.touch and w<0.812*h:
			y = minf(y,(helm.buttons.use[0].y-helm.buttons.use[1]*1.45)/unit-13.0)
	var rows_: Array[String]=[]
	var trial := ""
	for word in story.split(" ",false):
		var next := word if trial.is_empty() else trial+" "+word
		if not trial.is_empty() and text_width(next,px)>width:
			rows_.append(trial)
			trial=word
		else:
			trial=next
	if not trial.is_empty():
		rows_.append(trial)
	if closing or not compact:
		y-=(rows_.size()-1)*px*1.221
	if not centred:
		var channel := t("DISPEČING","DISPATCH") if p.awakened else t("SPOJENIE","COMMS")
		if p.radio.begins_with("card"):
			channel=t("POHĽADNICA","POSTCARD")
		var title := channel+"   /   "+str(p.hauled)+" / 3"
		var at := Vector2(x+10.0,y-px*1.411)
		var extent := minf(width,31.0+text_width(title,15.0,MONO))
		radio_shadow(x,at.y+5.0,extent,18.3,false)
		symbol("radio",at,9.43,LEMON,2.51)
		write(x+29,at.y+5.0,title,15.0,LEMON,MONO,LEFT,width-29,3.8)
	for phrase in rows_:
		radio_shadow(x,y,minf(width,text_width(phrase,px)),px,centred)
		write(x,y,phrase,px,WHITE,FACE,CENTRE if centred else LEFT,width,3.74 if compact else 4.12)
		y+=px*1.221

func mail_hud(run: Mail) -> void:
	xhair = Vector2(w,h)*0.5
	compact = narrow or squat or helm.touch
	if helm.touch:
		helm.layout(Vector2(w,h)*unit)
	if p.state==Mail.ARRIVAL:
		if cfg.captions:
			post_radio(cfg.notice(p),true)
		if p.ending_time>=1.0:
			if helm.touch:
				var skip: Vector2 = helm.buttons.use[0]/unit
				line_pin(skip,"hook",LEMON,helm.buttons.use[1]/unit)
			var skip_hint := cue()
			var skip_px := 23.8 if cfg.large else 21.3
			radio_shadow(xhair.x,33.0,minf(text_width(skip_hint,skip_px),w-52),skip_px,true)
			write(xhair.x,33.0,skip_hint,skip_px,WHITE,FACE,CENTRE,w-52,4.55)
		return
	masthead(run)
	post_markers(run)
	post_instruments()
	sight_line(run)
	var notice := cfg.notice(p)
	if cfg.captions and not notice.is_empty() and not (run.sweep_age>0 and compact):
		post_radio(notice)
	elif not compact:
		var x := 231.0 if display_heat else 265.0
		var text := cfg.duration(p.tick_time)+"   /   "+str(p.hauled)+t(" / 3 POHĽADNICE"," / 3 CARDS")
		write(x,h-33,text,15.2,PORCELAIN,MONO,LEFT,w*0.63-x,4)
	var hint := cue()
	if hint!="":
		var y := xhair.y+minf(67,h*0.133)
		var alert := run.sweep_age>0
		var size_ := 20.1 if compact else 23.6
		var tone := LEMON if alert or run.trace(false,p.look()) else CYAN if p.saved>0 else PORCELAIN
		write(xhair.x,y,hint,size_,tone,HEAVY,CENTRE,minf(w-63,378),5)
	if run.yard>=Mail.BOAT and run.side==Mail.BELL and not compact:
		var x := 38.0
		var y := h-182.0
		symbol("radio",Vector2(x,y),11.57,INK,5.1)
		symbol("radio",Vector2(x,y),10.836,CYAN)
		var note := t("ZVON","BELL")+"  "+("%.1f" % run.bells).replace(".",t(",","."))+" s"
		write(x+19,y+6.53,note,15.1,CYAN,MONO,LEFT,162,4)
	if helm.touch:
		touch_keys()
	if run.travel_time>0 and cfg.still:
		var t_ := run.travel_time/run.travel_total
		var cover := SHADOW
		cover.a = smoothstep(0.0,0.323,minf(t_,1.0-t_))
		block(0,0,w,h,cover)
