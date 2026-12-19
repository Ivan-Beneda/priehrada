# Priehrada · Spillway

Búrka vyradila čerpadlá v Brezovej. Na druhom brehu čaká prievoz. Zober servisnú pušku, prejdi štyri časti vodného diela a spusti osem rozvádzačov.

[Hrať v prehliadači](https://ivan-beneda.vezen.chatgpt.site/?p=priehrada) · [Stiahnuť verziu pre Windows x64](https://github.com/Ivan-Beneda/priehrada/releases/latest)

![Streľba na žeriavovom dvore v Brezovej](docs/preview.webp)

**3D strieľačka pre jedného hráča** · Godot 4.7.2 · Windows x64 a web · po slovensky aj po anglicky

[Quick start in English / Návod pre Windows](docs/START.txt) · [Zostavenie a web](docs/BUILD.md) · [Technické poznámky](docs/DESIGN.md) · [Overenie](docs/TESTING.md) · [Záznam hry](docs/MEDIA.md)

## Prvá hliadka

Na začiatku sa môžeš rozhliadnuť. Stroje vyrazia až po prvom pohybe alebo použití výstroja. Skús strieľať krátkymi dávkami. Pred dopadom oranžovej strely sa k nej otoč a zapni pole. Odraz ju vráti k zdroju a schladí pušku.

Keď sa nad rozvádzačom rozsvieti koleso, pristúp k nemu, stlač **E** a zostaň pri ňom, kým sa nerozbehne čerpadlo. Pri každom z ôsmich pracovísk nájdeš žltú bóju so záznamom z prevádzky. Vráti časť panciera, dobije pole a pridá 320 bodov. Prievoz môže odplávať aj bez vyzbierania bójí.

| Miesto | Čo si všímať |
| --- | --- |
| [Žeriavový dvor](docs/preview.webp) | Betónové čerpadlá poskytujú kryt. Po aktivácii prvého rozvádzača sa zdvihne most. |
| [Strojovňa](docs/strojovna.webp) | Káble vedú k cievke. Štyri zásahy alebo vrátená strela odstavia dynamo. |
| [Vysoké lávky](docs/lavky.webp) | Rozvádzač je na hornej plošine. Bóju hľadaj pri vode. |
| [Prístav](docs/karusel.webp) | Tlakovú vlnu preskoč alebo použi úhyb. Keď sa Karusel prepojí so sprievodom, najprv zastav menšie stroje. |

## Ovládanie

| Úkon | Myš a klávesnica | Ovládač |
| --- | --- | --- |
| Pohyb a pohľad | WASD a myš alebo šípky | Ľavá a pravá páčka |
| Streľba a odraz | Ľavé a pravé tlačidlo alebo F a Q | RT a LT |
| Priblíženie | Stredné tlačidlo alebo Z | Y |
| Skok a úhyb | Medzerník a Shift | A a B |
| Rozvádzač | E | X |
| Pauza | P alebo Esc | Start |
| Menu | Šípky, Enter, Esc | Smerové tlačidlá, A, B |

Na dotykovej obrazovke ľavým palcom kráčaš a pravým mieriš. Ťahať môžeš aj priamo po tlačidle streľby alebo poľa. Po vyradení hliadky stačí prísť k rozvádzaču. Koleso sa otočí automaticky. V prehliadači bez uzamknutia kurzora možno mieriť aj potiahnutím myšou so stlačeným tlačidlom.

**F1** otvorí návod. **M** stlmí zvuk. Na webe máš cez **F2** aj textové menu. **Tab** umožní opustiť hernú plochu. V nastaveniach sa dá zmeniť desať klávesov, citlivosť a smer pohľadu, zorné pole, veľkosť ukazovateľov aj tempo hry. Streľbu a odraz môžeš prepnúť na jedno stlačenie.

## Spustenie

- **Windows** — rozbaľ celý `Priehrada-Windows-1.0.0.zip` a spusti `Priehrada.exe`. Súbor `Priehrada.pck` nechaj vedľa neho. Zostava nemá digitálny podpis.
- **Lokálny web** — po [zostavení](docs/BUILD.md) spusti `node server.mjs` a otvor [slovenskú](http://127.0.0.1:4237/play/priehrada/?lang=sk) alebo [anglickú verziu](http://127.0.0.1:4237/play/priehrada/?lang=en).
- **Zdrojový projekt** — otvor `Game/project.godot` v štandardnom Godote 4.7.2 a stlač F5. Modely, písma a zvuky sú priamo v projekte. Blender ani FFmpeg na hranie netreba.

Ukladá sa začiatok poslednej časti, nastavenia a najlepší výsledok pre každú obťažnosť. Nová kampaň s existujúcou pozíciou si vypýta potvrdenie. Po dokončení sa pozícia uvoľní. Hra funguje bez účtu, neprenáša postup medzi zariadeniami a nezverejňuje výsledky.

Brezová je vymyslené miesto. [Zdroje modelov a zvuku](art/) a [licencie písiem](Game/notices/) sú súčasťou repozitára. Obidve zostavy obsahujú licenčné texty Godotu a použitých písiem v `THIRD-PARTY.txt`.

Pri vývoji, dokumentácii a testovaní pomáhal OpenAI Codex.
