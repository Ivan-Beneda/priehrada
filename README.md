# Priehrada · Spillway

Pod hladinou Brezovej sa po rokoch ozval hmlový zvon. Poštárka Ema volá na dispečing. Pred sebou má dva člny, výťah však zvládne vytiahnuť iba jeden. V jednom je zvon, v druhom dávno nedoručené listy. Jeden z nich patrí dispečerke Nine.

V **Poslednej pošte** si vyber, čo vytiahneš z komory lodného výťahu. V **Novej hliadke** obnovíš po búrke čerpadlá a v **Nočnej smene** odprevadíš svetelnú bóju k majáku. Každú výpravu môžeš začať samostatne.

[Hrať v prehliadači](https://ivan-beneda.vezen.chatgpt.site/?p=priehrada) · [Stiahnuť verziu pre Windows x64](https://github.com/Ivan-Beneda/priehrada/releases/latest)

![Hliadka páli do odhaleného bubna nad plavebnou komorou](docs/mail-cover.webp)

**3D strieľačka pre jedného hráča** · Godot 4.7.2 · Windows x64 a web · po slovensky aj po anglicky

[Quick start in English / Návod pre Windows](docs/START.txt) · [Zostavenie a web](docs/BUILD.md) · [Prístroje a materiály 1.2](docs/CABINET.md) · [Technické poznámky](docs/DESIGN.md) · [Overenie](docs/TESTING.md) · [Záznam hry](docs/MEDIA.md)

## Posledná pošta · The Last Mailboat

V hlavnom menu vyber **Poslednú poštu**. Prestreľ zámok na modrých vrátach. Keď sa zdvihnú, nájdi naľavo [kotvu s čiernym stredom](docs/mail-winch.webp). Zamier na ňu a raz stlač **E**. Pri ďalšom stroji použi hák na strhnutie panciera. Päť svetiel pod teplomerom ukazuje, ako sa vracia lano.

![Prepínače pre listy a zvon na nástupišti výťahu](docs/mail-cargo.webp)

Pri výťahu ti ostalo jediné lano. Ľavým spínačom vyberieš poštové debny, za ktorými sa dá kryť. Pravým vytiahneš zvon. Jeho úder v pravidelných intervaloch zruší strely. Voľbu potvrď druhým stlačením toho istého spínača. Zmeniť ju môžeš až do odchodu.

Na troch [pohľadniciach](docs/mail-line.webp) spoznáš príbeh zatopenej obce. Nájdené správy sa dajú čítať v pauze.

[Trasa od skladu po horný breh](docs/MAIL.md) · [Dotykové ovládanie](docs/mail-touch.webp) · [English guide](docs/START.txt)

## Ako čítať prístroje

Na zadnej strane [indukčnej pušky](docs/preview.webp) je teplomer. Pred červeným poľom prestaň na chvíľu strieľať alebo odraz strelu späť. Veľký ciferník vľavo meria pancier, menší štít. Ak svieti dvojitá šípka, môžeš uhnúť. Na malých obrazovkách sú čísla na trojici samostatných ukazovateľov. Skóre, čas a zoznam pások nájdeš v pauze.

## Nočná smena · Night Watch

V [Suchom doku](docs/rele.webp) najprv odstav stroje. Po poslednom výstrele sa rozsvietia relé. Zasiahni číslo rozsvietené nad malou šípkou. Zelená fajka potvrdí správny zásah. Pomýlil si sa? Správne zásahy ostanú započítané.

| Voľba | Čo sa v hre zmení |
| --- | --- |
| Oblúk | Každý štvrtý zásah vyšle druhý výboj na blízky stroj. Ak je sám, dostane zásah navyše. |
| Ventil | Úhyb schladí pušku, zastaví blízke strely a na okamih vyradí stroje v tvojom dosahu. |
| Ľavý pult v tuneli | Stavidlá utíšia nárazy vody na ďalších troch pracoviskách. Meračov môže Nina zavolať cez záznamy z bójí. |
| Pravý pult v tuneli | Siréna varuje ľudí pri hrádzi. Na viadukte aj pod majákom musíš preskakovať vlny. |

[Lucerna](docs/lucerna.webp) značí bezpečnú trasu. Zostaň v jej kruhu a odstav stroje v ceste. Ak sa vzdiališ, počká. Na pracovisku [06B](docs/okruh.webp) podrž **E** pri vybranom pulte. Na dotykovej obrazovke stačí pri ňom chvíľu stáť. [Viadukt](docs/viadukt.webp) vedie k [Strážcovi](docs/strazca.webp). Vo chvíli, keď privolá sprievod, najprv odstráň menšie stroje.

Na rádio treba všetkých osem pások. Prečítaš si ich v pauze. O výsledku záchrany rozhodne tvoja voľba v tuneli aj to, či sa Nine podarí obnoviť spojenie. Hra rozlišuje štyri závery.

[English guide](docs/START.txt) · [Pravidlá, modely a overenie Nočnej smeny](docs/NIGHT.md)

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
| Hák alebo rozvádzač | E | X |
| Pauza | P alebo Esc | Start |
| Menu | Šípky, čísla 1 až 9, Home, End, Enter, Esc | Smerové tlačidlá, A, B |

Na dotykovej obrazovke ľavým palcom kráčaš a pravým mieriš. Ťahať môžeš aj priamo po tlačidle streľby alebo poľa. V Poslednej pošte aktivuješ navijak žltým hákom. Pri dennej hliadke stačí po vyradení strojov prísť k rozvádzaču. Koleso sa otočí automaticky. V prehliadači bez uzamknutia kurzora možno mieriť aj potiahnutím myšou so stlačeným tlačidlom.

**F1** otvorí návod. **M** stlmí zvuk. Na webe otvoríš textové menu klávesom **F2** alebo tlačidlom **Textové menu** v ľavom hornom rohu hlavnej ponuky a pauzy. **Tab** umožní opustiť hernú plochu. V nastaveniach sa dá zmeniť desať klávesov, citlivosť a smer pohľadu, zorné pole, veľkosť ukazovateľov aj tempo hry. Streľbu a odraz môžeš prepnúť na jedno stlačenie.

## Spustenie

- **Windows** — rozbaľ celý `Priehrada-Windows-1.3.0.zip` a spusti `Priehrada.exe`. Súbor `Priehrada.pck` nechaj vedľa neho. Zostava nemá digitálny podpis.
- **Lokálny web** — po [zostavení](docs/BUILD.md) spusti `node server.mjs` a otvor [slovenskú](http://127.0.0.1:4237/play/priehrada/?lang=sk) alebo [anglickú verziu](http://127.0.0.1:4237/play/priehrada/?lang=en).
- **Zdrojový projekt** — otvor `Game/project.godot` v štandardnom Godote 4.7.2 a stlač F5. Modely, písma a zvuky sú priamo v projekte. Blender ani FFmpeg na hranie netreba.

Každá výprava má vlastný kontrolný bod a rekord pre každú obťažnosť. Hra si na zariadení zapamätá nastavenia aj začiatok posledného pracoviska. Pri nočnej trase obnoví tiež výstroj, získané pásky a po odchode z tunela zvolený okruh. V Poslednej pošte sa vrátia pohľadnice z predchádzajúcich pracovísk a po odchode z výpravne aj zvolený náklad. Na webe vyžaduje pokračovanie rovnaký prehliadač a povolené ukladanie údajov stránky.

Pri začatí rovnakej kampane odznova si hra vypýta potvrdenie. Po dokončení sa príslušná pozícia uvoľní. Hra funguje bez účtu, neprenáša postup medzi zariadeniami a nezverejňuje výsledky.

Brezová je vymyslené miesto. [Zdroje modelov a zvuku](art/) a [licencie písiem](Game/notices/) sú súčasťou repozitára. Obidve zostavy obsahujú licenčné texty Godotu a použitých písiem v `THIRD-PARTY.txt`.

Pri vývoji, dokumentácii a testovaní pomáhal OpenAI Codex.
