# Ako funguje vodné dielo

Na tieto pravidlá nadväzuje [Nočná smena](NIGHT.md) s rozdelením napájania, sprievodom a šiestimi novými modelmi. [Posledná pošta](MAIL.md) vo verzii 1.3.0 má vlastnú lodnú komoru, navijak a súboj so žeriavom. Táto stránka opisuje pôvodnú dennú hliadku.

![Lávky nad kanálom a terče na hornej plošine](lavky.webp)

## Čitateľnosť priestoru

Každá oblasť má dve pracoviská. Na prvom rozvádzači sa hráč naučí miestne pravidlo, na druhom sa mení smer pohybu, kryt alebo zostava strojov. Na dvore sa dá prvá Vážka trafiť rovno zo štartu. V strojovni káble vedú k dynamu, ktoré chráni hliadky. Na lávkach treba hľadať výšku a prístupové schody. Na móle sa ešte pred Karuselom objaví tlaková vlna. Hráč si tak môže vyskúšať jej načasovanie mimo záverečného súboja.

[Geometria priechodov](../Game/dock.gd) určuje povrch aj dohľad cez kryty. [Čerpadlá a lávky](../Game/works.gd) a [prístav](../Game/berth.gd) používajú tieto rozmery pri kreslení. Statické diely sa v [batch.gd](../Game/batch.gd) spájajú do geometrie. Osvetlenie, obzor, voda a prechod kamery k prievozu sa pripravujú cez [river.gd](../Game/river.gd). Žltá označuje výbavu a pracoviská. Oranžové strely majú čitateľnú dráhu a zvuk, tlaková vlna sa kreslí ako kruh na zemi.

## Jeden priebeh simulácie

[main.gd](../Game/main.gd) zbiera vstupy a v intervaloch 1/60 s volá [patrol.gd](../Game/patrol.gd). Ovládanie aj skúšobný pilot posielajú rovnaký smer pohybu, zmenu pohľadu a stlačené akcie. Nižšie tempo hry mení počet krokov simulácie za sekundu. Dĺžka kroku zostáva rovnaká. Vykreslenie, efekty a zvuk čítajú stav a udalosti.

- [Pohyb](../Game/stride.gd) obmedzuje rýchlosť aj pri diagonálnom behu. Vzduch má slabšiu akceleráciu než podlaha. Skok si pamätá vstup 148 ms pred dopadom a toleruje 109 ms po opustení hrany. Úhyb trvá približne 0,19 s a obnoví sa po 1,27 s.
- [Puška a pole](../Game/pulse.gd) zdieľajú okamih stlačenia. Pri súčasnom vstupe má prednosť aktívne pole. Desať výstrelov bez chladenia spustí tepelnú poistku. Strela stroja môže naraziť do krytu na ceste k hráčovi aj späť. Zásah poľa počas prvých 0,45 s pridá 80 bodov, neskôr 45. Tlakovú vlnu pole neodrazí.
- [Stroje](../Game/machine.gd) majú rôzne časy mierenia a útoku. Vážka mení pozíciu, Raja vykonáva nálet, Rak používa kryty a Karusel privoláva sprievod. V strojovni sa dá ochrana prerušiť aj vráteným výstrelom.
- Hráč musí zostať v dosahu rozvádzača 1,28 s. Po prvom sa za 2,32 s zdvihne most. Na začiatku každého pracoviska sa vytvorí snímka bodov a štatistík. Opakovanie ich obnoví, takže opätovný zber tej istej bóje nezvyšuje výsledok.

## Modely a mechanika

V [Brezova.blend](../art/Brezova.blend) sú pohyblivé diely s vlastnými osami. [foundry.py](../art/foundry.py) ich vytvára v metroch a exportuje do ôsmich [GLB súborov](../Game/models/). Po importe do Godotu obsahujú 34 častí s farbami vrcholov a 32 132 trojuholníkov. Tento súčet zahŕňa po jednom kuse každého modelu a vynecháva prostredie. Geometria po triangulácii sa preto kontroluje aj [priamo v engine](../Game/tests/models.gd). Pozri [prehľad formátu glTF v dokumentácii Blenderu](https://docs.blender.org/manual/en/2.80/addons/io_scene_gltf2.html?highlight=alpha).

[Pohyblivé súčiastky](../Game/rig.gd) sa otáčajú okolo osí modelu. Ručička na puške reaguje na teplo, lamely na odraz a chladenie. Predstavec rozvádzača reaguje na postup opravy. Rozmery pušky v zábere závisia od pomeru strán. [Efekty zásahov](../Game/flux.gd) sú oddelené od výpočtu poškodenia.

## Rozhranie a vstup

[Poľné prístroje vo verzii 1.2.0](CABINET.md) používajú spoločné prvky s ozubenými prstencami a kontrolkami strojovne.

Typografia vychádza zo štítkov strojovne. [Saira Condensed](https://fontsource.org/fonts/saira-condensed) v rezoch 600 a 900 má miesto na dlhšie slovenské hlásenia. [IBM Plex Mono](https://fontsource.org/fonts/ibm-plex-mono) 600 udrží zarovnanie čísel na meradlách. Lokálne súbory WOFF2 obsahujú latinku aj rozšírenú latinku. [Licenčné texty](../Game/notices/) patria k obom rodinám.

[Ovládanie](../Game/helm.gd) používa pri myši [screen_relative](https://docs.godotengine.org/en/stable/classes/class_inputeventmousemotion.html). Pri [dotykoch](https://docs.godotengine.org/en/stable/classes/class_inputeventscreendrag.html) si pre každý prst pamätá počiatočnú úlohu a poslednú polohu. Pohyb prsta na páčke tým neposunie zameriavač druhého prsta. Krátke stlačenie medzi dvoma fyzikálnymi krokmi sa spracuje aj po uvoľnení.

Pri návrhu nastavení boli podkladom [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/) a [XAG 103](https://learn.microsoft.com/en-us/xbox/accessibility/xbox-accessibility-guidelines/103). Hráč môže zvoliť tempo 60 až 100 %, zorné pole 54 až 84°, obmedzený pohyb výstroja, väčšie meradlá, vyšší kontrast, automatické spustenie opravy a vypnutie pomoci pri mierení. Web rešpektuje `prefers-reduced-motion`. Textové menu cez F2 ponúka HTML tlačidlá. Hlásenia sú dostupné aj cez `aria-live`. Priestorový boj naďalej vyžaduje zrak. Samostatný test s čítačkou obrazovky neprebehol.

## Zvuková dielňa

[workshop.py](../art/workshop.py) syntetizuje 28 krátkych efektov pri 24 kHz. Pre zvuk vody vytvára šestnásťsekundovú slučku. Hudba v dórskom móde od D má 64 dôb pri 108 BPM. [Zvukový systém](../Game/sound.gd) vyhradzuje 20 hlasov na efekty. Smer vzhľadom na kameru určuje stereo polohu a vzdialenosť ovplyvňuje hlasitosť. Hudba a voda majú samostatné kanály, takže ich súčasné zásahy neprerušia.

### Obnovenie podkladov

Tieto voliteľné príkazy spusti v koreňovom priečinku s novými cieľovými adresármi, cez Blender 5.3.1 v oddelenom procese a FFmpeg s knižnicou libvorbis.

```powershell
blender --background --factory-startup --disable-autoexec --python-exit-code 1 --python art/foundry.py -- dist/model-check
python -B art/workshop.py dist/sound-check --ffmpeg ffmpeg
```

Súbory `water.wav` a `reservoir.wav` slúžia len na prevod do Ogg Vorbis. V [hernom priečinku](../Game/sound/) sú ich skomprimované verzie. Pri výmene modelov zachovaj mená dielov, osi otáčania a farby vrcholov. Potom zopakuj [testy](TESTING.md). Odkazy v poznámkach boli konzultované 19. decembra 2026.
