# Kontroly hry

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
npm run test:browser
node --test tests/patrol.mjs
```

Prešli tri kontroly distribúcie, tri testy používateľského rozhrania a dva samostatné priechody webovej kampane. [Kontrola distribúcie](../tests/distribution.test.mjs) porovnáva rozbalené súbory bajt po bajte s exportom, načíta všetky statické zdroje a kontroluje formát snímok. [Testy Edge](../tests/browser.mjs) preverili tri cesty cez reálne webové rozhranie.

1. Angličtina, obmedzený pohyb, textové menu cez F2, premapovanie streľby na K, priblíženie, vyradenie prvého stroja, odraz, stlmenie, pauza, obnova stránky a odchod klávesom Tab.
2. Slovenská verzia v ráme, myš, ťahanie, pravé tlačidlo, zmena výšky cez `lab-height` a kontrola šírky po zmene rozmerov.
3. Dva dotyky pri pohybe a streľbe, prvý vyradený stroj, pauza, otočenie na šírku a návrat do hry.

[Samostatný test WebAssembly](../tests/patrol.mjs) spustí v izolovanej relácii prehliadača vstavaný režim `--verify-patrol`. Pri načítaní lokálneho prehrávača v pamäti doplní iba spúšťacie argumenty. Wasm aj PCK sú z overovanej zostavy. V slovenčine pri 640 × 384 a angličtine pri 390 × 810 prešiel pilot všetkými ôsmimi pracoviskami. V oboch prípadoch dosiahol 18 555 bodov, 41 strojov, 8 rozvádzačov, 8 bójí a 28 odrazov.

Prehliadač Edge v bezokennom režime odmietol uzamknutie kurzora. V tom prostredí sa preverilo náhradné mierenie ťahaním. Fyzický dotykový telefón, hardvérový gamepad a uzamknutie kurzora vo viditeľnom prehliadači zostávajú samostatnými manuálnymi kontrolami.
