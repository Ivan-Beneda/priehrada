extends "res://post_wire.gd"
## Short operator messages. Prompts name the current input device.

const RADIO := {
	"begin0": ["Z priehrady sa neozývajú. Vypni strážne stroje.", "The dam has gone silent. Take the sentries offline."],
	"begin1": ["Bóje zbierajú záznamy. Hľadaj ich na plošinách.", "The buoys keep logs. Check the raised platforms."],
	"begin2": ["Slabina je na turbíne. Traf cievku alebo odraz strelu.", "Aim at the coil on the turbine or return a shot."],
	"begin3": ["Druhá cievka napája celý dvor. Sleduj káble.", "The second coil powers the yard. Follow the cables."],
	"begin4": ["Rozvádzač je na hornej lávke. Dole ostala bója.", "The switch is up the stairs. A buoy is on the low walk."],
	"begin5": ["Teraz vyjdi hore na opačnej strane.", "Take the stairs on the opposite side this time."],
	"begin6": ["Tlakové vlny preskoč. Odraz ich nezastaví.", "Jump the pressure waves. Your field cannot stop them."],
	"begin7": ["Karusel stráži prístav. Sleduj kruhy na zemi.", "The Carousel guards the pier. Watch for ground waves."],
	"begin8": ["Nina, dispečing. Dve svetlá blikajú pod hrádzou.", "Nina at dispatch. Two lights are blinking below the wall."],
	"begin9": ["Volavka zhadzuje nálože. Vyjdi z kruhu.", "Herons drop charges. Move out of the ring."],
	"begin10": ["Lucerna hľadá spojenie. Kráčaj v jej kruhu.", "The Lantern needs a link. Walk inside its circle."],
	"begin11": ["Záloha utiahne len jeden okruh. Rozhodni pri pultoch.", "Backup can run only one circuit. Choose at the panels."],
	"begin12": ["Cez viadukt vedie stopa. Drž sa pri Lucerne.", "A trail crosses the viaduct. Follow the Lantern."],
	"begin13": ["Ihla opravuje stroje. Sleduj zelený lúč.", "The Needle repairs sentries. Follow its green beam."],
	"begin14": ["Vidím maják. Dostaň Lucernu k poslednému mostu.", "I see the lighthouse. Lead the Lantern to the last bridge."],
	"begin15": ["Strážca blokuje plavebnú dráhu. Sleduj zem.", "Lock Keeper blocks the channel. Watch the deck."],
	"second": ["Pole vracia oranžové strely späť na stroje.", "Your field sends orange shots back to their source."],
	"help": ["Ďalšia hliadka. Kry sa za čerpadlami.", "Another patrol. Take cover behind the pumps."],
	"buoy0": ["Záznam 1   /   Po búrke prestal fungovať prievoz.", "Log 1   /   The ferry stopped running after the storm."],
	"buoy1": ["Záznam 2   /   V strojovni počuť dynamá aj po odstávke.", "Log 2   /   The dynamos are still humming after shutdown."],
	"buoy2": ["Záznam 3   /   Na cievkach sa drží zvyškový náboj.", "Log 3   /   The coils still carry a charge."],
	"buoy3": ["Záznam 4   /   Záložný okruh spustil strážne stroje.", "Log 4   /   The backup circuit woke the sentries."],
	"buoy4": ["Záznam 5   /   Dolu pod lávkou voda opäť klesá.", "Log 5   /   Water is receding beneath the walkways."],
	"buoy5": ["Záznam 6   /   Z prístavu zaznela lodná húkačka.", "Log 6   /   A ferry horn sounded in the harbour."],
	"buoy6": ["Záznam 7   /   Posádka čaká za vlnolamom.", "Log 7   /   The crew is waiting beyond the breakwater."],
	"buoy7": ["Záznam 8   /   Na brehu zasa svietia majáky.", "Log 8   /   The lighthouses are shining again."],
	"buoy8": ["Nina   1/8    Včera odišli merať hladinu pod hrádzou.", "Nina   1/8    They went below the dam to take readings."],
	"buoy9": ["Nina   2/8    Svietia dvakrát. To je signál našich meračov.", "Nina   2/8    Two flashes. That's our survey crew."],
	"buoy10": ["Nina   3/8    Lucerna zachytila vysielanie cez potrubie.", "Nina   3/8    A transmission is coming through the pipes."],
	"buoy11": ["Nina   4/8    Siréna ich varuje. Stavidlá utíšia vlny.", "Nina   4/8    The siren warns them. Gates calm the waves."],
	"buoy12": ["Nina   5/8    Čln z dielne je ešte pri móle.", "Nina   5/8    The workshop launch is still moored."],
	"buoy13": ["Nina   6/8    Záznamy z bójí tvoria núdzovú frekvenciu.", "Nina   6/8    Buoy tapes carry an emergency frequency."],
	"buoy14": ["Nina   7/8    Ak získame celý tón, môžem ich zavolať.", "Nina   7/8    With the full tone I can call them directly."],
	"buoy15": ["Nina   8/8    Posledná páska je u nás. Skontroluj ostatné.", "Nina   8/8    Last tape secured. Check the others."],
	"last_wave": ["Posledná hliadka na obzore.", "Last patrol in sight."],
	"retune": ["Traf čísla v poradí na paneli.", "Shoot the numbered contacts in the order shown."],
	"reroute": ["Vľavo stíš vlny alebo vpravo varuj meračov.", "Left calms the waves. Right warns the survey crew."],
	"gates": ["Vlny utíchli. Bez sirény pomôže osem pások.", "Water is calm. Find all eight tapes to call the crew."],
	"siren": ["Merači počuli sirénu. Na moste čakaj vlny.", "Crew alerted. Expect pressure waves on the crossing."],
	"escort": ["Vypni sprievod Strážcu. Potom mier na clonu.", "Disable the escort. Aim for Lock Keeper's iris."],
	"offline": ["Dynamo stojí. Stroje sú omráčené.", "Dynamo offline. Sentries are stunned."],
	"phase": ["Znič sprievod, potom mier na Karusel.", "Disable the escort before targeting the Carousel."],
	"incoming": ["Blíži sa druhá hliadka.", "Second patrol approaching."],
	"ready": ["Vzduch je čistý. Zapni rozvádzač s kolesom.", "All clear. Start the switchgear with the wheel."],
	"dock": ["Posledný rozvádzač otvorí plavebnú dráhu.", "The last switch opens the ferry channel."],
	"bridge": ["Čerpadlo beží. Prejdi cez most.", "Pump online. Cross the bridge."],
	"exit0": ["Výťah do strojovne je pripravený.", "Lift to the turbine hall is ready."],
	"exit1": ["Výťah vedie k vysokým lávkam.", "Ride the lift to the high walkways."],
	"exit2": ["Dolu pri móle čaká prievoz.", "The ferry is waiting by the pier."],
	"exit4": ["Nastúp do výťahu. Nina rozsvieti tunel.", "Take the lift. Nina will light the gallery."],
	"exit5": ["Výťah na viadukt čaká.", "Lift to the viaduct standing by."],
	"exit6": ["Na východe svitá. Zostáva maják.", "First light in the east. One last stop." ]
}
const AREAS := [
	["Žeriavový dvor", "Crane yard"],
	["Strojovňa", "Turbine hall"],
	["Vysoké lávky", "High walkways"],
	["Prístav", "Ferry landing"],
	["Suchý dok", "Dry dock"],
	["Tlakový tunel", "Pressure gallery"],
	["Viadukt", "Viaduct"],
	["Maják", "Lighthouse"]
]
const BIND_NAMES := {
	"north":["Dopredu", "Forward"], "west":["Doľava", "Strafe left"],
	"south":["Dozadu", "Backward"], "east":["Doprava", "Strafe right"],
	"fire":["Výstrel", "Fire"], "guard":["Odraz", "Reflect"], "hop":["Skok", "Jump"],
	"dash":["Úhyb", "Dash"], "use":["Spínač", "Use switch"], "aim":["Priblíženie", "Focus"]
}

func t(sk: String, en: String) -> String:
	return en if english else sk

func either(pair: Array) -> String:
	return pair[int(english)]

func area(p: Patrol) -> String:
	if p is Courier:
		return either(ROOMS[p.yard])
	return either(AREAS[p.sector])

func mode(which: int = -1) -> String:
	return either([["Pokojná", "Easy"], ["Bežná", "Normal"], ["Búrka", "Storm"]][difficulty if which < 0 else which])

func notice(p: Patrol) -> String:
	if p is Courier:
		return postage(p)
	if p.radio_time > 0 and RADIO.has(p.radio):
		return either(RADIO[p.radio])
	return ""

func code(i: int) -> String:
	if i >= 16:
		return "P%d" % (i-15)
	return ("0%d" % (1 + (i >> 1))) + ("A" if i % 2 == 0 else "B")

func duration(seconds: float) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), int(seconds) % 60]

func outfit(kit: int) -> String:
	return t("Oblúk","Arc") if kit == Patrol.Watch.ARC else t("Ventil","Relief")

func closing(p: Patrol) -> String:
	return either([
		["VODA KLESÁ", "LOW WATER"],
		["ČISTÝ TÓN", "CLEAR SIGNAL"],
		["SIRÉNA", "SIREN"],
		["PRVÉ SVETLO", "FIRST LIGHT"]
	][p.watch.ending(p.hauled)])

func epilogue(p: Patrol) -> String:
	return either([
		["Voda klesla. Merači prečkali noc na veži. Bez signálu ich našla až ranná hliadka.",
		 "The water receded. Without a signal the crew spent the night in the tower until the dawn patrol found them."],
		["Stavidlá skrotili vodu. Z ôsmich pások Nina zložila tón a priviedla meračov do bezpečia.",
		 "The gates calmed the water. Nina rebuilt the signal from eight tapes and guided the crew home."],
		["Siréna prebudila meračov včas. Presunuli sa k majáku. Vlny odniesli čln z dielne.",
		 "The siren woke the crew in time. They reached the light. The workshop launch was swept away."],
		["Po siréne vyrazili k mólu. Nina našla ich frekvenciu. Vracajú sa aj s člnom.",
		 "The siren led them to the pier. Nina used all eight tapes to raise them by radio. They brought the launch back."]
	][p.watch.ending(p.hauled)])

func task(p: Patrol) -> String:
	if p is Courier:
		return post_task(p)
	match p.state:
		Patrol.DEFEND:
			if p.watch.active():
				var percent := floori(p.watch.ratio()*100)
				if p.watch.nearby and not p.bots.is_empty() and p.watch.ratio() >= float(p.wave+1)/p.FORMATIONS[p.index()].size():
					return t("Uvoľni cestu", "Clear the way")
				return t("Sprevádzaj", "Escort") + "   " + str(percent) + "%"
			if p.linked():
				return t("Znič sprievod", "Disable escort")
			if p.dynamo > 0:
				return t("Traf cievku", "Hit the coil")
			if p.captain:
				if p.upstream():
					return t("Zastav Strážcu", "Stop Lock Keeper")
				return t("Zastav Karusel", "Stop the Carousel")
			if p.pause_wave > 0:
				return t("Ďalšia hliadka", "Next patrol")
			return t("Znič stroje", "Disable sentries") + ("   %d/%d" % [p.wave + 1, p.FORMATIONS[p.index()].size()])
		Patrol.RELAY:
			return t("Traf relé ","Hit relay ") + str(1+int(p.watch.sequence[p.watch.pointer]))
		Patrol.REROUTE:
			return t("Vyber okruh","Choose circuit")
		Patrol.REPAIR:
			if p.servicing:
				return t("Spúšťam čerpadlo", "Pump starting")
			return t("Zapni rozvádzač", "Start switchgear")
		Patrol.CROSS:
			return t("Prejdi cez most", "Cross bridge") if p.bridge >= 1.0 else t("Most stúpa", "Bridge rising")
		Patrol.EXIT:
			return t("Vojdi do výťahu", "Enter the lift")
		Patrol.ARRIVAL, Patrol.WON:
			return t("Prievoz premáva", "Ferry in service")
	return t("Spojenie prerušené", "Signal lost")
