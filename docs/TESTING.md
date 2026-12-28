# Kontroly hry

## Verzia 1.3.0 · 28. decembra 2026

[Posledná pošta](MAIL.md) bola overená na počítači s Windows x64, Godotom 4.7.2 Standard a rendererom OpenGL Compatibility. WebAssembly a WebGL 2 bežali cez lokalizovaný vstup `/play/priehrada/` z lokálneho HTTP servera v bezokennom Microsoft Edge. Skúšky používali oddelené profily a syntetické uložené pozície.

### Rozbalená distribúcia Windows

| Režim | Rozlíšenie | Kroky | Stroje | Odrazy | Body |
| --- | ---: | ---: | ---: | ---: | ---: |
| Hliadka, SK | 1280 × 720 | 12 140 | 41 | 28 | 18 555 |
| Nočná smena, EN | 1280 × 720 | 12 944 | 52 | 19 | 22 600 |
| Listy, SK | 1600 × 900 | 5 433 | 8 | 0 | 8 234 |
| Zvon, EN | 780 × 360 | 5 399 | 8 | 1 | 7 694 |

[Kontrola vo vstupnom bode hry](../Game/main.gd) spustila na každej trase ponuku, hru a záver. Pilot zvolil pri pošte raz oba bočné bubny a raz odraz do oka. Zakaždým dorazil s tromi pohľadnicami. Každý priechod skončil s nulovým počítadlom pretečeného textu. Kroky zahŕňajú prechody aj plavbu, niektoré sa spracúvajú dávkovo. Čísla nevyjadrujú dĺžku hry človeka ani výkon grafickej karty.

Po [overení a rozbalení archívu](BUILD.md) poslúžia tieto príkazy. Každý priechod spustí samostatný proces. Testovací režim používa automatické vstupy a vypnutý zvuk.

```powershell
function Test-PriehradaPlayer([string]$Size, [string[]]$Flags) {
    $player = (Resolve-Path -LiteralPath 'dist/check/Priehrada/Priehrada.exe').Path
    $launch = @('--resolution',$Size,'--single-window','--audio-driver','Dummy','--fixed-fps','60','--disable-vsync','--') + $Flags
    $probe = Start-Process -FilePath $player -ArgumentList $launch -WindowStyle Hidden -Wait -PassThru
    if ($probe.ExitCode) { throw "Zlyhal priechod $Flags" }
}
Test-PriehradaPlayer '1280x720' @('--verify-patrol','--sk')
Test-PriehradaPlayer '1280x720' @('--verify-night','--en')
Test-PriehradaPlayer '1600x900' @('--verify-mail','--sk')
Test-PriehradaPlayer '780x360' @('--verify-mail','--bell','--return','--en')
```

[Kontrola ukladania](../Game/storage_probe.gd) používa výlučne testovacie mená `brezova-verification-1.json` a `brezova-verification-mail.json`. V izolovanom priečinku vytvoril export 1.2.0 pomocou `--verify-storage seed` dennú aj nočnú pozíciu. Kópia obsahovala štyri pásky, Ventil, sirénu, skúšobný rekord a zapnuté obmedzenie pohybu.

V 1.3.0 prešlo postupne päť štartov s prepínačom `--verify-storage` a argumentmi `read`, `mail-seed`, `mail-read`, `mail-finished` a opäť `read`. Postup so zvonom sa obnovil v P6. Po jeho dokončení ostal rekord pošty a uvoľnila sa len jej pozícia. Pôvodný testovací súbor mal pred skúškou aj po nej rovnaký odtlačok SHA-256 `804369fdf2a79e5031bcf2c9e5f463c536317eadf62a780593f22df6c8b7ddd4`.

### Pravidlá a rozloženie

Po [importe hry](BUILD.md) spusti z koreňa repozitára tieto príkazy.

```powershell
foreach ($name in 'mechanics','contract','watch_rules','models','post_contract','post_rules','night') {
    godot --headless --path Game --script "res://tests/$name.gd"
    if ($LASTEXITCODE) { throw "Zlyhala skúška $name" }
}
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/posta-panel).FullName
godot --path Game --single-window --fixed-fps 60 --resolution 390x810 --script res://tests/post_panel.gd -- touch large --en
```

| Skúška | Výsledok |
| --- | --- |
| [Nové pravidlá](../Game/tests/post_contract.gd) | 106 kontrol vrátane čakania pred prvým vstupom, krytov, chladiacej poistky, pohľadu pri presune, neplatnej pozície, opakovaného bodovania, úniku pred razníkom a tlačidla X. |
| [Celé výstupy](../Game/tests/post_rules.gd) | 12 úspešných priechodov. Tri náročnosti, oba náklady, vždy raz s tromi pohľadnicami cez bubny a raz bez nich s odrazom. V každom prebehla kontrola obnovenia ôsmich pozícií v pamäti. |
| Staršie pravidlá | Prešlo 5 kontrol pohybu, 47 kontrol hliadky, 71 nočných kontrol, 7 denných a 12 nočných trás. Päť pôvodných obrázkov z hliadky malo pri rovnakých vstupoch aj rozmere 1600 × 900 bajtovo zhodné PNG v 1.2.0 a 1.3.0. |
| [Modely](../Game/tests/models.gd) | Import všetkých 25 modelov bez chyby. Počet nových dielov sa zhoduje so scénou Blenderu. |
| [Panel pošty](../Game/tests/post_panel.gd) | Po 98 kontrol na 11 rozmeroch od 320 × 320 po 1600 × 900. Štart so všetkými tromi pozíciami, voľby 1 až 9, potvrdenie reštartu, návrat, prepínanie pohľadníc a poloha ovládacích prvkov. |
| [Ďalšie panely](../Game/tests/panel.gd) | Po 269 kontrol pri 390 × 810 EN a 780 × 360 SK. [Nočná smena](../Game/tests/afterhours.gd) prešla ďalšími 30 obrazovkami v SK pri 780 × 360. |

Samostatná skúška [vstupu cez menu pošty](../Game/tests/post_replay.gd) prešla od číselnej klávesy po záver. V SK pri 1600 × 900 poskytla 39 záberov. Ďalšie dva priechody pri 1920 × 1080 cez obe vetvy poskytli [snímky galérie](MEDIA.md).

### Web a médiá

Po [exporte](BUILD.md) použi Node.js 24 alebo novší, Playwright zo zámku závislostí a lokálny Edge.

```powershell
npm ci
npm test
npm run test:browser
npm run test:media
```

Po úprave textovej ponuky prešla úplná sada **26 z 26 skúšok** s oboma priečinkami videí. Nevynechala sa žiadna skúška.

- [Tri kontroly distribúcie](../tests/distribution.test.mjs) porovnali rozbalené dáta s exportom, načítali všetkých 13 statických súborov a preverili 26 snímok WebP vrátane metadát.
- [Osem skúšok ovládania](../tests/browser.mjs) a [skúška ovládacieho pultu](../tests/cabinet.mjs) využívajú klávesnicu, myš, textové menu F2 a emulované dotyky. Pošta prešla anglickým návodom, streľbou do zámku, pohľadnicami a potvrdením reštartu. V slovenčine test emulovaným dotykom vystrelil, zmenil smer pohľadu, zachytil kotvu a pristál v P2. Po otočení a obnovení stránky pokračoval na lávke.
- Dve z ôsmich skúšok používajú výhradne dotyk pri otvorení textovej ponuky v pauze. Pre každý jazyk sa overili hlavné menu a pauza na desiatich rozmeroch od 320 × 320 po 1280 × 720, vrátane 390 × 560 a 540 × 758. Spolu vzniklo 40 snímok. Kontrola porovnáva hranice viditeľného tlačidla s polohou textu konzoly, otvorí zoznam pohľadníc, prečíta prvé dve hlavičky a vráti sa do pauzy. Po poslednom rozmere pokračuje v hre s plnou výškou plátna.
- Nad rámec tejto sady sa v dennej hliadke pri 390 × 560 overil aj zásah priamo do kreslenej voľby. V menu malo plátno výšku 498 px pod pásom 62 px. Po dotyku na Novú hliadku a po oboch návratoch z pauzy malo plných 560 px. Druhý návrat prešiel cez textový archív bójí.
- [Šesť priechodov WebAssembly](../tests/patrol.mjs) zvolilo v prehliadači režim pilota doplnením argumentov pri štarte. Súbory Wasm a PCK ostali zhodné s distribúciou. Každá kampaň prešla v oboch jazykoch. Pri pošte viedla slovenská trasa s listami cez bubny pri 832 × 468 a anglická so zvonom cez odraz pri 390 × 810.
- [Osem načítaní na rovnakom pôvode](../tests/storage.mjs) preverilo tri pozície, rekordy, opätovné spustenie po dokončení aj odmietnutie poškodenej nočnej pozície pri zachovaní dennej.
- [Všetky štyri testy filmu pošty](../tests/post_media.mjs) prešli s oboma jazykmi a tromi zostrihmi. S pôvodnými mediálnymi súbormi prešli aj [denné](../tests/cabinet.mjs) a [nočné videá](../tests/night_media.mjs). Premenné `PRIEHRADA_MAIL_MEDIA` a `PRIEHRADA_MEDIA` ukazujú na priečinky s novými a staršími videami. Bez príslušnej premennej testy vynechajú iba dané súbory MP4.

Bola použitá emulácia dotyku a syntetické udalosti ovládača. Plné trasy viedol pilot. Fyzický telefón, hardvérový gamepad, uzamknutie myši vo viditeľnom prehliadači, výkon na slabších zariadeniach a zrozumiteľnosť pre nového hráča zostávajú na manuálne overenie. Záznam zvuku pochádza z Godot Movie Maker. Natívne skúšky rozbaleného archívu používali zvukový ovládač Dummy.

### Odtlačky vydania

- Nepodpísaný `Priehrada-Windows-1.3.0.zip` má 41 213 014 bajtov. SHA-256 je `264f358ae2289fc8871b9f8c5ac520f30c3f9ce863e3bcaa39f7119f2b03b907`.
- Webová distribúcia má 14 154 247 bajtov vrátane enginu. Oproti porovnávaciemu exportu 1.2.0 pribudlo 1 223 138 bajtov. `brezova.bin` má 3 272 900 bajtov.
- `engine.bin` má 10 055 895 bajtov. Obsah sa oproti 1.2.0 nezmenil. SHA-256 je `6cb844afc705b7dcd546c81d1e16e8415a0b492ba997db7ab76941d556feae81`.

## Staršie verzie

[Zostava 1.2.0](CABINET.md) pridáva testy voľby prepínačov, rozmerov ovládacích prvkov, meradla na puške a opakovania úseku po zásahu.

Výsledky z 27. decembra 2026 pre obe kampane, dva výstroje, rozdelenie napájania, závery, samostatné pokračovanie aj nové modely sú v [overení verzie 1.1.0](NIGHT.md). Nižšie je pôvodný protokol dennej hliadky.

## Verzia 1.0.0

Testované 19. decembra 2026 na Windows x64, Godot 4.7.2 Standard s rendererom OpenGL Compatibility. Príkazy spusti z koreňa po [importe projektu](BUILD.md). Pri opakovaní zachovaj čisté cieľové priečinky pre výstupy.

## Pravidlá hry

```powershell
godot --headless --path Game --script res://tests/mechanics.gd
godot --headless --path Game --script res://tests/models.gd
godot --headless --path Game --script res://tests/contract.gd
```

- [mechanics.gd](../Game/tests/mechanics.gd) prešiel všetkými piatimi kontrolami. Overuje pokoj pred prvým vstupom, trojicu zásahov, výšku výskoku aj správanie podržaného skoku.
- [models.gd](../Game/tests/models.gd) načítal osem modelov, spolu 34 dielov a 32 132 trojuholníkov. Každý diel mal jeden povrch a farby vrcholov.
- [contract.gd](../Game/tests/contract.gd) prešiel 47 kontrolami. Zahŕňa kolízie pri úhybe, výhľad cez turbíny, rozvádzače, prehrievanie, odraz, tlakové vlny, sprievod Karuselu, uloženie a opakovanie úseku, dva prsty naraz, páčky aj premapovanie klávesov.

### Sedem priechodov

[Pilot](../Game/pilot.gd) volí smer, pohľad a tlačidlá podľa aktuálnej situácie. [Skúška kampane](../Game/tests/voyage.gd) vykonáva všetky kroky až po úspech, porážku alebo limit 21 600 krokov. Všetkých sedem behov skončilo otvorením plavebnej dráhy po vyradení 41 strojov a zapnutí ôsmich rozvádzačov.

| Argumenty | Variant | Výsledok | Odrazy | Herný čas |
| --- | --- | ---: | ---: | ---: |
| `0` | Pokojná | 18 030 | 21 | 190,10 s |
| `1` | Bežná | 18 555 | 28 | 196,82 s |
| `2` | Búrka | 19 595 | 41 | 199,48 s |
| `1 direct` | Bežná, bez obchádzok k bójam | 15 995 | 28 | 142,78 s |
| `0 gun` | Pokojná, bez odrazov | 15 510 | 0 | 203,22 s |
| `1 precise` | Bežná, pomoc pri mierení vypnutá | 18 555 | 28 | 196,82 s |
| `2 direct` | Búrka, bez obchádzok k bójam | 17 035 | 41 | 144,97 s |

Tabuľka uvádza simulačný čas automatizovaného priechodu bez záverečnej animácie. Skutočná dĺžka hry závisí od zvoleného tempa a postupu hráča.

```powershell
foreach ($variant in '0','1','2','1 direct','0 gun','1 precise','2 direct') {
    $parts = $variant.Split(' ')
    godot --headless --path Game --script res://tests/voyage.gd -- @parts
    if ($LASTEXITCODE) { throw "Neprešla trasa $variant" }
}
```

## Rozloženie a natívny export

[Kontrola menu a záberov](../Game/tests/studio.gd) vykreslila po 27 snímok pri rozlíšeniach 1366 × 768, 390 × 810 a 780 × 360. Na každom rozmere skontrolovala orezanie textu a polohu aktívnych plôch. Prešlo 81 snímok. Mobilné rozmery simulujú dotykový vstup, anglické zobrazenie na šírku používalo väčšie meradlá.

```powershell
function Test-PriehradaLayout([string]$Size, [string[]]$Flags) {
    $target = New-Item -ItemType Directory -Path "dist/layout-$Size"
    $env:PRIEHRADA_OUT = $target.FullName
    godot --path Game --single-window --fixed-fps 60 --resolution $Size --script res://tests/studio.gd -- @Flags
    if ($LASTEXITCODE) { throw "Rozloženie $Size" }
}
Test-PriehradaLayout '1366x768' @()
Test-PriehradaLayout '390x810' @('touch','eco')
Test-PriehradaLayout '780x360' @('touch','--en','large','eco')
```

[Overenie exportu](../Game/main.gd) bolo spustené aj priamo z rozbalenej distribúcie. Oba jazyky prešli 12 140 krokov s výsledkom 18 555 bodov, 41 strojov, 8 rozvádzačov, 8 bójí a 28 odrazov. Hra v tomto režime nezapisuje uloženú pozíciu. Výpočet združí viac krokov na jednu snímku. Takáto kontrola overuje priechodnosť hry. Príkazy počítajú s [rozbalením do dist/check](BUILD.md).

```powershell
foreach ($lang in 'sk','en') {
    $probe = Start-Process -FilePath 'dist/check/Priehrada/Priehrada.exe' -WindowStyle Hidden -ArgumentList @('--audio-driver','Dummy','--fixed-fps','60','--','--verify-patrol',"--$lang") -Wait -PassThru
    if ($probe.ExitCode) { throw "Neúspešný priechod $lang" }
}
```

## Web

Po [zostavení webu](BUILD.md) priprav Node.js 24+ a lokálny Microsoft Edge. Závislosti vrátane Playwrightu sú uzamknuté v `package-lock.json`. Premennou `BROWSER_CHANNEL` môžeš vybrať iný nainštalovaný kanál založený na Chromiu.

```powershell
npm ci
npm test
node --test tests/browser.mjs
node --test tests/patrol.mjs
```

Prešli tri kontroly distribúcie, tri testy používateľského rozhrania a dva samostatné priechody webovej kampane. [Kontrola distribúcie](../tests/distribution.test.mjs) porovnáva rozbalené súbory bajt po bajte s exportom, načíta všetky statické zdroje a kontroluje formát snímok. [Testy Edge](../tests/browser.mjs) preverili tri cesty cez reálne webové rozhranie.

1. Angličtina, obmedzený pohyb, textové menu cez F2, premapovanie streľby na K, priblíženie, vyradenie prvého stroja, odraz, stlmenie, pauza, obnova stránky a odchod klávesom Tab.
2. Slovenská verzia v ráme, myš, ťahanie, pravé tlačidlo, zmena výšky cez `lab-height` a kontrola šírky po zmene rozmerov.
3. Dva dotyky pri pohybe a streľbe, prvý vyradený stroj, pauza, otočenie na šírku a návrat do hry.

[Samostatný test WebAssembly](../tests/patrol.mjs) spustí v izolovanej relácii prehliadača vstavaný režim `--verify-patrol`. Pri načítaní lokálneho prehrávača v pamäti doplní iba spúšťacie argumenty. Wasm aj PCK sú z overovanej zostavy. V slovenčine pri 640 × 384 a angličtine pri 390 × 810 prešiel pilot všetkými ôsmimi pracoviskami. V oboch prípadoch dosiahol 18 555 bodov, 41 strojov, 8 rozvádzačov, 8 bójí a 28 odrazov.

Prehliadač Edge v bezokennom režime odmietol uzamknutie kurzora. V tom prostredí sa preverilo náhradné mierenie ťahaním. Fyzický dotykový telefón, hardvérový gamepad a uzamknutie kurzora vo viditeľnom prehliadači zostávajú samostatnými manuálnymi kontrolami.
