# Zostavenie Priehrady 1.3.0

Pre hranie v editore otvor [Game/project.godot](../Game/project.godot). Nasledujúci postup je pre **distribučné balíky**. Spúšťaj ho z koreňa čistej pracovnej kópie. Potrebuješ Godot Standard 4.7.2 s exportnými šablónami rovnakého vydania a Python 3.11 alebo novší. Príkazy predpokladajú prístup ku konzolovej verzii Godotu pod názvom `godot`.

## Export v PowerShelli

```powershell
New-Item -ItemType Directory -Path dist,dist-win,dist-web
godot --headless --path Game --import --quit
$env:PRIEHRADA_OUT = (Resolve-Path -LiteralPath 'dist').Path
godot --headless --path Game --script res://tests/notices.gd
godot --headless --path Game --export-release "Windows Desktop"
godot --headless --path Game --export-release Web
python -B tools/package.py both
```

Pri chybe zastav ďalšie kroky. [Skript licencií](../Game/tests/notices.gd) vyžaduje existujúci výstupný priečinok a odmietne prepísať `Godot.txt`. Pri opakovanom zostavení rovnakým enginom možno použiť jeho už overený výstup. Prepínač `--notices` prijíma aj cestu k inej kópii tohto súboru.

[Exportné profily](../Game/export_presets.cfg) vytvoria pracovné súbory v `dist-win` a `dist-web`. [Baliaci skript](../tools/package.py) akceptuje `windows`, `web` alebo `both`. Všetky hotové výstupy zapisuje do `dist`. Nepotrebuje sieťové pripojenie.

## Windows x64

V `dist/Priehrada-Windows-1.3.0.zip` sú štyri súbory. Spustiteľný program číta externý balík PCK, [krátky návod](START.txt) je v slovenčine aj angličtine a `THIRD-PARTY.txt` obsahuje licencie. Export vychádza z [postupu Godotu pre Windows](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_windows.html).

```powershell
$zip = 'dist/Priehrada-Windows-1.3.0.zip'
$expected = (Get-Content -Raw -LiteralPath "$zip.sha256").Split(' ')[0]
if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $expected) {
    throw 'Kontrolný súčet sa nezhoduje'
}
Expand-Archive -LiteralPath $zip -DestinationPath 'dist/check'
```

Súčet slúži na kontrolu konkrétneho balíka. Zostava je nepodpísaná. Nové exporty môžu mať odlišné časové značky aj súčty.

## Web

Použi **obsah `dist/www`**. Potrebuješ WebGL 2, WebAssembly a rozhranie [DecompressionStream](https://developer.mozilla.org/en-US/docs/Web/API/DecompressionStream). Jednovláknový export s rendererom Compatibility funguje bez špeciálnej izolácie stránky. Obmedzenia vysvetľuje [dokumentácia webového exportu](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html).

Dva najväčšie súbory sú už interne zabalené cez gzip. `engine.bin` obsahuje Wasm, `brezova.bin` obsahuje PCK. Prenášaj ich ako bežné binárne dáta. Neoznačuj ich vnútornú kompresiu ako HTTP `Content-Encoding`. [Prehrávač](../web/player.js) obnoví pôvodné bajty a poskytne enginu správny typ obsahu. Úprava v baliacom skripte cieli iba na načítanie týchto dvoch zdrojov. Ak sa rozhranie enginu zmení, skript skončí chybou.

Na lokálne overenie potrebuješ Node.js 24 alebo novší. `node server.mjs` obsluhuje zostavu na [127.0.0.1](http://127.0.0.1:4237/play/priehrada/?lang=sk). Závislosti z npm sú potrebné len na browserové testy. Statické nasadenie nepotrebuje serverovú aplikáciu.

### Vloženie do portfólia

Vlož hru pod rovnaký pôvod ako rodičovskú stránku. Jazyk sa vyberá cez `?lang=sk` alebo `?lang=en`. Pri načítaní má parameter prednosť pred uloženým výberom.

```html
<iframe id="priehrada" title="Priehrada – vodné dielo Brezová"
        src="/play/priehrada/?lang=sk" width="100%" height="720"
        allowfullscreen style="display:block;border:0"></iframe>
<script>
  const frame = document.getElementById('priehrada')
  addEventListener('message', event => {
    if (event.origin !== location.origin || event.source !== frame.contentWindow) return
    const data = event.data
    if (data?.kind !== 'lab-height' || !Number.isFinite(data.value)) return
    if (document.fullscreenElement === frame) return
    frame.height = String(Math.max(320, Math.min(1080, Math.ceil(data.value))))
  })
</script>
```

Pokiaľ hostiteľ používa `sandbox`, na uzamknutie kurzora potrebuje rám povolenie `allow-pointer-lock`. [Pointer Lock API](https://developer.mozilla.org/en-US/docs/Web/API/Pointer_Lock_API) môže vyžadovať priamu interakciu používateľa. Bez uzamknutia zostáva mierenie ťahaním, šípkami a dotykom. Úvodný panel podporuje opätovné spustenie po zlyhaní sťahovania alebo strate WebGL kontextu.

### Textové menu bez klávesnice

V hlavnej ponuke a v pauze je viditeľné tlačidlo **Textové menu**. Na bežnom telefóne má miesto nad konzolou alebo vedľa nej. Ak by na krátkom či štvorcovom displeji prekrývalo nadpis, [prehrávač](../web/player.js) zmeria jeho dolný okraj a [posunie plátno](../web/quay.css) pod tlačidlo. Výška vykresľovania sa skráti o rovnakú hodnotu, takže súradnice dotyku zostávajú v mierke. Pri návrate do hry sa plátno rozšíri na celý rám. Vo vloženom režime mimo celej obrazovky rodič dostane výšku vonkajšieho prvku `#stage`.

## Uložené údaje

[Posledná pošta](MAIL.md) vo verzii 1.3.0 používa vlastný súbor `user://brezova-posta-1.json`. [Kontrola údajov](../Game/post_save.gd) prijíma pozíciu s indexom 16 až 23 a tri rekordy. Obnovuje začiatok úseku vrátane voľby nákladu, získaných pohľadníc a počtu pokusov. Pri nečitateľnej kópii alebo neznámom formáte zablokuje zápis do tejto pozície, kým hra beží. Dá sa pokračovať v hraní bez ukladania. Netreba prevádzať ani premenovať staršie pozície.

[Zmeny prístrojov a obrazu vo verzii 1.2.0](CABINET.md) zachovali rovnaký formát pôvodných pozícií.

Od verzie 1.1.0 obsahuje miestny súbor [dve pozície a dve sady rekordov](../Game/settings.gd). Staršia denná pozícia aj nastavenia sa načítajú bez prevodu. Chybnú pozíciu hra vynechá, pokiaľ je samotný súbor stále čitateľný. Súbor nad 8 192 bajtov alebo poškodený JSON sa pri spustení nenačíta.

[Hra](../Game/settings.gd) zapisuje `user://brezova-1.json`. V systéme Windows ho Godot štandardne umiestni do `%APPDATA%\Godot\app_userdata\Priehrada` a na webe používa lokálny priestor prehliadača. [Dokumentácia dátových ciest](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html) popisuje rozdiely medzi platformami. Blokované úložisko, súkromné okno alebo vymazanie údajov webu môžu znemožniť pokračovanie po zatvorení stránky.

Pri preberaní novej verzie enginu skontroluj aj [licenčné pokyny Godotu](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html). Odkazy v dokumentácii boli konzultované 19. decembra 2026. Údaje o verzii sa vzťahujú na testované zostavy. Pri príprave 1.1.0 boli 27. decembra 2026 znovu skontrolované odkazy na export pre web a Windows a na dátové cesty.
