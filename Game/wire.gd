extends "res://settings.gd"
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
	"offline": ["Dynamo stojí. Stroje sú omráčené.", "Dynamo offline. Sentries are stunned."],
	"phase": ["Znič sprievod, potom mier na Karusel.", "Disable the escort before targeting the Carousel."],
	"incoming": ["Blíži sa druhá hliadka.", "Second patrol approaching."],
	"ready": ["Vzduch je čistý. Zapni rozvádzač s kolesom.", "All clear. Start the switchgear with the wheel."],
	"dock": ["Posledný rozvádzač otvorí plavebnú dráhu.", "The last switch opens the ferry channel."],
	"bridge": ["Čerpadlo beží. Prejdi cez most.", "Pump online. Cross the bridge."],
	"exit0": ["Výťah do strojovne je pripravený.", "Lift to the turbine hall is ready."],
	"exit1": ["Výťah vedie k vysokým lávkam.", "Ride the lift to the high walkways."],
	"exit2": ["Dolu pri móle čaká prievoz.", "The ferry is waiting by the pier."]
}
const AREAS := [
	["Žeriavový dvor", "Crane yard"],
	["Strojovňa", "Turbine hall"],
	["Vysoké lávky", "High walkways"],
	["Prístav", "Ferry landing"]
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
	return either(AREAS[p.sector])

func mode(which: int = -1) -> String:
	return either([["Pokojná", "Easy"], ["Bežná", "Normal"], ["Búrka", "Storm"]][difficulty if which < 0 else which])

func notice(p: Patrol) -> String:
	if p.radio_time > 0 and RADIO.has(p.radio):
		return either(RADIO[p.radio])
	return ""

func code(i: int) -> String:
	return ("0%d" % (1 + (i >> 1))) + ("A" if i % 2 == 0 else "B")

func duration(seconds: float) -> String:
	return "%02d:%02d" % [floori(seconds / 60.0), int(seconds) % 60]

func task(p: Patrol) -> String:
	match p.state:
		Patrol.DEFEND:
			if p.linked():
				return t("Znič sprievod", "Disable escort")
			if p.dynamo > 0:
				return t("Traf cievku", "Hit the coil")
			if p.captain:
				return t("Zastav Karusel", "Stop the Carousel")
			if p.pause_wave > 0:
				return t("Ďalšia hliadka", "Next patrol")
			return t("Znič stroje", "Disable sentries") + ("   %d/%d" % [p.wave + 1, p.FORMATIONS[p.index()].size()])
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
