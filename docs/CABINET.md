# Priehrada 1.2.0 · Poľný rozvádzač

27. decembra 2026 · Godot 4.7.2 Standard · OpenGL Compatibility · Windows x64 a WebGL 2

[Spustenie](START.txt) · [Zostavenie](BUILD.md) · [Hliadka](DESIGN.md) · [Nočná smena](NIGHT.md)

![Prepínače v hlavnom menu nad strojovňou](title.webp)

## Čo sledovať v boji

- Veľké meradlo vľavo sleduje pancier. Malé so štítom ukazuje rezervu odrazového poľa. Dvojitá šípka svieti, keď je pripravený úhyb.
- Ručička na puške a číslo pod ňou reagujú na teplotu. Hranica prehrievania je vpravo. Pri zložení pušky k rozvádzaču, pri malom zábere a na dotykovej obrazovke sa teplota presunie na samostatný prístroj.
- Nad cieľom je osem kontroliek. Hľadané relé označuje šípka a číslo. Po zásahu sa na jeho mieste objaví značka začiarknutia. V pauze nájdeš čas, skóre a záznamy z bójí.
- Čísla od 1 po počet viditeľných riadkov presunú výber. Home a End skočia na prvý a posledný riadok. Enter potvrdí. Šípky do strán otáčajú zvoleným prepínačom. Na webe otvára F2 textové menu.

## Námet a hranice spracovania

[Kremnická banská spoločnosť](https://kb-s.sk/elektricka-energia/) opisuje nádrže, tlakové potrubia a podzemnú elektráreň s horizontálnymi Peltonovými agregátmi. Pri návrhu hry poslúžila väzba otvoreného dvora na uzavretú strojovňu a tunel. Inšpiráciou pre zelený odtieň skrine a zoskupenie prístrojov bola aj [velínová technika Tilbury B](https://www.powerstations.uk/tilbury-b-control-room/) z iného typu elektrárne. Brezová, rozvody aj reakcie zariadení sú vymyslené. Fotografie a schémy z týchto zdrojov sa v hre nepoužívajú.

[Prehľad herných rozhraní](https://www.gamedeveloper.com/design/user-interface-design-in-video-games) opisuje aj problém čitateľnosti údajov umiestnených na hernom predmete. Preto sa v [kit.gd](../Game/kit.gd) číslo viaže na pohyb zadnej časti pušky, kým pancier zostáva na pevnom mieste. Číslo sa premieta rovnakým výpočtom ako vrcholy [modelu pušky](../Game/shaders/induktor.gdshader). Používateľská voľba zorného poľa kamery mení priestor okolo nej.

## Od prototypu k meradlám

[Control](https://docs.godotengine.org/en/stable/classes/class_control.html) má vlastné [kreslenie](https://docs.godotengine.org/en/stable/tutorials/2d/custom_drawing_in_2d.html). [Ponuka](../Game/front.gd) používa tie isté obdĺžniky na kreslenie a zásah prstom. [Výber](../Game/main.gd) spracúva smerové tlačidlá, číselné klávesy, myš a dotyk. Keďže ide o jediný kresliaci prvok, poradie volieb udržiava [desk.gd](../Game/desk.gd). [Webová vrstva](../web/player.js) preberá tie isté názvy a voľby do prvkov HTML. Návrh sa opiera o [ovládanie smerovými tlačidlami](https://docs.godotengine.org/en/stable/tutorials/ui/gui_navigation.html), [rôzne pomery strán](https://docs.godotengine.org/en/stable/tutorials/rendering/multiple_resolutions.html) a [rozlíšenie stavov aj bez farby](https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/).

Pre hlásenia dispečingu vychádza [pomer jasu](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html) medzi plnou bielou farbou písma `#fffdf5` a obrysom `#09202a` približne 16,47 ku 1. Pri výzve `#ffc44c` má tmavý obrys rovnakú farbu. Na videu boli skontrolované denné aj nočné nápisy oproti mrakom, podsvietené výsledky a kontrolky. Výpočet sa týka vzoriek plných farieb. Okraje písmen ovplyvňuje vyhladzovanie a kompresia. Textové menu sprístupňuje ponuky, samotný boj zostáva vizuálny.

## Prostredie a zvuk

[Spoločná textúra](../Game/weather.gd) vzniká v pamäti zo [súvislého šumu](https://docs.godotengine.org/en/stable/classes/class_noise.html) na začiatku relácie. Betón používa navyše masku pôdorysov vychádzajúcu z kolíznych rozmerov. [Oceľ](../Game/shaders/steel.gdshader) mení drsnosť a kovovosť v miestach opotrebovania. Súradnice povrchu sa pri vysunutí mosta pohybujú s dielom. [Ventily, poistky, hadice a kryty](../Game/fittings.gd) prechádzajú do spoločného povrchu na jednu oblasť. Voľba detailov ich dokáže vypnúť. Dodatočné objímky [pušky](../Game/rig.gd) vznikajú v Godote. Počty dielov GLB v dokumentácii preto ostávajú rovnaké.

Podkladom boli [priestorové shadery](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html), [materiálové parametre](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html) a [zníženie nákladov na vykresľovanie](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html). [Voda](../Game/shaders/water.gdshader) približuje odlesky podľa smeru pohľadu a vlniek. Obzor využíva vrstvy svahov a dve prekrížené plochy na strom. Svetlo pušky sa počíta samostatne. Ide o výtvarnú aproximáciu. [Odrazy zvuku](../Game/sound.gd) v tuneli a strojovni používajú oneskorené, stíšené prehratie pôvodných krátkych efektov. Pôvodná hudba je bez zmien.

## Overenie

| Skúška | Výsledok 27. decembra 2026 |
| --- | --- |
| [Pravidlá hliadky](../Game/tests/contract.gd), [pohyb](../Game/tests/mechanics.gd) a [nočné pravidlá](../Game/tests/watch_rules.gd) | 47, 5 a 71 úspešných kontrol. |
| [Denná trasa](../Game/tests/voyage.gd) a [nočná trasa](../Game/tests/night.gd) | Sedem variantov pôvodnej hliadky, dvanásť variantov smeny. Zachované štyri rozuzlenia. |
| [Rozvádzač](../Game/tests/panel.gd) | Po 267 kontrol pri 1600 × 900, 390 × 810, 750 × 350 a 320 × 640. Výber, obe šípky, fyzické rozmery, pevná projekcia, porážka a opakovanie. |
| [Denná galéria](../Game/tests/shots.gd) a [nočná galéria](../Game/tests/afterhours.gd) | 7 a 144 kandidátov pri 1920 × 1080. Uchovaných je po sedem snímok pre každú trasu. |
| Windows x64, SK a EN | Denná hliadka 18 555 bodov, 41 strojov, 28 odrazov. Nočná smena 22 600 bodov, 52 strojov, 19 odrazov. Obe s ôsmimi bójami a rozvádzačmi. |
| [Export pre web](../tests/patrol.mjs) | Dva denné a dva nočné prechody cez WebAssembly v bezokennom Edge. |
| [Kontrolné body](../tests/storage.mjs) | Štyri spustenia na každej platforme. Zápis, obnova, neplatný okruh v nočnej pozícii a návrat k platnej dennej pozícii so zachovaným rekordom. |
| [Nástup a zábery](../tests/cabinet.mjs) | Načítanie, výber číslicou, textové menu, štart a pauza. Prehranie a preskoky v ukážkach, spracovanie slovenských aj anglických titulkov v Edge. |

Po [zostavení](BUILD.md) a príprave [základných testov](TESTING.md) možno spustiť aj tieto skúšky.

```powershell
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/panel-320).FullName
godot --path Game --resolution 320x640 --fixed-fps 60 --script res://tests/panel.gd -- touch large --en
node --test tests/distribution.test.mjs tests/browser.mjs tests/patrol.mjs tests/storage.mjs tests/night_media.mjs tests/cabinet.mjs
```

[Filmový postup](MEDIA.md) zachováva časovanie oboch kampaní. Pre menšiu priebežnú veľkosť nočného záznamu možno pridať za názov skriptu `-- jpeg` a nahradiť vo vstupoch FFmpeg príponu PNG príponou JPG. Premenná `PRIEHRADA_COMPARE` určuje voliteľný prázdny priečinok kontrolných snímok z prehliadača. Premenná `PRIEHRADA_MEDIA` sprístupní testom hotové videá, vrátane krátkej slučky `priehrada-loop-compact.mp4` v rozlíšení 896 × 504 s dĺžkou 4,1 s. Bez nej sa video skúšky vynechajú.

Archív `Priehrada-Windows-1.2.0.zip` má 39 990 144 bajtov. Odtlačok SHA-256 je `5e57c8be960d375ae414474205fe7ed29f0212e7e6ed826026a49b28e976c3c3`.

Kontrola prebehla na Windows s grafickým zariadením a lokálnym webovým serverom. Mobilné rozmery, viac dotykov a hra ovládaná pilotom sú simulované testy. Fyzický ovládač, telefón, podpis Windows a nezávislý audit prístupnosti neboli súčasťou skúšky. Zdroje v tejto poznámke boli konzultované 27. decembra 2026.
