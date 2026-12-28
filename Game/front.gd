extends "res://desk.gd"
## A field switchboard built around a physical selector bank. The meter
## bezel, signal lamps and stencil cuts recur on the machinery in the yard.

const PAINT := Color("334939")
const LIP := Color("576853")
const TRIM := Color("75816d")
const CHIP := Color("998a62")
const UNDER := Color("19231d")
const INLAY := Color("1b2921")
const LETTER := Color("e4e6d5")
const SIGNAL := Color("ffcd60")
const SELECTED := Color("fff4bc")
const COPPER := Color("a96e3c")
const HARDWARE := preload("res://weather.gd")
var grain := RandomNumberGenerator.new()

func _draw() -> void:
	if not cfg or not p or not p.dock:
		return
	measure(page != "play")
	if page == "play":
		if p is Mail:
			mail_hud(p)
		else:
			hud()
	else:
		menu()

func bevel(x: float, y: float, width: float, height: float, outer: Color, inner: Color, cut: float) -> void:
	# Two swaged edges and a return lip catch the light independently.
	var tl := Vector2(x,y)
	var br := Vector2(x+width,y+height)
	var a := [tl+Vector2(0,cut),tl+Vector2(cut,0),Vector2(br.x-cut,y),Vector2(br.x,y+cut),
		br-Vector2(0,cut),br-Vector2(cut,0),Vector2(x+cut,br.y),Vector2(x,br.y-cut)]
	poly(a,outer)
	stroke([a[7],a[0],a[1],a[2]],inner,1.9)
	stroke([a[3],a[4],a[5],a[6]],Color("0c120f9b"),2.7)

func insulation(x: float, y: float, length: float, rise: float) -> void:
	var start := Vector2(x,y)
	var end := start+Vector2(length,rise)
	var cable := PackedVector2Array()
	for i in 12:
		var t := float(i)/11.0
		var point := start.lerp(end,t)+Vector2(0,sin(t*PI)*absf(length)*0.45)
		cable.append(point)
	stroke(cable,Color("101411"),12)
	stroke(cable,Color("42463c"),7)
	stroke(cable,Color("20261f"),5)
	for i in 5:
		block(x-15+4*i,y-10,3.8,20,BEZEL if i%2 else RUBBER)
	block(x-4,y-15,12,30,UNDER)
	block(x-4,y-12,7,24,TRIM)
	block(x-4,y-9,7,14,OXIDE)

func cabinet() -> void:
	var x := sheet_x-23
	var y := sheet_y-19
	var wide := sheet_w+46
	var tall := sheet_h+38
	if not page in ["title","confirm","night","night_confirm","won"]:
		block(0,0,w,h,Color("161d1787"))
	if not narrow:
		insulation(x-13,y+tall*0.79,-maxf(119,w*0.071),h-y-tall*0.77)
		insulation(x-13,y+tall*0.72,-maxf(85,w*0.055),h-y-tall*0.69)
		for edge in [0.19,0.82]:
			var centre := y+tall*float(edge)
			bevel(x-22,centre-29,wide+42,58,UNDER,BEZEL,7)
			bevel(x-21,centre-21,wide+39,42,OXIDE,TRIM,5)
			for i in 3:
				block(x-23,centre-13+i*11,18,4,BEZEL)
				block(x+wide+5,centre-13+i*11,15,4,BEZEL)
	for j in 4:
		bevel(x-13-j*2,y-6,wide+28+j*4,tall+20+j*3,Color("050c091a"),Color("00000009"),23)
	bevel(x-8,y-9,wide+16,tall+18,GRAPHITE,BEZEL,20)
	bevel(x-6,y-8,wide+12,tall+13,UNDER,TRIM,17)
	bevel(x-3,y-5,wide+6,tall+8,LIP,CHIP,16)
	bevel(x,y,wide,tall,PAINT,TRIM,14)
	# Variation lives on the enamel, away from dynamic text and focus cues.
	var area_rect := Rect2(Vector2(x+2,y+5)*unit,Vector2(wide-4,tall-10)*unit)
	draw_texture_rect(HARDWARE.grain(),area_rect,false,Color(0.78,0.82,0.67,0.157))
	grain.seed = 18458
	for i in 139:
		var ax := x+grain.randf_range(3,wide-6)
		var ay := y+grain.randf_range(5,tall-4)
		if i<84:
			ax = x+(wide-8 if i%2 else 4)+grain.randf_range(-2.39,2.2)
		var a := Vector2(ax,ay)
		var b := a+Vector2(grain.randf_range(-1.3,1.41),grain.randf_range(-5,5))
		line(a,b,Color("e5d7a93f") if i%2 else Color("1a231977"),grain.randf_range(0.39,1.4))
	for j in 4:
		var point := Vector2(x+13 if j%2==0 else x+wide-13,y+13 if j<2 else y+tall-13)
		fixing(point,5.1,1.43+j*1.07)

func master_mark(left: float, y: float, extent: float, small: bool) -> void:
	var on := page in ["won","night","night_confirm","archive","fieldbook","mail","postbook","letters"]
	var alert := page in ["dead","confirm","night_confirm","mail_confirm"]
	var lamp := HOT if alert else SEA if on else SIGNAL
	var name := t("VODNÉ DIELO BREZOVÁ","BREZOVÁ HYDRO STATION")
	if p is Mail:
		name = t("POŠTOVÁ TRAŤ   /   B9","LAKE MAIL   /   B9")
	var r := 10.1 if small else 12.2
	brand(Vector2(left+r,y),r,ECRU)
	write(left+r*2.9,y+5.0,name,13.2 if small else 14.5,LETTER,MONO,LEFT,extent-143)
	var id := "BZ  /  08" if page=="title" else cfg.code(p.index())
	write(left+extent-34,y+5.0,id,13.4,SILVER,MONO,RIGHT,72)
	bulb(Vector2(left+extent-11,y),r,lamp,true)

func header() -> float:
	var x := sheet_x
	var y := sheet_y+9
	var wide := sheet_w
	var title := page == "title"
	var small := squat or narrow
	master_mark(x,y,wide,small)
	y += 15 if small else 17
	var px := (73.0 if title else 46.0) if small else (91.0 if title else 63.0)
	if title and rows.size()>=8 and squat:
		px = 52.0
	var title_size := minf(px,floorf(wide*px/maxf(1.0,text_width(heading,px,HEAVY))))
	y += title_size*0.79
	write(x+0.9,y+2,heading,title_size,UNDER,HEAVY,LEFT,wide)
	write(x,y,heading,title_size,ECRU if page!="dead" else Color("ffae77"),HEAVY,LEFT,wide)
	if title:
		# A paint bridge across the letter counters echoes the tower stencil.
		block(x,y-title_size*0.326,wide,maxf(1.4,title_size*0.025),Color("354837"))
	y += 10.0 if small else 15.0
	# With every save populated there are nine actions on Windows.
	# Keep the area for input and the complete text in the F2 reader.
	var dense := title and sheet_y+sheet_h-29.0-y < 57.0+22.0*rows.size()/unit
	if not description.is_empty() and not dense:
		var size_px := 18.0 if small else 20.5
		y = paragraph(x,y+size_px*0.69,description,size_px,wide,LETTER,1.09)
		y += 11 if small else 15
	else:
		y += 2
	return y

func foot() -> void:
	var y := sheet_y+sheet_h-3
	var legend := "1–"+str(rows.size())+t(" / ŠÍPKY   výber   ENTER   potvrdiť"," / ARROWS   select   ENTER   apply")
	if helm.touch:
		legend = t("Voľbu zmeníš šípkami pri prepínači.","Use the arrows beside a switch.")
	elif helm.pad:
		legend = t("D-PAD  výber       A  potvrdiť","D-PAD  select       A  confirm")
	if not rebinding.is_empty():
		legend = t("Esc zruší nové priradenie.","Esc cancels reassignment.")
	elif not (cfg.post.writable if p is Mail else cfg.writable):
		legend = t("Lokálne uloženie nie je dostupné.","Local saving is unavailable.")
	elif page == "mail_confirm" and not cfg.post.slot.is_empty():
		legend = cfg.code(cfg.post.slot.part)+"    "+cfg.mode(cfg.post.slot.level)
	elif page=="mail" or (page=="won" and p is Mail):
		var score: int = cfg.post.best[p.level if page=="won" else cfg.difficulty]
		legend = t("REKORD POŠTY   ","MAIL RECORD   ")+str(score) if score else t("SAMOSTATNÉ ULOŽENIE","SEPARATE CHECKPOINT")
	elif page == "night_confirm" and not cfg.night_slot.is_empty():
		legend = cfg.code(cfg.night_slot.part) + "    " + cfg.mode(cfg.night_slot.level) + "    " + cfg.outfit(cfg.night_slot.kit)
	elif page == "night":
		var record: int = cfg.night_best[cfg.difficulty]
		legend = t("NOČNÝ REKORD   ","NIGHT RECORD   ") + str(record) if record else t("SAMOSTATNÉ ULOŽENIE","SEPARATE CHECKPOINT")
	elif page == "title" and cfg.best[cfg.difficulty] > 0:
		legend = t("NAJLEPŠIE SKÓRE   ","HIGH SCORE   ") + str(cfg.best[cfg.difficulty])
	elif page == "won" and p.upstream():
		legend = t("NOČNÝ REKORD   ","NIGHT RECORD   ") + str(cfg.night_best[p.level])
	elif page in ["pause", "won"]:
		legend = cfg.duration(p.tick_time) + "     " + cfg.mode(p.level).to_upper() + "     " + str(p.total) + t(" BODOV"," POINTS")
	elif page == "title" and not cfg.slot.is_empty():
		legend = t("ULOŽENÉ   ","SAVED   ") + cfg.code(int(cfg.slot.part)) + "   " + cfg.mode(int(cfg.slot.level)).to_upper()
	block(sheet_x,y-20,sheet_w,1.35,UNDER)
	block(sheet_x,y-18.7,sheet_w,0.84,TRIM)
	write(sheet_x,y,legend,13.7,LETTER,MONO,LEFT,sheet_w-59)
	write(sheet_x+sheet_w,y,"1.3.0",13.1,SILVER,MONO,RIGHT,49)

func rotary(at: Vector2, r: float, key: String, current: bool) -> void:
	var turn := 0.39
	var raw: Variant = cfg.get(key) if key in cfg.BOUNDS or key in cfg.FLAGS else null
	if key=="kit":
		turn = float(kit)
	elif key=="tape":
		turn = tape/7.0
	elif key in cfg.FLAGS:
		turn = 1.0 if bool(raw) else 0.0
	elif key in cfg.BOUNDS:
		var bounds: Array = cfg.BOUNDS[key]
		turn = clampf((float(raw)-float(bounds[0]))/maxf(1.0,float(bounds[1])-float(bounds[0])),0.0,1.0)
	var direction := Vector2.from_angle(2.49+4.42*turn)
	dot(at+Vector2(1.7,2.4),r*1.14,UNDER)
	dot(at,r,BEZEL)
	dot(at,r*0.91,GRAPHITE)
	dot(at,r*0.68,RUBBER)
	arc(at,r*0.72,3.54,5.51,BEZEL,1.4)
	line(at+direction*r*0.14,at+direction*r*0.86,SIGNAL if current else ECRU,2.5)

func draw_row(index: int, r: Rect2) -> void:
	var item_data := rows[index]
	var x := r.position.x
	var wide := r.size.x
	var height := r.size.y
	var cy := r.get_center().y
	var current := selection == index
	var hot: bool = item_data.id in ["start","night","resume","night_start","night_resume","continue","retry"]
	var label: String = item_data.text
	var field: String = item_data.value
	var icon: String = item_data.icon
	if icon.is_empty() and item_data.id in ["difficulty","kit","english"]:
		icon = item_data.id
	var px := clampf(height*0.512,18.3,25.9)
	var ink := SELECTED if current else LETTER
	var colour := SIGNAL if current else SILVER
	var dial := clampf(height*0.326,10.8,18.1)
	var cap := Vector2(x+21,cy-0.8)
	if current:
		# A raised key and a line beneath its label keep focus visible in greyscale.
		poly([Vector2(x-8,cy-5.7),Vector2(x-1,cy),Vector2(x-8,cy+5.7)],SIGNAL)
	var button := ECRU if current else GRAPHITE
	bezel(cap,dial,button)
	if not icon.is_empty():
		symbol(icon,cap,dial*0.47,GRAPHITE if current else ECRU)
	else:
		write(cap.x,cap.y+0.31*dial,str(index+1),dial*0.93,GRAPHITE if current else LETTER,MONO,CENTRE,dial*1.13)
	var start := x+50.0
	var room := wide-92.0
	var end := x+wide
	if not field.is_empty():
		var roll: bool = item_data.cycle
		var units := clampf(wide*0.401,132.0,172)
		var middle := end-units*0.5
		var size_px := clampf(height*0.445,16.9,22.0)
		var available := units - (58 if roll else 21)
		room = wide-units-59
		if roll:
			var knob := Vector2(end-units+14,cy)
			rotary(knob,dial*0.728,item_data.id,current)
			chevron(Vector2(end-units+34,cy),colour,5.2,2.2,-1)
			chevron(Vector2(end-9,cy),colour,5.2,2.2)
			middle += 13
		else:
			middle = end-units*0.5-2
		write(middle,cy+size_px*0.346,field,size_px,ECRU if not current else SIGNAL,MONO,CENTRE,available)
	else:
		var signal_colour := SEA if item_data.id in ["start","night_start","resume","night_resume","continue","retry"] else SIGNAL
		bulb(Vector2(end-12,cy),8.36,signal_colour,current)
		for j in 3:
			var at := end-31-j*5
			block(at,cy-5.45,2,10.9,INLAY)
			block(at+2,cy-5.45,1.3,10.9,LIP)
		room -= 21
	var face := HEAVY if hot else FACE
	var actual := minf(room,text_width(label,px,face))
	write(start+1,cy+px*0.324+1.6,label,px,UNDER,face,LEFT,room)
	write(start,cy+px*0.324,label,px,ink,face,LEFT,room)
	if current:
		block(start,cy+height*0.281,actual,2.16,SIGNAL)

func log_readout(x: float, y: float, width: float, height: float, entry: Array) -> void:
	var size_px := clampf(height*0.418,17.4,28.0)
	var tag := minf(16.0,height*0.293)
	var left := x+7
	write(left,y+tag,entry[0].to_upper(),tag,SILVER,MONO,LEFT,width-13)
	var label: String = entry[1]
	var value := y+height*0.899
	write(left,value,label,size_px,LIME,MONO,LEFT,width-13)

func menu() -> void:
	var title := page=="title"
	hit_boxes.clear()
	if narrow:
		sheet_w = minf(w-63,456)
		sheet_x = (w-sheet_w)*0.5
		sheet_h = minf(h-72,566 if title else 594)
		sheet_y = h-sheet_h-36
	else:
		sheet_w = minf(447,w*0.453)
		sheet_x = w-sheet_w-clampf(w*0.058,57,96)
		sheet_h = minf(h-66 if squat else h-85,616)
		sheet_y = (h-sheet_h)*0.5
	cabinet()
	var y := header()
	var last := sheet_y+sheet_h-29.0
	if not help.is_empty():
		var spacing := minf((last-y-rows.size()*39-9)/help.size(),51)
		for tip in help:
			var mid := y+spacing*0.5
			if page=="archive":
				var slot := Vector2(sheet_x+14,mid)
				var found := not str(tip[1]).begins_with("···")
				bezel(slot,12.7,ECRU if found else RUBBER)
				dot(slot,3.6,GRAPHITE)
				for i in 3:
					dot(slot+Vector2.DOWN.rotated(i*TAU/3.0)*6.7,1.92,GRAPHITE if found else SILVER)
			else:
				symbol(tip[0],Vector2(sheet_x+14,mid),10.2,SIGNAL)
			write(sheet_x+37,mid+6.6,tip[1],20.5,LETTER,FACE,LEFT,sheet_w-38)
			y+=spacing
		y+=7
	if not result.is_empty():
		var spacing := minf((last-y-rows.size()*42-19)/3.0,73.0)
		bevel(sheet_x,y,sheet_w,spacing*3+9,INLAY,BEZEL,7)
		for j in result.size():
			var left := sheet_x+7+(j%2)*(sheet_w-14)*0.5
			var yy := y+3+(j>>1)*spacing
			log_readout(left,yy,(sheet_w-14)*0.5,spacing,result[j])
		y+=spacing*3+16
	var available := last-y
	var step := minf(57.0 if title else 55.0,available/maxi(rows.size(),1))
	if rows.size()*step < available:
		y += minf((available-rows.size()*step)*0.45,41)
	for i in rows.size():
		var bounds := Rect2(sheet_x,y+i*step,sheet_w,step)
		hit_boxes.append(bounds)
		draw_row(i,bounds)
	foot()
