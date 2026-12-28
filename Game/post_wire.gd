extends "res://settings.gd"
## Short line-side signs, spoken-length dispatch and permanent reading copies.

const Courier := preload("res://post_runner.gd")
const PostSave := preload("res://post_save.gd")
const ROOMS := [
	["Poštový sklad", "Mail hall"],
	["Triediareň", "Sorting room"],
	["Vysoká koľaj", "Cross rail"],
	["Posledné lano", "Last line"],
	["Dve vane", "Twin caissons"],
	["Kliešte", "Talons"],
	["Razník", "The stamp"],
	["Oko žeriava", "Crane eye"],
]
const CARDS := [
	["Dom č. 9   ·   Jozef", "No. 9   ·   Jozef",
	"Keď zazvoní pod vodou, som doma. Odkáž Nine, že som prístav nechal rozsvietený.",
	"When the bell rings underwater, I’m home. Tell Nina I left the lights on at the landing."],
	["Pekáreň   ·   Žofia", "The bakery   ·   Žofia",
	"Ema, v novej ulici začali domom číslo dva. Jednotku ti nechávame na poštu.",
	"Ema, the new street starts at number two. We’ve saved number one for your post office."],
	["Prievoz   ·   Nina", "Ferry   ·   Nina",
	"Oci, na druhej strane je tiež vŕba. Uviazala som na ňu tvoju lanovú hojdačku.",
	"Dad, there’s a willow on this bank too. I tied your rope swing to it."]
]
const DISPATCH := {
	"leg0": ["Ema  /  Nina, počuješ ten zvon? Od zatopenia obce mlčal.", "Ema  /  Nina, hear the bell? It’s been silent since the valley flooded."],
	"gate": ["Nina  /  Počujem. Si pri pošte? Posielam hliadku.", "Nina  /  I hear it. Are you at the post office? I’m sending a patrol."],
	"leg1": ["Ema  /  Zbierala som poštu, až kým voda neprišla po schody.", "Ema  /  I kept collecting the mail until the water reached the steps."],
	"twins": ["Nina  /  Otec by nikdy neodišiel bez poslednej tašky.", "Nina  /  Dad would never have left that last bag behind."],
	"leg2": ["Ema  /  V taške je aj list pre teba. Poznám jeho písmo.", "Ema  /  There’s one for you too. I know his handwriting."],
	"leg3": ["Ema  /  Zostalo jediné lano. Dvihneme listy alebo hmlový zvon.", "Ema  /  One cable left. We can lift the letters or the fog bell."],
	"mail": ["Nina  /  Truhlice nás ochránia. Bez zvona vyplávame až ráno.", "Nina  /  The trunks give cover. Without the bell we sail by daylight."],
	"bell": ["Nina  /  Zvon rozptýli strely. Listy Ema uloží na suchu.", "Nina  /  The bell clears shots. Ema can store the mail on dry land."],
	"takeboat": ["Ema  /  Listy sú na palube. Drž sa nad ľavou vaňou.", "Ema  /  Mail aboard. Stay over the left tank."],
	"takebell": ["Ema  /  Zvon je na palube. Ber pravú vaňu.", "Ema  /  Bell aboard. Take the right tank."],
	"leg4": ["Nina  /  Keď jedna vaňa stúpa, druhá klesá. Uvoľni západky.", "Nina  /  One tank rises as the other falls. Release the catches."],
	"leg5": ["Ema  /  Žeriav sa zasekol v komore. Hák z neho strhne pancier.", "Ema  /  That crane jammed across the lock. Take its jaws apart."],
	"leg6": ["Nina  /  Nalákaj razník na lávku. Lanom sa pritiahni na druhú.", "Nina  /  Draw the stamp to your balcony. Cross on the cable."],
	"evade": ["Nina  /  Keď sa rozsvieti podlaha, použi hák. Mieriť netreba.", "Nina  /  Press the hook when the floor lights up. No aim needed."],
	"tricked": ["Ema  /  Razník minul! Protiľahlý bubon je odkrytý.", "Ema  /  It missed! That pulled the guard off the opposite drum."],
	"change": ["Nina  /  Ešte druhá strana. Počkaj na znamenie.", "Nina  /  One more side. Wait for the signal."],
	"climb": ["Nina  /  Oba bubny stoja. Hore na centrálnu plošinu!", "Nina  /  Both drums stopped. Up to the middle platform!"],
	"leg7": ["Nina  /  Odraz strelu do oka alebo rozbi oba bočné bubny.", "Nina  /  Reflect a shot at the eye or break both side drums."],
	"reflected": ["Ema  /  Oko je otvorené. Páľ do stredu!", "Ema  /  The eye is open. Fire at its centre!"],
	"exposed": ["Nina  /  Zachyť jadro a vytiahni ho!", "Nina  /  Catch the core. Pull it out!"],
	"out0": ["Nina  /  Vidíš žltú kotvu? Navijak ťa vynesie hore.", "Nina  /  See the yellow anchor? The winch can take you up."],
	"out1": ["Ema  /  Naskoč na vozík. Prevezie ťa cez komoru.", "Ema  /  Take the trolley across the lock."],
	"out2": ["Nina  /  Vo výpravni je posledné lano.", "Nina  /  The last cable is at dispatch."],
	"out4": ["Ema  /  Sme hore. Bránu stále drží starý žeriav.", "Ema  /  We’re up. The old crane is still holding the gate."],
	"out5": ["Nina  /  Vyber si jednu z lávok nad vodou.", "Nina  /  Choose either balcony above the water."],
	"out6": ["Nina  /  Už len oko. Vytiahni sa po poslednom lane.", "Nina  /  Just the eye now. Take the final line."],
}
const CLOSE := [
	[["Ema  /  Brána sa otvára. Po rokoch zas veziem poštu.", "Ema  /  Gate rising. First delivery in years."],
	 ["Nina  /  Na obálke je adresa nášho starého domu.", "Nina  /  The envelope still has our old address."],
	 ["Ema  /  Otvor ju. Odvez ma na ulicu, kde chýba jednotka.", "Ema  /  Open it. Take me to the street missing number one."]],
	[["Ema  /  Zvon je vonku. Počuješ ho aj na hornom brehu?", "Ema  /  The bell is out. Can you hear it up there?"],
	 ["Nina  /  Počujú ho všetci. Aj v hmle trafíme domov.", "Nina  /  We all can. We’ll find home through the fog."],
	 ["Ema  /  Zapni vysielač. Dnes večer prečítam prvý list.", "Ema  /  Turn on the radio. I’ll read the first letter tonight."]]
]
var post := PostSave.new()

func recover() -> void:
	super()
	post.allowed = allowed and (path == SAVE or post.path != PostSave.ENVELOPE)
	post.recover()

func remember(p: Patrol) -> void:
	if p is Courier:
		post.remember(p)
	else:
		super(p)

func record(p: Patrol) -> void:
	if p is Courier:
		post.record(p)
	else:
		super(p)

func words(sk: String, en: String) -> String:
	return en if english else sk

func post_stamp(i: int, title: bool) -> String:
	return CARDS[i][(0 if title else 2) + int(english)]

func postage(p: Courier) -> String:
	if p.state == Courier.ARRIVAL:
		var step := 0 if p.ending_time<3.51 else 1 if p.ending_time<7.32 else 2
		return CLOSE[0 if p.side==Courier.MAIL else 1][step][int(english)]
	if p.radio_time <= 0:
		return ""
	if p.radio.begins_with("card") and p.last_letter in [0,1,2]:
		return post_stamp(p.last_letter,false)
	if DISPATCH.has(p.radio):
		return DISPATCH[p.radio][int(english)]
	return ""

func post_result(p: Courier) -> String:
	if p.side == Courier.MAIL:
		if p.mask==7:
			return words("Nina otvorila otcov list pod vŕbou. Ema dostala kľúč od pošty na novej ulici číslo jeden. Kým vrátia zvon, prievoz jazdí iba cez deň.",
				"Nina opens her dad’s letter under the willow. Ema has the key to the post office at number one. Until the bell returns the ferry runs by day.")
		return words("Poštárka Ema doručila poslednú tašku. Na dne našla list od Nininho otca. Prievoz vyrazí ráno, keď sa zdvihne hmla.",
			"Ema delivers the last bag. A letter from Nina’s father lies at the bottom. The ferry must wait until the fog lifts.")
	if p.mask==7:
		return words("V tme sa ozval Jozefov zvon. Ema odkladá listy v suchej výpravni. Prvý večer číta cez rádio o hojdačke pod vŕbou.",
			"Jozef’s bell rings in the dark. Ema keeps the mail dry at dispatch. On air that evening she reads about the willow swing.")
	return words("Zvon viedol domov aj posledný prievoz. Listy ostali v suchej výpravni. Každý večer Ema prečíta jeden do rádia.",
		"The bell guides the last ferry home. The letters stay dry at dispatch. Each evening Ema reads one on the radio.")

func post_task(p: Courier) -> String:
	if p.state in [Courier.ARRIVAL,Courier.WON]:
		return words("Listy na ceste","Mail aboard") if p.side==Courier.MAIL else words("Zvon nad vodou","Bell afloat")
	if p.travel_time>0:
		return words("Na lane","On the line")
	if p.yard == Courier.OFFICE:
		if p.confirmed:
			return words("Na ľavý čln","Left boat") if p.selected<0 else words("Na pravý čln","Right boat")
		if p.selected==0:
			return words("Vyber náklad","Choose cargo")
		return words("Potvrď listy","Confirm letters") if p.selected<0 else words("Potvrď zvon","Confirm bell")
	if p.yard == Courier.EYELET and p.completed:
		return words("Vytiahni jadro","Pull the core")
	if p.yard==Courier.TOWERS and p.completed and p.crown<1.0:
		return words("Výťah klesá","Lift descending")
	if p.completed:
		return words("Zachyť kotvu","Hook the anchor")
	if p.sweep_age>0:
		if p.yard==Courier.TOWERS:
			return words("Na druhú lávku!","Hook across!")
		return words("Preskoč vlnu","Jump the wash")
	if p.yard==Courier.GATE:
		return words("Prestreľ zámok","Shoot the lock") if p.seals==0 else words("Brána sa otvára","Gate opening")
	if p.yard in [Courier.RAIL,Courier.BOAT] and p.locking():
		return words("Traf západku","Shoot catch")+"   "+str(p.seals+1)+"/3"
	if not p.bots.is_empty():
		for bot in p.bots:
			if bot.role==Courier.Machine.SHIELD and bot.open<=0:
				return words("Strhni pancier","Strip armour")
		return words("Vypni stroje","Stop the guards")
	match p.yard:
		Courier.BOAT:
			return words("Stúpaj s člnom","Ride the lift")
		Courier.RAIL:
			return words("Prevez sa vozíkom","Ride the rail")
		Courier.TALONS:
			for m in p.marks:
				if m.shoots():
					return words("Páľ do čeľuste","Fire at the jaw")
			return words("Chyť čeľusť","Catch the jaw") if not p.marks.is_empty() else words("Počkaj na záber","Wait for the bite")
		Courier.TOWERS:
			return words("Traf bubon","Shoot the drum") if not p.marks.is_empty() else words("Nalákaj razník","Bait the stamp")
		Courier.EYELET:
			if p.iris>0 and (p.overload_time>0 or p.rotor[0]+p.rotor[1]==0):
				return words("Traf oko","Shoot the eye")
			return words("Odraz strelu alebo traf bubny","Reflect or hit drums")
	return words("Uvoľni komoru","Clear the lock")
