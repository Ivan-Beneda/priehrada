extends "res://post_hud.gd"
## Menu model. The same labelled actions drive pointer, touch, keyboard,
## gamepad and the optional HTML reading view.

var page := "title"
var heading := ""
var description := ""
var rows: Array[Dictionary] = []
var help: Array = []
var selection := 0
var hit_boxes: Array[Rect2] = []
var rebinding := ""
var result: Array = []
var sheet_x := 0.0
var sheet_w := 0.0
var sheet_h := 0.0
var sheet_y := 0.0
var last_hover := -1
var kit := Patrol.Watch.ARC
var fieldbook_parent := "night"
var archive_parent := "pause"
var tape := 0

func item(id: String, text: String, icon := "", value := "", cycle := false) -> void:
	rows.append({"id":id,"text":text,"icon":icon,"value":value,"cycle":cycle})

func option(id: String, label: String, value := "") -> void:
	var field := value
	if field.is_empty():
		field = t("Áno","Yes") if cfg.get(id) else t("Nie","No")
	item(id, label, "", field, true)

func back() -> void:
	item("back",t("Späť","Back"),"back")

func toggle_language() -> void:
	option("english",t("Jazyk","Language"),t("Slovenčina","English"))

func present(screen: String, chosen := "") -> void:
	page = screen
	selection = 0
	rows.clear()
	hit_boxes.clear()
	result.clear()
	help.clear()
	last_hover = -1
	heading = ""
	description = ""
	var chapter := cfg.code(p.index()) + "   " + cfg.area(p)
	match page:
		"title":
			heading = t("PRIEHRADA","SPILLWAY")
			description = t("Osem čerpadiel po búrke stojí. Vypni strážne stroje a uvoľni cestu prievozu.",
				"Eight pumps failed in the storm. Disable the sentries and clear the ferry channel.")
			if not cfg.slot.is_empty():
				item("resume",t("Pokračovať","Continue"),"go",cfg.code(int(cfg.slot.part)))
			item("start",t("Nová hliadka","New patrol"),"go")
			item("night",t("Nočná smena","Night Watch"),"flag",cfg.code(int(cfg.night_slot.part)) if not cfg.night_slot.is_empty() else "05–08")
			item("mail",t("Posledná pošta","The Last Mailboat"),"hook",cfg.code(int(cfg.post.slot.part)) if not cfg.post.slot.is_empty() else "P1–8")
			option("difficulty",t("Náročnosť","Difficulty"),cfg.mode())
			item("guide",t("Ako hrať","How to play"),"book")
			item("options",t("Nastavenia","Settings"),"menu")
			toggle_language()
			if not OS.has_feature("web"):
				item("quit",t("Ukončiť","Quit"),"back")
		"mail":
			heading = t("POSLEDNÁ POŠTA","THE LAST MAILBOAT")
			description = t("Za hrádzou sa ozval starý zvon. Dostaň poštárku Emu na horný breh. Jediné lano unesie len jeden čln.",
				"The old bell sounds below the dam. Bring Ema, the postmistress, to the upper bank. One cable can lift one boat.")
			if not cfg.post.slot.is_empty():
				item("mail_resume",t("Pokračovať","Continue"),"go",cfg.code(int(cfg.post.slot.part)))
			item("mail_start",t("Vyraziť","Start ascent"),"go","P1")
			option("difficulty",t("Náročnosť","Difficulty"),cfg.mode())
			item("postbook",t("Navijak V-9","V-9 winch"),"hook")
			item("guide",t("Ovládanie","Controls"),"aim")
			item("options",t("Nastavenia","Settings"),"menu")
			back()
		"mail_confirm":
			heading = t("ODZNOVA?","START OVER?")
			description = t("Nahradíš iba uložený výstup v Poslednej pošte. Obe staršie hliadky ostanú uložené.",
				"Replace the checkpoint for The Last Mailboat? Both earlier campaigns keep their own progress.")
			item("back",t("Ponechať postup","Keep checkpoint"),"back")
			item("mail_new",t("Nový výstup","New ascent"),"go",cfg.mode())
		"postbook":
			heading = t("NAVIJAK V-9","V-9 WINCH")
			description = t("Mier na žltú kotvu. Hák vyrazí jediným stlačením. Počas presunu môžeš voľne mieriť.",
				"Aim at a yellow anchor. Press the hook once to travel. You can look around as you cross.")
			help = [
				["use",t("Hák strhne pancier. Potom páľ.","Strip armour with the hook, then fire.")],
				["fire",t("Traf číslo západky. Vozík sa pohne.","Hit the numbered catch to move the car.")],
				["flag",t("Náklad potvrď druhým stlačením.","Press twice to confirm your load.")],
				["hop",t("Vlnu preskoč. Štít na ňu nestačí.","Jump the wash. It bypasses the field.")],
				["dash",t("Pri razníku stlač hák. Mieriť netreba.","Hook away from the stamp. No aim needed.")],
				["guard",t("Odraz strelu do oka alebo traf bubny.","Return a shot at the eye or hit both drums.")]]
			back()
		"letters":
			heading = t("POHĽADNICE","POSTCARDS")
			description = cfg.post_stamp(tape,true) + "     /     "
			description += cfg.post_stamp(tape,false) if p.mask & (1<<tape) else t("Obálka ostala pri vode. Nájdi ju na lávke.","The envelope is still on the landing.")
			for i in 3:
				var found := bool(p.mask & (1<<i))
				var part: int = [0,1,3][i]
				var name := cfg.either(cfg.ROOMS[part])
				help.append(["radio" if found else "flag",cfg.code(16+part)+"   "+name+"     "+(t("Nájdená","Found") if found else "–")])
			item("letter",t("Pohľadnica","Postcard"),"radio",str(tape+1)+"/3",true)
			back()
		"night":
			heading = t("NOČNÁ SMENA","NIGHT WATCH")
			description = t("Pod hrádzou bliká núdzové svetlo. Doveď Lucernu k majáku a nájdi meračov.",
				"Distress below the wall. Escort the Lantern to the lighthouse and find the survey crew.")
			if kit == Patrol.Watch.ARC:
				description += t(" Každý štvrtý zásah vyšle druhý výboj."," Every fourth hit arcs to another sentry.")
			else:
				description += t(" Úhyb chladí pušku a ruší blízke strely."," Dash to cool your rifle and clear nearby shots.")
			if not cfg.night_slot.is_empty():
				item("night_resume", t("Pokračovať","Continue"),"go",cfg.code(int(cfg.night_slot.part)))
			item("night_start",t("Vyraziť","Start watch"),"go","05A")
			option("kit",t("Výstroj","Kit"),cfg.outfit(kit))
			option("difficulty",t("Náročnosť","Difficulty"),cfg.mode())
			item("fieldbook",t("Nočná príručka","Night manual"),"book")
			item("guide",t("Ovládanie","Controls"),"aim")
			back()
		"night_confirm":
			heading = t("ODZNOVA?","START OVER?")
			description = t("Nová smena nahradí rozhranú nočnú trasu. Denná hliadka ostane uložená.",
				"This replaces the current night checkpoint. Your day patrol stays saved.")
			item("back", t("Ponechať postup","Keep checkpoint"),"back")
			item("night_new", t("Nová smena","New watch"),"go",cfg.mode())
		"fieldbook":
			heading = t("NOČNÁ SMENA","NIGHT WATCH")
			description = t("Získaj všetkých osem pások z bójí a Nina obnoví spojenie.",
				"Recover all eight buoy tapes so Nina can restore the radio link.")
			help = [
				["fire",t("Ihla opravuje stroje cez zelený lúč.","Needles heal sentries along the green beam.")],
				["hop",t("Vybehni z kruhu pod náložou Volavky.","Move out of a Heron's marked circle.")],
				["aim",t("Traf relé v poradí na paneli.","Shoot the relays in the order shown.")],
				["buoy",t("Zostaň v kruhu Lucerny. Uvoľni jej cestu.","Stay by the Lantern. Clear the path ahead.")],
				["use",t("V tuneli zapoj stavidlá alebo sirénu.","Power the gates or the siren in the gallery.")],
				["guard",t("Najprv znič sprievod Strážcu.","Take out Lock Keeper's escort first.")]]
			back()
		"archive":
			heading = t("PÁSKY Z BÓJÍ", "BUOY TAPES")
			var offset := 8 if p.upstream() else 0
			var id := tape + offset
			description = cfg.code(id) + "   /   " + cfg.either(cfg.AREAS[id >> 1]) + "     "
			if p.mask & (1 << id):
				description += cfg.either(cfg.RADIO["buoy"+str(id)])
			else:
				description += t("Páska je stále v bóji.", "The tape is still in its buoy.")
			for i in 4:
				var station := offset + 2*i
				var left := cfg.code(station) if p.mask & (1 << station) else "···"
				var right := cfg.code(station+1) if p.mask & (1 << (station+1)) else "···"
				help.append(["buoy", left+"     "+right+"       "+cfg.either(cfg.AREAS[station >> 1])])
			item("tape", t("Páska","Tape"), "radio", cfg.code(id), true)
			back()
		"confirm":
			heading = t("ODZNOVA?","START OVER?")
			description = t("Nová hliadka nahradí uložený postup.","Starting a new patrol replaces the current checkpoint.")
			item("back", t("Ponechať postup","Keep checkpoint"),"back")
			item("new",t("Spustiť novú hliadku","Start new patrol"),"go",cfg.mode())
		"pause":
			heading = t("PRESTÁVKA","PAUSED")
			description = chapter + "    /    " + cfg.task(p)
			item("continue", t("Pokračovať","Continue"), "go")
			if p is Mail:
				item("letters",t("Pohľadnice","Postcards"),"radio",str(p.hauled)+"/3")
			else:
				item("archive", t("Pásky z bójí","Buoy tapes"), "buoy",str(p.hauled)+"/8")
			item("guide",t("Ako hrať","How to play"),"book")
			item("options",t("Nastavenia","Settings"),"menu")
			item("retry", t("Znova od lávky","Restart landing") if p is Mail else t("Znova od rozvádzača","Restart section"),"flag",cfg.code(p.index()))
			item("home", t("Späť do menu","Return to menu"),"back")
			if not (cfg.post.writable if p is Mail else cfg.writable):
				description += t("    Uloženie zlyhalo.","    Save failed.")
			elif p.upstream() or p is Mail:
				description += t("    Úsek je uložený.","    Section saved.")
		"dead":
			heading = t("VÝPADOK","OFFLINE")
			description = chapter + t("   /   Štít nevydržal. Pokračuj od posledného bodu.","   /   Armour depleted. Retry from your last checkpoint.")
			item("retry",t("Skúsiť znova","Retry"),"go",cfg.code(p.index()))
			item("guide",t("Ako hrať","How to play"),"book")
			item("options",t("Nastavenia","Settings"),"menu")
			item("home",t("Späť do menu","Return to menu"),"back")
		"won":
			heading = t("HOTOVO","ALL CLEAR")
			description = t("Všetkých osem čerpadiel beží. Prievoz opäť premáva.","All eight pumps are online. The ferry is running again.")
			if p.upstream():
				heading = cfg.closing(p)
				description = cfg.epilogue(p)
			if p is Mail:
				heading = t("DORUČENÉ","DELIVERED") if (p as Mail).side==Mail.MAIL else t("ČISTÝ TÓN","CLEAR TONE")
				description = cfg.post_result(p)
			var accuracy := roundi(p.struck*100.0/maxi(1,p.shots))
			result = [
				[t("Skóre","Score"),str(p.total)],
				[t("Čas","Time"),cfg.duration(p.tick_time)],
				[t("Pohľadnice","Postcards"),str(p.hauled)+"/3"] if p is Mail else [t("Bóje","Buoys"),str(p.hauled)+"/8"],
				[t("Odrazy","Returns"),str(p.returned)],
				[t("Presnosť","Accuracy"),str(accuracy)+"%"],
				[t("Bez poškodenia","Pristine"),str(p.perfect)+"/8"]
			]
			item("home",t("Späť do menu","Return to menu"),"go")
			if p is Mail:
				item("letters",t("Pohľadnice","Postcards"),"radio",str(p.hauled)+"/3")
			else:
				item("archive", t("Pásky z bójí","Buoy tapes"), "buoy",str(p.hauled)+"/8")
			if p is Mail:
				item("mail",t("Posledná pošta","The Last Mailboat"),"flag",cfg.mode())
			elif p.upstream():
				item("night",t("Nočná smena","Night Watch"),"flag",cfg.mode())
			else:
				item("start", t("Nová hliadka","New patrol"),"flag",cfg.mode())
		"guide":
			heading = t("AKO HRAŤ","HOW TO PLAY")
			description = t("Prvú hliadku prebudí pohyb alebo výstrel.","Move or fire to wake the first patrol.")
			if helm.touch:
				help = [
					["go",t("Ľavým palcom sa hýb, pravým mier.","Move with your left thumb. Look with your right.")],
					["fire",t("Drž a ťahaj terč. Strieľaj v dávkach.","Hold and drag the target. Fire in short bursts.")],
					["guard",t("Podrž štít proti oranžovým strelám.","Hold the shield to reflect orange shots.")],
					["hop",t("Preskoč vlnu alebo uhni dvojitou šípkou.","Jump over waves or dash with the double arrow.")],
					["use",t("Príď ku kolesu. Zapne sa samo.","Approach the wheel to activate it.")],
					["buoy",t("Žlté bóje opravujú pancier.","Yellow buoys restore your armour.")]]
			elif helm.pad:
				help = [
					["go", t("Ľavá páčka pohyb, pravá mierenie.","Move with the left stick. Aim with the right.")],
					["fire", t("RT na streľbu, Y na priblíženie.","RT to fire, Y to focus.")],
					["guard", t("LT odráža strely späť na stroje.","LT sends shots back at the sentries.")],
					["hop", t("A preskočí vlnu, B spustí úhyb.","A jumps over waves. B dashes.")],
					["use", t("Pri kolese stlač X. Prejdi cez most.","Press X at the wheel. Cross the bridge.")],
					["buoy", t("Žlté bóje obnovujú pancier.","Yellow buoys restore armour.")]]
			else:
				var letters := cfg.key("north")+cfg.key("west")+cfg.key("south")+cfg.key("east")
				help = [
					["go",letters + t(" pohyb. Mier myšou alebo šípkami."," to move. Aim with the mouse or arrows.")],
					["fire",t("Ľavé alebo ","Left or ") + cfg.key("fire") + t(" strieľa. "," fires. ") + cfg.key("aim") + t(" približuje."," zooms.")],
					["guard",t("Pravé alebo ","Right or ") + cfg.key("guard") + t(" vracia strely späť."," returns shots.")],
					["hop",cfg.key("hop") + t(" skok. "," to jump. ") + cfg.key("dash") + t(" úhyb."," to dash.")],
					["use",t("Pri kolese stlač ","At the wheel press ") + cfg.key("use") + t(". Prejdi cez most.",". Cross the bridge.")],
					["buoy",t("Bóje opravujú pancier. P pauza, M zvuk.","Buoys repair armour. P pauses. M mutes.")]]
			if p is Mail:
				description = t("Ku kotve sa pritiahneš navijakom. Získané lístky nájdeš v prestávke.","Cross to an anchor with the winch. Read collected postcards on pause.")
				help[4] = ["hook",keycap("use")+t("   Hák na kotvu alebo pancier.","   Hook an anchor or armour.")]
				help[5] = ["radio",t("Pohľadnice opravujú pancier.","Postcards restore armour.")]
				item("postbook",t("Navijak V-9","V-9 winch"),"hook")
			else:
				item("tips",t("Stroje a taktika","Sentries and tactics"),"book")
			if p.upstream():
				item("fieldbook",t("Nočná príručka","Night manual"),"book")
			back()
		"tips":
			heading = t("TAKTIKA","TACTICS")
			description = t("Každý rozvádzač je samostatný kontrolný bod.","Each switchgear section has its own checkpoint.")
			help = [
				["fire",t("Pri výkričníku uhni do strany.","Strafe when you see an exclamation mark.")],
				["guard",t("Rak otvorí pancier tesne pred výstrelom.","The Crab opens its armour right before firing.")],
				["heat",t("Odraz schladí pušku a prerazí pancier.","Returns cool the rifle and pierce armour.")],
				["coil",t("Traf cievku na turbíne alebo odraz strelu.","Hit the coil on the turbine or return a shot.")],
				["hop",t("Tlakovú vlnu preskoč. Štít nestačí.","Jump the wave. The field cannot block it.")],
				["aim",t("Znič sprievod Karuselu, potom mier na stred.","Disable the escort. Aim at the Carousel core.")]]
			back()
		"options":
			heading = t("NASTAVENIA","SETTINGS")
			item("controls",t("Ovládanie a mierenie","Controls and aim"),"aim")
			item("access",t("Prístupnosť","Accessibility"),"armour")
			item("display",t("Obraz","Display"),"flag")
			item("audio",t("Zvuk","Sound"),"sound")
			toggle_language()
			back()
		"controls":
			heading = t("OVLÁDANIE","CONTROLS")
			option("turn", t("Citlivosť","Sensitivity"), str(cfg.turn*10)+"%")
			option("invert", t("Obrátiť smer hore a dole","Invert vertical look"))
			var assist := cfg.either([["Vypnutá","Off"], ["Mierna","Light"], ["Silná","Strong"]][cfg.aim_help])
			option("aim_help", t("Pomoc pri mierení","Aim assist"),assist)
			option("fixed_fire", t("Prepínať streľbu","Toggle fire"))
			option("fixed_field", t("Prepínať odraz","Toggle reflect"))
			item("walk_keys",t("Klávesy","Keyboard bindings"), "menu")
			back()
		"walk_keys","tool_keys":
			heading = t("KLÁVESY","BINDINGS")
			description = t("Vyber akciu a stlač kláves. Pri zhode sa klávesy vymenia.","Choose an action and press a key. Existing keys swap.")
			var ids := ["north","west","south","east","hop","dash"] if page=="walk_keys" else ["fire","guard","aim","use"]
			for name in ids:
				var label := t("Stlač kláves","Press a key") if rebinding==name else cfg.key(name)
				item("key:"+name,cfg.either(cfg.BIND_NAMES[name]),"",label)
			if page=="walk_keys":
				item("tool_keys",t("Klávesy pušky","Rifle bindings"),"fire")
			else:
				item("restore",t("Predvolené klávesy","Default bindings"),"flag")
			back()
		"access":
			heading = t("PRÍSTUPNOSŤ","ACCESSIBILITY")
			option("pace",t("Rýchlosť hry","Game speed"),str(cfg.pace*10)+"%")
			option("still",t("Obmedziť pohyb","Reduce motion"))
			option("contrast",t("Výrazný zameriavač","High contrast reticle"))
			option("large",t("Väčšie písmo a HUD","Larger text and HUD"))
			option("auto_use",t("Automatické spínače","Auto switches"))
			option("radar",t("Označiť stroje a bóje","Tag sentries and buoys"))
			option("captions",t("Rádiové správy","Radio messages"))
			back()
		"display":
			heading = t("OBRAZ","DISPLAY")
			option("detail",t("Tiene a detaily","Shadows and detail"))
			option("fov",t("Zvislé zorné pole","Vertical field of view"),str(cfg.fov)+"°")
			option("still",t("Obmedziť pohyb","Reduce motion"))
			if not OS.has_feature("web"):
				item("full",t("Celá obrazovka","Fullscreen"),"go")
			back()
		"audio":
			heading = t("ZVUK","SOUND")
			option("mute", t("Stlmiť všetko","Mute all"))
			option("effects", t("Efekty","Effects"),str(cfg.effects*10)+"%")
			option("music", t("Hudba","Music"),str(cfg.music*10)+"%")
			option("ambient", t("Voda","Water"),str(cfg.ambient*10)+"%")
			back()
	if not chosen.is_empty():
		for i in rows.size():
			if rows[i].id == chosen:
				selection = i
	queue_redraw()

func select_move(move: int) -> void:
	if not rows.is_empty():
		selection = posmod(selection+move, rows.size())
	queue_redraw()

func at_point(pos: Vector2) -> int:
	for i in hit_boxes.size():
		if hit_boxes[i].has_point(pos/unit):
			return i
	return -1

func direction_at(pos: Vector2) -> int:
	var x := pos.x/unit
	var lane := clampf(sheet_w*0.401,132.0,172)
	return -1 if x >= sheet_x+sheet_w-lane and x < sheet_x+sheet_w-lane*0.5+13 else 1

func report() -> Dictionary:
	var actions := []
	for row in rows:
		var label: String = row.text + ("  " + row.value if not row.value.is_empty() else "")
		actions.append([row.id,label,row.cycle])
	var text := description
	for tip in help:
		text += " " + tip[1]
	for part in result:
		text += " " + part[0] + " " + part[1] + "."
	if page == "night" and cfg.night_best[cfg.difficulty] > 0:
		text += t(" Nočný rekord "," Night record ") + str(cfg.night_best[cfg.difficulty]) + "."
	if page=="mail" and cfg.post.best[cfg.difficulty] > 0:
		text += t(" Rekord pošty "," Mail record ") + str(cfg.post.best[cfg.difficulty]) + "."
	var title := heading
	var message := ""
	if page == "play":
		title = cfg.area(p)
		text = cfg.task(p)
		message = cue() if not cue().is_empty() else cfg.notice(p) if cfg.captions else ""
		actions.append(["pause",t("Pozastaviť","Pause"),false])
	return {"lang":t("sk","en"),"screen":page,"title":title,"text":text,"cue":message,
		"actions":actions,"armour":ceili(p.armour),"bots":p.bots.size(),"part":p.index(),
		"switches":p.valves,"buoys":p.hauled,"shots":p.shots,"returns":p.returned,"down":p.fallen,
		"muted":cfg.mute,"touch":helm.touch,"saved":not cfg.slot.is_empty(),"focus":helm.focus,
		"session":not cfg.night_slot.is_empty(),"nightBest":cfg.night_best[cfg.difficulty],"night":p.upstream(),"kit":p.watch.kit,"route":p.watch.route,"relay":p.watch.pointer,
		"postal":p is Mail,"mailHeld":not cfg.post.slot.is_empty(),
		"payload":(p as Mail).side if p is Mail else 0,"hoist":(p as Mail).seals if p is Mail else 0,
		"guard":p.guard,"motion":not cfg.still,"services":p.servicing,"state":p.state}
