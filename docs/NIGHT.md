# Priehrada 1.1.0 · Nočná smena

27. decembra 2026 · Godot 4.7.2 Standard · OpenGL Compatibility · Windows x64 a web

[Slovenský a anglický návod](START.txt) · [Zostavenie](BUILD.md) · [Denná hliadka](DESIGN.md)

Pravidlá, namerané hodnoty a kontrolný súčet nižšie patria pôvodnej verzii 1.1.0. Odkazy na obrázky už zobrazujú [aktuálne prístroje a materiály 1.2.0](CABINET.md) z totožných okamihov hry.

## Ktoré rozhodnutie mení záver?

Pri prvých svetlách pod hrádzou ešte dispečing nevie, kto vysiela. V Suchom doku hráč spúšťa kontakty núdzovej siete. V tlakovom tuneli nájde Lucernu a dva pulty napájané jednou zálohou. Po výbere na pracovisku 06B si na viadukte všimne, čo jeho rozhodnutie urobilo s vodou. V závere je podľa priebehu vidieť aj posádku a čln.

<details>
<summary>Všetky štyri konce vrátane rozuzlenia príbehu</summary>

| Napájaný okruh | Menej ako osem pások | Všetkých osem pások |
| --- | --- | --- |
| Stavidlá | **Voda klesá**. Meračov nájde ráno ďalšia hliadka. | **Čistý tón**. Nina obnoví vysielanie a dostane posádku na prievoz. |
| Siréna | **Siréna**. Posádka sa zachráni, dielenský čln odnesie voda. | **Prvé svetlo**. Merači dostanú správu včas a privedú aj čln. |

</details>

## Ako spolupracujú pravidlá

- [Patrol](../Game/patrol.gd) pridáva osem pracovísk 05A až 08B. Neúspech obnoví skóre, inventár pások aj zostavu strojov z okamihu príchodu. Opakovanie úseku 06B dovolí rozhodnúť znova. Po odchode výťahom je výber súčasťou ďalšej trasy.
- [Watch](../Game/watch.gd) riadi Lucernu, relé a rozdelenie výkonu. Lucerna letí po vlastnej trase. Ak sa operátor vzdiali na viac ako 4,65 m alebo je pred ňou hliadka, čaká. Dĺžka prejdeného úseku zostáva zachovaná.
- Každá séria relé má iné poradie. Vo verzii 1.1.0 hráč sledoval číslo, podčiarknutie aj prerušovaný prstenec. V 1.2.0 sa hľadané číslo rozsvieti nad šípkou, potvrdené kontakty nesú značku začiarknutia. Nesprávny kontakt nezruší predošlé zásahy. Zámerom je ponechať riešenie čitateľné aj pri obmedzenom vnímaní farieb. Pozri [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/ensure-no-essential-information-is-conveyed-by-a-fixed-colour-alone/).
- [Výstroj](../Game/pulse.gd) používa rovnaké ovládanie ako denná hliadka. Oblúk pri štvrtom zásahu vyhľadá najbližší voľný cieľ do 11,5 m. Ventil pri úhybe schladí pušku o 43 jednotiek a odstráni strely vrátane označených náloží v okruhu 4,92 m. Tlakovú vlnu treba ďalej preskočiť alebo prekonať úhybom.
- [Stroje](../Game/machine.gd) hlásia blížiaci sa útok. Ihla opravuje poškodené jednotky viditeľné do 14 m. Volavka vyznačí kruh na zemi. Strážca strieda rozptyl striel, nálože a tlakovú vlnu. Po každej z prvých dvoch tretín privolá dvojicu pomocníkov.
- [Zoznam pások](../Game/desk.gd) sa otvára v pauze a po závere. Nezískané pásky ukážu svoju polohu. Voľby fungujú aj cez textové menu webovej zostavy, kláves F2.
- [Kontrolné body](../Game/settings.gd) používajú samostatné hodnoty pre obe kampane v lokálnom súbore `user://brezova-1.json`. Každá má vlastné rekordy pre tri obťažnosti. Ukladá sa začiatok pracoviska vrátane pások, vybavenia a po dosiahnutí viaduktu aj okruhu. Pred načítaním sa preverí verzia nočnej pozície, hranice čísel, úsek, okruh a súlad počítadiel s maskou pások. [Obmedzenia ukladania](BUILD.md).

## Obraz a modely

[Blender 5.3.1](../art/nightshift.py) vyrobil šesť zostáv s 30 dielmi a 19 928 trojuholníkmi. [Knižnica scény](../art/NocnaSmena.blend) zachováva osi otáčania rotorov, clony, zváracích čeľustí a ruky merača. [Animácie](../Game/rig.gd) nadväzujú na jednotlivé diely exportu. Na hranie stačí Godot s pripravenými GLB podľa [dokumentácie importu 3D modelov](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/available_formats.html).

```powershell
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python art/nightshift.py -- dist/modely-noc
```

Použi nový výstupný priečinok. Skript overí počet dielov, prítomnosť normál a farieb, veľkosť GLB a absenciu externých vyrovnávacích súborov.

[Štyri stavby](../Game/afterdark.gd) odlišuje silueta, poloha návestidiel a farba oblohy. [Mokrá dlažba](../Game/shaders/concrete.gdshader) počíta škáry aj odrazy pod bočnými lampami. Po vypnutí detailov sa vypnú dynamické tiene a lokálne svetlo Lucerny. Obmedzenie pohybu vypne aj dážď. Hra používa existujúcu zvukovú výbavu priehrady.

## Overenie z 27. decembra 2026

Príkazy pre Godot spusti po [importe](BUILD.md). Kompletné skúšky aktivujú simuláciu vstupmi pilota. Nemenia zdravie, mieridlo ani výsledok. Menšie testy vytvárajú priamo konkrétne situácie a skúšajú aj chybné vstupy.

```powershell
foreach ($test in 'mechanics','contract','models','watch_rules','night') {
    godot --headless --path Game --script "res://tests/$test.gd"
    if ($LASTEXITCODE) { throw "Zlyhal test $test" }
}
```

| Skúška | Pozorovaný výsledok |
| --- | --- |
| [Pravidlá](../Game/tests/watch_rules.gd) | 71 kontrol vrátane chybného kontaktu, prerušenia presunu, účinkov oboch výstrojí, štyroch koncov a obnovy kontrolného bodu. |
| [Nočná trasa](../Game/tests/night.gd) | 12 úspešných priechodov a 96 obnovení kontrolného bodu. Tri náročnosti, oba výstroje, oba okruhy. Oblúk išiel so zberom, Ventil priamo. Pri náročnosti Búrka bola vypnutá pomoc pri mierení. |
| [Pôvodné testy](../Game/tests/contract.gd) | 47 kontrol a päť ďalších kontrol pohybu a boja v [mechanics.gd](../Game/tests/mechanics.gd). |
| [Modely](../Game/tests/models.gd) | Celá hra obsahuje 14 pohyblivých zostáv a 52 060 trojuholníkov v nich. |
| [Nočné rozloženie](../Game/tests/afterhours.gd) | 144 snímok pri 1920 × 1080, po 30 snímok pri 390 × 844 aj 812 × 375. Bez prekročenia plochy textu a ovládacích prvkov. |
| Windows x64, oba jazyky | `--verify-patrol` prešiel 41 strojov a získal 18 555 bodov. `--verify-night` prešiel 52 strojov, 8 rozvádzačov, 8 bójí a získal 22 600 bodov. |
| [Obnova po reštarte](../tests/storage.mjs) | Štyri spustenia na každej platforme. Zápis denného i nočného postupu, prečítanie oboch a rekordu, úmyselne neplatný okruh na viadukte a opätovné spustenie. Poškodená pozícia sa odmietla, denná pozícia aj nočný rekord zostali. |
| [WebAssembly](../tests/patrol.mjs) | Štyri úspešné priechody v Edge. Denná hliadka v SK 640 × 384 a EN 390 × 810. Nočná smena v EN 720 × 414 a SK 390 × 810. |

Mobilné rozmery a viacdotykové vstupy boli simulované. Automatizovaný priechod neslúži na meranie snímkovej frekvencie ani dĺžky hry pre človeka. Podpis Windows zostavy, fyzický telefón ani fyzický ovládač neboli súčasťou týchto skúšok.

```powershell
node --test tests/distribution.test.mjs tests/browser.mjs tests/patrol.mjs tests/storage.mjs tests/night_media.mjs
```

Pri kontrole uloženia používa [testovacia vetva](../Game/storage_probe.gd) výlučne `user://brezova-verification-1.json`. Tento test končí hneď po načítaní. Ovládač `Dummy` predíde ukončeniu zvukového kontextu ešte počas načítania webového modulu. Bežné hranie sa spúšťa so zvukom.

```powershell
foreach ($stage in "seed","read","damage","fallback") {
    $run = Start-Process -FilePath '.\Priehrada.exe' -ArgumentList @('--audio-driver','Dummy','--','--verify-storage',$stage) -PassThru -Wait -WindowStyle Hidden
    if ($run.ExitCode) { throw "Uloženie zlyhalo ($stage)" }
}
```

Skontrolovaný archív Windows v1.1.0 má 39 964 317 bajtov. Odtlačok SHA-256 je `73d2818a3c8b811c695a70ebf2d9d731dc9ddc25c5c974aa66e5c54906bf2c04`.

## Zábery a ukážka

Všetky snímky sú zo skutočnej kamery pri bežiacej hre. Zdroje vznikli s argumentmi `siren extended`. [Scenár](../Game/tests/afterhours.gd) overuje výstupnú veľkosť a neprijíma hotové súbory na prepis.

| Miesto | PNG z hry | Motív |
| --- | --- | --- |
| [05A](rele.webp) | `08-7-1-447.png` | Prvý kontakt, ďalšie číslo na paneli |
| [06A](lucerna.webp) | `10-0-0-2833.png` | Lucerna pod svietidlami |
| [06B](okruh.webp) | `11-8-1-5012.png` | Pult sirény |
| [07A](viadukt.webp) | `12-0-0-5576.png` | Prechod pod závesnými lanami |
| [08A](majak.webp) | `14-0-0-8889.png` | Striedanie služby pri majáku |
| [08B](strazca.webp) | `15-0-0-11033.png` | Strážca v prvom kole |
| [Návrat](navrat.webp) | `15-4-0-12883.png` | Prievoz s posádkou |

```powershell
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/noc-galeria).FullName
godot --path Game --single-window --fixed-fps 60 --resolution 1920x1080 --script res://tests/afterhours.gd -- siren extended
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/noc-film).FullName
godot --path Game --single-window --fixed-fps 60 --resolution 1600x900 --script res://tests/nightfilm.gd
ffmpeg -n -framerate 30 -start_number 0 -i "dist/noc-film/night%04d.png" -frames:v 897 -map_metadata -1 -an -vf "format=yuv420p" -c:v libx264 -crf 20 -movflags +faststart dist/priehrada-night.mp4
ffmpeg -n -framerate 30 -start_number 534 -i "dist/noc-film/night%04d.png" -frames:v 225 -map_metadata -1 -an -vf "scale=1024:576,format=yuv420p" -c:v libx264 -crf 22 -movflags +faststart dist/priehrada-night-loop.mp4
$env:PRIEHRADA_MEDIA = (Resolve-Path -LiteralPath 'dist').Path
node --test tests/night_media.mjs
```

[Záznam](../Game/tests/nightfilm.gd) strieda sedem úsekov. Dve simulačné snímky tvoria jednu snímku MP4. Dlhý klip má 29,9 s, slučka súboja 7,5 s. Oba sú bez zvuku. FFmpeg dekódoval všetkých 897 a 225 snímok. Edge načítal [slovenské](priehrada-night-sk.vtt) aj [anglické](priehrada-night-en.vtt) titulky, prečítal rozmery a dĺžky a preskočil na čas v oboch videách. Videá sú samostatné výstupy mimo zdrojového stromu.

Odkazy na pravidlá prístupnosti a dokumentáciu Godotu v tejto poznámke boli skontrolované 27. decembra 2026.
