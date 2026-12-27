# Zábery z Brezovej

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

## Získanie snímok

Použi výstupný priečinok mimo `Game`. [Skript](../Game/tests/shots.gd) vyžaduje otvorené grafické zariadenie. Nečítajú sa používateľské pozície. Všetky snímky majú rozlíšenie 1920 × 1080.

```powershell
$shots = New-Item -ItemType Directory -Path dist/frames
$env:PRIEHRADA_OUT = $shots.FullName
godot --path Game --resolution 1920x1080 --single-window --fixed-fps 60 --disable-vsync --script res://tests/shots.gd -- shot00151 shot02456 shot06941 shot06991 shot11257 shot12100
ffmpeg -n -i dist/frames/shot00151.png -map_metadata -1 -c:v libwebp -quality 93 -compression_level 6 -frames:v 1 dist/frames/preview.webp
```

Číslo je poradový krok simulácie pri 60 Hz. Bez zoznamu záberov sa vyrenderuje širší výber. Pred zverejnením skontroluj obraz, titulky, všetky odkazy a metadáta. Na vytvorenie týchto snímok sa používa výstup grafického enginu bez pracovnej plochy alebo okien editora. Pri snímkach boli overené aj chýbajúce bloky EXIF a XMP.

## Ukážka z hrania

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
