# Priehrada 1.3.0 · Posledná pošta

28. decembra 2026 · Godot 4.7.2 Standard · Windows x64 a WebGL 2 · SK / EN

[Spustenie a ovládanie](START.txt) · [Overenie](TESTING.md) · [Zábery a video](MEDIA.md) · [Export](BUILD.md)

Poštárka Ema zbierala listy, kým jej voda nesiahala po schody. Teraz sa ozvala dispečerke Nine zo starej výpravne. Má dva člny a na lodnom výťahu funguje jediné lano. Na prvom člne je pošta zo zatopenej dediny vrátane listu od Nininho otca. Druhý vezie hmlový zvon, bez ktorého prievoz po zotmení nepremáva.

![Navijak ťahá hliadku z poštového skladu na lávku](mail-winch.webp)

## Prvá cesta hliadky

V hlavnom menu vyber **Poslednú poštu** a potom **Vyraziť**. Do skladu sa dá vstúpiť priamo aj s rozhranou dennou či nočnou hliadkou. Cieľ a najbližší úkon sú pod označením pracoviska. Na okraji obrazu hľadaj značku háka alebo terča.

| Úsek | Čo urobiť |
| --- | --- |
| [P1 · Poštový sklad](mail-winch.webp) | Prestreľ zámok na vrátach. Keď sa otvoria, zamier vľavo nahor na kotvu. Stlač **E**, **X** na ovládači alebo symbol háka na dotykovej obrazovke. |
| [P2 · Triediareň](mail-line.webp) | Hák načas strhne štít zo stroja. Do odkrytého stredu vystreľ krátku dávku. Ak sa pancier zatvorí, znova ho stiahni. |
| [P3 · Vysoká koľaj](mail-trolley.webp) | Z vozíka triafaj očíslované západky. Pristaví sa vždy tam, kde treba uvoľniť koľaj alebo odstaviť stráž. |
| [P4 · Posledné lano](mail-cargo.webp) | Zamier na spínač nákladu. Prvé stlačenie ukáže účinok voľby, druhé ho potvrdí. Až do odchodu sa dá náklad zmeniť. Odíď hákom ku kotve zvoleného člna. |
| [P5 · Dve vane](mail-lift.webp) | Vystúp s člnom na hornú hladinu. Pozri sa aj nad bránu. Kým neuvoľníš západku alebo nezastavíš stráž, vaňa sa nepohne ďalej. |

Na miestach P1, P2 a P4 sa dá spolu nájsť [trojica pohľadníc](../Game/post_wire.gd) od Jozefa, Žofie a Niny. Priblíž sa k obálke. Obnoví najviac 36 bodov panciera, dobije pole a pridá 320 bodov. V pauze si ju môžeš prečítať. Kompletná zbierka zmení doslov pri oboch nákladoch.

### Dva člny

**Listy, ľavá vaňa.** Debny na plošinách zachytia aj tvoje strely. Kry sa za nimi počas chladenia navijaka a pred výstrelom vyjdi nabok.

**Zvon, pravá vaňa.** Pravidelný úder ruší prilietajúce strely a na okamih zastaví strážne stroje. Odrazené strely pokračujú k cieľu. Počas aktívneho boja je medzi údermi 7,15 sekundy herného času.

![Strážny mechanizmus sa dvíha nad komoru a signalizuje blížiacu sa vlnu](mail-wash.webp)

### Tri fázy žeriava

1. **Kliešte.** Počkaj, kým jedna čeľusť zaberie. Hák strhne kryt a odkryje kĺb pre streľbu. Po zapískaní sleduj podlahu a odpočet. Vlnu preskoč alebo použi úhyb.
2. **Razník.** Nalákaj ho na jednu lávku. Keď sa rozsvieti podlaha, [pritiahni sa na druhú](mail-stamp.webp). Pri tomto presune stačí stlačiť hák bez mierenia. Úder do prázdnej lávky odistí protiľahlý bubon. Traf ho a zopakuj postup na druhej strane. Ak ťa razník zasiahne, počkaj na ďalší pokus.
3. **Oko žeriava.** Zostupujúca plošina otvorí cestu do stredu. [Vráť strelu do oka](mail-return.webp) a páľ, kým je otvorené. Druhá cesta je rozbiť oba bočné bubny a potom trafiť stred. Jadro vytiahni hákom. Pri odchode môžeš plavbu preskočiť tým istým tlačidlom.

<details>
<summary>Ako sa príbeh skončí</summary>

[Čln s listami](mail-boat.webp) dorazí k novej pošte. Nina dostane otcov list, no prievoz musí čakať, kým sa zdvihne hmla. Ak sa zachráni [zvon](mail-ema.webp), Ema odloží poštu v suchu a bude obyvateľom čítať listy cez rádio. Posledný prievoz sa vráti aj za tmy. Pohľadnice prezradia, prečo na novej ulici chýbalo číslo jeden a komu patrí hojdačka pri vode.

</details>

## Ako je postavený výstup

[Plán komory](../Game/post_plan.gd) počíta v metroch. Vozík má dráhu 16 m, obe vane prekonávajú výšku 20,8 m v opačných smeroch a posledná pracovná plošina je 44,5 m nad skladom. Poloha paluby sa premietne aj do krytov, kolízií a pohybu hráča pri výskoku. Rozmery aj príbeh sú vymyslené. Podnetom pre dvojicu vaní bol opis [lodného výťahu v Andertone](https://canalrivertrust.org.uk/things-to-do/canal-history/history-features-and-articles/rolling-back-the-years-at-anderton-boat-lift) od Canal & River Trust.

[Navijak](../Game/post_drive.gd) má vlastný výber cieľa pre hák a samostatný výpočet zásahu strelou. Lano vedie medzi pevnými kotvami po určenom oblúku. Za letu sa dá rozhliadať. Pri obmedzenom pohybe sa presun skráti na 0,24 s. [Riadenie stretnutí](../Game/post_runner.gd) sleduje aj miesto, na ktoré razník zamieril skôr, než sa hliadka pohla. Hráč si tak môže načasovať únik podľa značky.

Návrh vychádza z postupu skúšania krátkych [herných situácií pred ich prepojením](https://www.gdcvault.com/play/1025105/Designing-Unforgettable-Titanfall-Single-Player), z prednášky [Invisible Intuition](https://gdcvault.com/play/1025529/Level-Design-Workshop-Invisible-Intuition) o vedení pohľadu a z rozboru [taktických rozhodnutí v priestore](https://media.gdcvault.com/gdceurope2016/presentations/Ellis_Peter_CreatingConflictCombat.pdf) Petra Ellisa. Pri finále pomohol [rozbor súbojov od Itaya Kerena](https://gdcvault.com/play/1024921/Boss-Up-Boss-Battle-Design). Hák najprv slúži na cestovanie, potom na odistenie cieľa a nakoniec na únik pred úderom.

### Meradlá a ovládanie

[Porovnanie ukazovateľov vo FPS od Peacockeovej a kol.](https://www.yorku.ca/mack/ec2018.html) rozlišuje čítanie zdravia a stavu zbrane. V tejto hre má preto pancier pevnú polohu. Ručička na [navijaku V-9](../Game/post_rig.gd) ukazuje teplotu a päť svetiel návrat lana. Keď svietia všetky, hák je pripravený. Na širokej obrazovke dopĺňa ručičku údaj v percentách priamo v ciferníku.

![Ovládanie v Edge po obnovení pozície v triediarni](mail-touch.webp)

Na [úzkom displeji](../Game/post_hud.gd) sa telo navijaka presunie dovnútra tak, aby prst na háku nezakrýval ručičku. Po stlačení pauzy môžeš v ľavom hornom rohu prejsť na textové menu a otvoriť pohľadnice. Výstraha pred nárazom má tvar, text aj zvuk. Nad svetlou vodou má vysielačka aj voľba preskočenia tmavý podklad. Väčšie ukazovatele zväčšia aj titulky. Podkladom boli usmernenia Microsoftu pre [titulky](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/104) a [pohyb kamery](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/117). Skúšky sú opísané v [protokole](TESTING.md).

### Dielňa

[Samostatná scéna Blenderu](../art/PoslednaPosta.blend) vznikla zo [skriptu na tvorbu modelov](../art/mailboat.py). Obsahuje 11 zostáv so 40 pohyblivými alebo pevnými dielmi. Majú spolu 41 592 trojuholníkov. Všetkých 25 súborov GLB v troch výpravách má po importe 93 652 trojuholníkov. Ide o súčet modelov v knižnici. Geometria sveta, opakované diely a efekty sa počítajú osobitne.

[Animácie v Godote](../Game/post_cars.gd) používajú samostatné osi čeľustí, cievky, bubnov a zvona. Na [člne](mail-ema.webp) sa poštárka obzerá a zdvihne ruku. Hlava a rukávy sa natáčajú ako samostatné diely. [Stará výpravňa](../Game/post_site.gd) a [breh nad komorou](../Game/post_detail.gd) sa skladajú z vlastnej geometrie, nápisov a značiek.

[Materiál](../Game/shaders/post_skin.gdshader) rozlišuje vlhký betón, tehlu, farbu a odkrytý kov podľa povrchu a výšky nad vodou. Ako pomôcka slúžil opis [drsnosti a kovovosti vo Filamente](https://google.github.io/filament/main/materials.html). [Voda](../Game/shaders/post_pool.gdshader) vrství smerové vlny, odlesk oblohy a pás peny za člnom. Princíp kombinovania rôznych dĺžok vĺn opisuje [GPU Gems](https://developer.nvidia.com/gpugems/gpugems/part-i-natural-effects/chapter-1-effective-water-simulation-physical-models). Odrazy oblohy sú približné. Hra nesimuluje prúdenie vody.

[Osem nových zvukov](../art/foley.py) vzniklo syntézou krátkych úderov, tlmeného kmitania a šumu pri 24 kHz. Cievka sa po napnutí lana rozbehne, pri náraze zaznie kov a pri otvorení pohľadnice papier. [Zvukový systém](../Game/sound.gd) mieša udalosti podľa polohy a zachováva pôvodnú hudbu a slučku vody. Dialóg sa číta ako text. Na kontrolu úrovní slúžili [odporúčania Godotu pre mix](https://docs.godotengine.org/en/4.7/tutorials/audio/audio_buses.html).

Obnovu podkladov spúšťaj z koreňa repozitára do dvoch nových priečinkov. Použité boli Blender 5.3.1 a Python 3.12. Zostavenie hry už obsahuje exportované modely aj zvuky.

```powershell
blender --background --factory-startup --threads 3 --disable-autoexec --python-exit-code 1 --python art/mailboat.py -- dist/modely-posty
python -B art/foley.py dist/zvuky-posty
```

Odkazy skontrolované 28. decembra 2026. Predlohy pre štúdium mechaník a osvetlenia neposkytujú hre žiadne podklady. Nové modely, materiály, texty a zvukové efekty vznikli pre túto hru s asistenciou OpenAI Codexu. Codex pomáhal aj s programovaním, testami, strihom zo skutočnej hry a dokumentáciou. Pôvodná hudba a kredity zostávajú v platnosti. [Licenčné texty písiem](../Game/notices/) a [licencie Godotu](https://docs.godotengine.org/en/4.7/about/complying_with_licenses.html) sú v oboch distribúciách v súbore `THIRD-PARTY.txt`.
