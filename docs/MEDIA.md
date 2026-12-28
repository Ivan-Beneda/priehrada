# Zábery z Brezovej

## Posledná pošta · 28. decembra 2026

[Nová výprava](MAIL.md) má jednu obálku a jedenásť samostatných záberov. Všetky pochádzajú z hry. Záznam používa [pilota](../Game/post_pilot.gd), ktorý posiela pohyb, pohľad a stlačenia tlačidiel. Počas prestrihu postupuje rovnaká simulácia ďalej bez vykresľovania. Na začiatku ďalšieho záberu sa vyčistia dočasné častice.

| Vstup do hry | Krok pri 60 Hz | Snímka |
| --- | ---: | --- |
| SK · listy | 3 964 | [Odhalený bubon žeriava](mail-cover.webp) |
| SK · listy | 459 | [Zachytenie kotvy v poštovom sklade](mail-winch.webp) |
| SK · listy | 908 | [Nad oceľovou konštrukciou triediarne](mail-line.webp) |
| SK · listy | 1 100 | [Strážne stroje pri vysokej koľaji](mail-trolley.webp) |
| SK · listy | 1 928 | [Posledné lano pre listy alebo hmlový zvon](mail-cargo.webp) |
| EN · zvon | 2 214 | [Pravá vaňa lodného výťahu](mail-lift.webp) |
| EN · zvon | 3 458 | [Vlna pod čeľusťami žeriava](mail-wash.webp) |
| SK · listy | 3 822 | [Únik pred razníkom na protiľahlú lávku](mail-stamp.webp) |
| EN · zvon | 4 652 | [Odrazená strela mieri do oka](mail-return.webp) |
| EN · zvon | 5 160 | [Poštárka Ema so zachráneným zvonom](mail-ema.webp) |
| SK · listy | 5 310 | [Čln s listami na ceste k novej pošte](mail-boat.webp) |
| SK · Edge | Obnova P2 | [Dotykové ovládanie po návrate do triediarne](mail-touch.webp) |

[Záznam krokov](../Game/tests/post_replay.gd) v Godote poskytne 11 obrázkov s rozlíšením 1920 × 1080. Po [importe](BUILD.md) priprav dva nové priečinky.

```powershell
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/posta-sk).FullName
godot --path Game --resolution 1920x1080 --single-window --fixed-fps 60 --disable-vsync --script res://tests/post_replay.gd -- --sk 459 908 1100 1928 3822 3964 5310
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/posta-en).FullName
godot --path Game --resolution 1920x1080 --single-window --fixed-fps 60 --disable-vsync --script res://tests/post_replay.gd -- --en --bell --return 2214 3458 4652 5160
```

[Dotyková snímka](mail-touch.webp) je priamo z exportu WebGL 2 pri 960 × 540 v Edge. Po zasiahnutí zámku, potiahnutí pohľadu a použití háka sa stránka znova načítala. [Test](../tests/browser.mjs) uloží plátno po pokračovaní na druhom pracovisku. Na tento účel nastav pred spustením `PRIEHRADA_MAIL_STILLS` na nový priečinok. Zachová sa pôvodný rozmer. Ostatné snímky sú zmenšené bez výrezu na 1440 × 810, obálka na 1600 × 900. Pre WebP sa použil Sharp bez EXIF, XMP či vodoznakov.

### Osem záberov od skladu po horný breh

[Strih](../Game/tests/post_film.gd) používa tú istú cestu s listami. Prvý obraz každého záberu leží na snímkach 0, 217, 334, 467, 563, 697, 833 a 1023 pri 30 snímkach za sekundu. Pre film sú vypnuté iba rádiové titulky v hre. Cieľ, meradlá a pokyny zostávajú v obraze. Dve voliteľné titulkové stopy vysvetľujú dej aj zvuky.

```powershell
python -B tools/capture.py
godot --headless --path dist/capture-1920/Game --import --quit
$env:PRIEHRADA_OUT = (New-Item -ItemType Directory -Path dist/posta-film).FullName
$avi = Join-Path -Path $env:PRIEHRADA_OUT -ChildPath 'posta.avi'
godot --path dist/capture-1920/Game --resolution 1920x1080 --single-window --disable-vsync --fixed-fps 30 --max-fps 30 --write-movie $avi --script res://tests/post_film.gd -- --quiet
python -B tools/mail_reel.py $avi dist/posta-klipy --ffmpeg ffmpeg
```

[Pracovná kópia](../tools/capture.py) stačí jedna pre všetky videá tej istej verzie. [Kódovanie](../tools/mail_reel.py) vyberá 1 140 snímok z Movie Maker, vynechá koncové snímky čakajúce na zvukový výstup a overí úplné dekódovanie. Zvuk zachytáva priamo Godot. Pri prevode sa použil zisk 6,8 dB a krátky nábeh a doznenie. Po dekódovaní dosiahli najvyššie vzorky zvuku −3,2 dBFS vo Full HD a −3,4 dBFS v menšej verzii. Slučka začína v čase 28,7 s.

| Súbor | Formát | Dĺžka | Bajty |
| --- | --- | ---: | ---: |
| `priehrada-mail.mp4` | 1920 × 1080, 30 fps, AAC stereo | 38 s | 46 110 619 |
| `priehrada-mail-small.mp4` | 960 × 540, 30 fps, AAC stereo | 38 s | 4 439 177 |
| `priehrada-mail-loop.mp4` | 768 × 432, 24 fps, bez zvuku | 5 s | 398 532 |

[Slovenské](priehrada-mail-sk.vtt) a [anglické](priehrada-mail-en.vtt) titulky majú po dvanásť zhodne načasovaných úsekov. Poloha je mierne vľavo od stredu, aby text pri štandardnej veľkosti nezakrýval ručičku vpravo. [Test v Edge](../tests/post_media.mjs) číta oba jazyky a pri nastavenej premennej `PRIEHRADA_MAIL_MEDIA` overuje tri MP4 vrátane prehratia a presunu na každý úsek. Priečinok musí obsahovať videá s názvami z tabuľky.

```powershell
$env:PRIEHRADA_MAIL_MEDIA = (Resolve-Path -LiteralPath dist/posta-klipy).Path
node --test tests/post_media.mjs
```

## Hliadka a Nočná smena · 27. decembra 2026

27. decembra 2026 sa pri príprave [verzie 1.2.0](CABINET.md) znova vykreslili obe kampane. Nižšie je denná hliadka. [Nočná smena](NIGHT.md) má samostatný strih aj titulky.

Galéria je z PC verzie na Windows v Godote 4.7.2. Zábery zachytávajú hernú kameru a skutočné meradlá. [Skúšobný pilot](../Game/pilot.gd) dodáva vstupy, takže sa dá na nový záber prejsť rovnakou cestou. [Prehrávanie](../Game/tests/replay.gd) vyhodnotí aj kroky medzi strihmi. Pri preskoku vynecháva priebežné efekty a zvuk.

| Záber | Zdrojový súbor | Čo ukazuje |
| --- | --- | --- |
| [Úvod](title.webp) | `title.png` | Hlavnú budovu a voľbu hliadky |
| [Dvor](preview.webp) | `shot00151.png` | Strážne stroje pod žeriavom |
| [Strojovňa](strojovna.webp) | `shot02456.png` | Rozloženie turbín a cievku |
| [Lávky](lavky.webp) | `shot06941.png` | Rozvádzač na hornej lávke |
| [Rozvádzač](rozvadzac.webp) | `shot06991.png` | Servisné pracovisko |
| [Karusel](karusel.webp) | `shot11257.png` | Záverečný súboj v prístave |
| [Prievoz](prievoz.webp) | `shot12100.png` | Otvorenú plavebnú dráhu |

### Získanie snímok dennej hliadky

Použi výstupný priečinok mimo `Game`. [Skript](../Game/tests/shots.gd) vyžaduje otvorené grafické zariadenie. Nečítajú sa používateľské pozície. Všetky snímky majú rozlíšenie 1920 × 1080.

```powershell
$shots = New-Item -ItemType Directory -Path dist/frames
$env:PRIEHRADA_OUT = $shots.FullName
godot --path Game --resolution 1920x1080 --single-window --fixed-fps 60 --disable-vsync --script res://tests/shots.gd -- shot00151 shot02456 shot06941 shot06991 shot11257 shot12100
ffmpeg -n -i dist/frames/shot00151.png -map_metadata -1 -c:v libwebp -quality 93 -compression_level 6 -frames:v 1 dist/frames/preview.webp
```

Číslo je poradový krok simulácie pri 60 Hz. Bez zoznamu záberov sa vyrenderuje širší výber. Pred zverejnením skontroluj obraz, titulky, všetky odkazy a metadáta. Na vytvorenie týchto snímok sa používa výstup grafického enginu bez pracovnej plochy alebo okien editora. Pri snímkach boli overené aj chýbajúce bloky EXIF a XMP.

### Ukážka z hrania dennej hliadky

[Godot Movie Maker](https://docs.godotengine.org/en/stable/tutorials/animation/creating_movies.html) zapisuje obraz aj zvuk z bežiacej hry. [Príprava kópie](../tools/capture.py) nastaví výstupné rozlíšenie 1920 × 1080 iba pre záznam. [Strih](../Game/tests/film.gd) začína 45 snímkami hlavného menu. Nasledujú dvor, spustenie čerpadla, most, cievka, schody, prístav, Karusel, odraz a príchod lode. Na každú snímku pripadajú dva kroky simulácie.

```powershell
python -B tools/capture.py
godot --headless --path dist/capture-1920/Game --import --quit
$movie = New-Item -ItemType Directory -Path dist/movie
$env:PRIEHRADA_OUT = $movie.FullName
$avi = Join-Path -Path $movie.FullName -ChildPath 'film.avi'
godot --path dist/capture-1920/Game --single-window --disable-vsync --fixed-fps 30 --write-movie $avi --script res://tests/film.gd
python -B tools/reel.py $avi dist/clips --ffmpeg ffmpeg
```

[Prevod do MP4](../tools/reel.py) vyžaduje FFmpeg s libx264 a AAC. Vstupný AVI zostáva pracovným súborom. Voľný priečinok `dist/clips` dostane dve videá. Pri novom kódovaní sa veľkosť a kontrolný súčet môžu zmeniť.

| Súbor | Obraz | Zvuk | Dĺžka |
| --- | --- | --- | ---: |
| `priehrada.mp4` | 1600 × 900, H.264, 1 065 snímok | AAC stereo | 35,5 s |
| `priehrada-loop.mp4` | 1024 × 576, H.264, 222 snímok | Bez zvukovej stopy | 7,4 s |

K dlhšej ukážke patria [slovenské](priehrada-sk.vtt) a [anglické titulky](priehrada-en.vtt). Každá stopa má desať úsekov vrátane zvukových udalostí. Pri zmene strihu treba skontrolovať časovanie aj polohu voči meradlám. Všetky snímky oboch videí boli dekódované pomocou FFmpeg. Obe stopy titulkov boli načítané v Edge.

Ak sú vyexportované videá v tom istom adresári ako obrázky a titulky, dlhšiu ukážku možno vložiť takto.

```html
<video controls playsinline preload="metadata" poster="preview.webp" width="960">
  <source src="priehrada.mp4" type="video/mp4">
  <track kind="captions" src="priehrada-sk.vtt" srclang="sk" label="Slovenčina" default>
  <track kind="captions" src="priehrada-en.vtt" srclang="en" label="English">
</video>
```

Pri obmedzenom pohybe nechaj v galérii statický obrázok až do výslovného prehratia. Odkaz na príručku Movie Maker bol konzultovaný 19. decembra 2026.
