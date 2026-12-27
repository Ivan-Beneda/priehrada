extends "res://desk.gd"
## A dispatcher's logbook. The torn edge and stamped dam mark belong to
## the printed side only, leaving the playable quay visible on the right.

func _draw() -> void:
	if not cfg or not p or not p.dock:
		return
	measure(page != "play")
	if page == "play":
		hud()
	else:
		menu()

func logbook() -> void:
	var player := page in ["title","confirm","won","night","night_confirm"]
	if not player:
		block(0,0,w,h,Color("08202b66"))
	if narrow:
		var y := sheet_y - 15
		block(0,y,w,h-y,NAVY)
		block(0,y-3,w,3,BRASS)
		if y > 19:
			poly([Vector2(0,y),Vector2(0,y-21),Vector2(w*.33,y-21),Vector2(w*.36,y)],NAVY)
			line(Vector2(0,y-21),Vector2(w*.33,y-21),BRASS,3.8)
			line(Vector2(w*.33,y-21),Vector2(w*.36,y),BRASS,3.8)
	else:
		var limit := sheet_x + sheet_w + (32 if squat else 46)
		var lean := minf(47.0,w*0.041)
		poly([Vector2(0,0),Vector2(limit+lean,0),Vector2(limit,h),Vector2(0,h)],NAVY)
		poly([Vector2(limit+lean-6,0),Vector2(limit+lean,0),Vector2(limit,h),Vector2(limit-6,h)],ORANGE)
		var a := Vector2(limit+lean-23,0)
		var b := Vector2(limit-23,h)
		for j in 59:
			var spot := a.lerp(b, (j+1) / 60.0)
			var long := j%5 == 4
			line(spot,spot+Vector2.RIGHT*(14 if long else 8),STEEL if long else FAINT,1.3)
		for j in 3:
			var at := b + Vector2(26+j*17,0)
			poly([at,at+Vector2(10,0),at+Vector2(36,-39),at+Vector2(26,-39)],NAVY)
	if page == "title" and not narrow and not squat:
		# Registration marks along the cut edge of the maintenance manual.
		for j in 3:
			var x := sheet_x + sheet_w - 41 + j * 16
			block(x, sheet_y - 12, 8, 21, BRASS if j == 0 else FAINT)

func header() -> float:
	var x := sheet_x
	var y := sheet_y
	var wide := sheet_w
	var title := page == "title"
	var small := squat or narrow
	var size_px := 20.0 if small else 22.0
	var badge := 12.0 if small else 15.0
	brand(Vector2(x+badge*1.16,y+badge*.3),badge,ORANGE)
	var name := t("VODNÉ DIELO   /   BREZOVÁ","BREZOVÁ   /   HYDRO STATION")
	write(x+badge*3.23,y+badge*.75,name,13 if small else 15,MIST,MONO,LEFT,wide-(badge*3.24)-62)
	if not title:
		write(x+wide,y+badge*.75,cfg.code(p.index()),14,BRASS,MONO,RIGHT,62)
	y += 21 if small else 31
	var type_px := (77 if title else 53) if small else (104 if title else 68)
	var title_size := minf(type_px, floorf(wide*type_px/maxf(1.0,text_width(heading,type_px,HEAVY))))
	y += title_size*.79
	write(x-1,y,heading,title_size,WHITE,HEAVY,LEFT,wide+2)
	y += 12 if small else 19
	if not description.is_empty():
		y = paragraph(x,y+size_px*.68,description,size_px,wide,MIST,1.11)
		y += 12 if small else 18
	else:
		y += 1
	return y

func foot() -> void:
	var y := sheet_y+sheet_h-3
	var legend := t("ŠÍPKY  výber     ENTER  potvrdiť","ARROWS  select     ENTER  confirm")
	if helm.touch:
		legend = t("Ťukni na položku v zozname.","Tap an item in the list.")
	elif helm.pad:
		legend = t("D-PAD  výber       A  potvrdiť","D-PAD  select       A  confirm")
	if not rebinding.is_empty():
		legend = t("Esc zruší nové priradenie.","Esc cancels reassignment.")
	elif not cfg.writable:
		legend = t("Lokálne uloženie nie je dostupné.","Local saving is unavailable.")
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
	write(sheet_x,y,legend,14,MIST,MONO,LEFT,sheet_w-65)
	write(sheet_x+sheet_w,y,"1.1.0",13,STEEL,MONO,RIGHT,53)

func draw_row(index: int, r: Rect2) -> void:
	var item_data := rows[index]
	var x := r.position.x
	var y := r.position.y
	var wide := r.size.x
	var height := r.size.y
	var cy := y+height*0.5
	var focus := selection == index
	var hot := index == 0 and page in ["title","pause","dead","won","night"]
	var font_size := clampf(height*.50,18.0,28.0)
	var fg := INK if focus else WHITE
	var secondary := INK if focus else BRASS
	var icon: String = item_data.icon
	var label: String = item_data.text
	var field: String = item_data.value
	var has_value := not field.is_empty()
	var gap := 5 if hot else 2
	if focus:
		plate(x,y+1,wide,height-gap,BRASS if hot else PAPER,12)
		block(x,y+1,4,height-gap,ORANGE)
	elif hot:
		plate(x,y+1,wide,height-gap,DIAL,12)
		block(x,y+1,4,height-gap,ORANGE)
	else:
		block(x,y+height-1,wide,1,FAINT)
	var x0 := x+13
	if icon != "":
		symbol(icon,Vector2(x+23,cy),minf(12,height*.269),fg if focus else AQUA if hot else MIST)
		x0 += 34
	var room := wide - (x0-x) - 41
	if has_value:
		var value_size := clampf(height*.439,17,23)
		var lane := minf(wide*.39,164)
		var middle := x + wide - lane*.5 - 9
		room = wide - (x0-x) - lane - 16
		if item_data.cycle:
			chevron(Vector2(middle-lane*.5+7,cy),secondary,5,2,-1)
			chevron(Vector2(middle+lane*.5-7,cy),secondary,5,2)
		write(middle,cy+value_size*.327,field,value_size,secondary,FACE,CENTRE,lane-30)
	else:
		chevron(Vector2(x+wide-21,cy-1),fg if focus else STEEL,6.6,2.4)
	write(x0,cy+font_size*.31,label,font_size,fg,HEAVY if hot else FACE,LEFT,room)

func menu() -> void:
	var title := page=="title"
	hit_boxes.clear()
	if narrow:
		sheet_w = minf(w-46,451)
		sheet_x = (w-sheet_w)*0.5
		sheet_h = minf(h-44,588 if title else 601)
		sheet_y = h-sheet_h-16
	else:
		sheet_w = minf(436,w*.441)
		sheet_x = minf(w*.048,62)
		sheet_h = minf(h-49 if squat else h-86,610)
		sheet_y = (h-sheet_h)*0.5+4
	logbook()
	var y := header()
	var last := sheet_y + sheet_h - 24
	if not help.is_empty():
		var spacing := minf((last - y - rows.size()*41 - 9)/help.size(),51)
		for tip in help:
			var mid := y + spacing*.5
			symbol(tip[0],Vector2(sheet_x+13,mid),10.4,AQUA)
			write(sheet_x+37,mid+7,tip[1],20.5,WHITE,FACE,LEFT,sheet_w-38)
			y+=spacing
		y+=7
	if not result.is_empty():
		var spacing := minf((last-y-rows.size()*44-9)/3.0,76)
		for j in result.size():
			var left := sheet_x + (j % 2)*sheet_w*.5
			var yy := y + (j >> 1)*spacing
			var item_data: Array = result[j]
			write(left,yy+17,item_data[0].to_upper(),17,MIST,FACE,LEFT,sheet_w*.47)
			write(left,yy+spacing-7,item_data[1],26,BRASS,MONO,LEFT,sheet_w*.47)
		y+=spacing*3+9
	var available := last-y
	var step := minf(57.0 if title else 54.0,available/maxi(rows.size(),1))
	if rows.size()*step < available:
		y += minf((available-rows.size()*step)*.49, 39)
	for i in rows.size():
		var rect := Rect2(sheet_x,y+i*step,sheet_w,step)
		hit_boxes.append(rect)
		draw_row(i,rect)
	foot()
