# Distribuzioni

> **Avvertenza.** ElephantCoding è in sviluppo iniziale. Le build pubblicate
> sono sperimentali e vanno scaricate, installate e usate **a proprio rischio**:
> possono contenere errori, essere incomplete o perdere i dati salvati. Fai un
> backup dei profili prima di provarle e non usarle come unico strumento su un
> dispositivo di scuola. Vedi [Stato del progetto](../README.md#stato-del-progetto).

Le build di questa versione sono allegate alla
[release v0.3.0](https://github.com/MaestroLivio/ElephantCoding/releases/tag/v0.3.0).
Le [note della 0.3.0](releases/0.3.0.md) riportano le verifiche di questo rilascio.

Le build distributive si generano da macOS con:

```bash
./tools/dist/build_distributions.sh
```

Lo script richiede un checkout Git pulito ed esporta una copia temporanea del
commit. Gli artefatti finiscono in `dist/ElephantCoding-VERSIONE-COMMIT-TARGET/`
con un manifesto `build-provenance.json` e il file `SHA256SUMS.txt`. Le build
precedenti rimangono disponibili. Indicare i target desiderati dopo il comando;
senza argomenti si generano Linux, Windows e Web, più macOS su un Mac.

## Requisiti del sistema di build

- Godot **4.7.2** con i template di esportazione installati.
- **NSIS 3** (`makensis`) per l'installer Windows e il file `COPYING` della
  stessa versione (`EC_NSIS_COPYING`).
- macOS con `hdiutil`, `ditto`, `codesign` e `plutil` per ZIP e DMG macOS.
- Python 3.11 o successivo.
- Per l'APK Android (target esplicito): Android SDK, `aapt` e `apksigner`
  dei build-tools (`AAPT` e `APKSIGNER` per specificarne i percorsi) e chiave di
  debug di Godot in `~/Library/Application Support/Godot/keystores/debug.keystore`.

La variabile `GODOT_BIN` permette di indicare un binario Godot diverso da
`/Applications/Godot.app/Contents/MacOS/Godot`; `MAKENSIS` indica un `makensis`
diverso da quello nel `PATH`.

### makensis su macOS 14 o successivo

NSIS 3.13, compresa la bottiglia Homebrew, va in crash con `std::bad_alloc`
appena compila uno script con `Unicode true`: `iconv` interpreta l'encoding
`wchar_t` come UCS-2 mentre su macOS è UTF-32 (bug upstream
[#1333](https://sourceforge.net/p/nsis/bugs/1333)). La build si ferma con
`Abort trap: 6` durante la fase Windows. La patch
[nsis-macos-iconv.patch](../tools/dist/nsis-macos-iconv.patch) corregge la sorgente
ufficiale e il binario compilato si passa con `MAKENSIS`:

```bash
tar -xjf nsis-3.13-src.tar.bz2 && cd nsis-3.13-src
patch -p1 < ../ElephantCoding/tools/dist/nsis-macos-iconv.patch
python3 -m venv .venv && .venv/bin/pip install scons
.venv/bin/scons SKIPSTUBS=all SKIPPLUGINS=all SKIPUTILS=all SKIPMISC=all makensis

MAKENSIS="$PWD/build/urelease/makensis/makensis" \
EC_NSIS_COPYING="$PWD/COPYING" \
NSISDIR=/opt/homebrew/share/nsis \
../ElephantCoding/tools/dist/build_distributions.sh Windows
```

`NSISDIR` serve quando il binario appena compilato non trova `Stubs/` e
`Include/` nel percorso predefinito.

## Firma e notarizzazione (facoltative)

Senza credenziali gli artefatti funzionano, ma il sistema operativo li blocca
la prima volta che vengono aperti. Lo script firma e notarizza da solo quando
trova queste variabili:

| Variabile | Uso |
| --- | --- |
| `EC_MACOS_IDENTITY` | identità `Developer ID Application: Nome (TEAMID)` |
| `EC_NOTARY_PROFILE` | profilo keychain creato con `xcrun notarytool store-credentials` |
| `EC_WINDOWS_PFX` | certificato Authenticode `.pfx` (richiede `osslsigncode`) |
| `EC_WINDOWS_PASSWORD` | password del `.pfx` |

```bash
xcrun notarytool store-credentials EC-notary \
  --apple-id "tuo@id.apple" --team-id TEAMID --password "app-password"

EC_MACOS_IDENTITY="Developer ID Application: Nome (TEAMID)" \
EC_NOTARY_PROFILE=EC-notary \
./tools/dist/build_distributions.sh
```

Con le credenziali lo script firma app e DMG con `--options runtime`, invia
entrambi a `notarytool`, applica lo stapler, verifica il risultato con `spctl`
e scrive un `LEGGIMI.txt` nel DMG che invita al doppio clic. Senza credenziali
ripiega sulla firma ad-hoc e lo dichiara nell'output, perché in quel caso il
blocco di Gatekeeper resta.

## Artefatti

| Piattaforma | File | Note |
| --- | --- | --- |
| macOS | `ElephantCoding-0.3.0-macOS-universal.dmg` | Installer con app e collegamento ad Applicazioni |
| macOS | `ElephantCoding-0.3.0-macOS-universal.zip` | App portabile |
| Windows | `ElephantCoding-0.3.0-Windows-x86_64-Setup.exe` | Installer NSIS per utente, senza admin |
| Windows | `ElephantCoding-0.3.0-Windows-x86_64-portable.zip` | Eseguibile portabile |
| Linux | `ElephantCoding-0.3.0-Linux-x86_64.deb` | Pacchetto Debian/Ubuntu |
| Linux | `ElephantCoding-0.3.0-Linux-x86_64.tar.gz` | Archivio portabile con `install.sh` |
| Android | `ElephantCoding-0.3.0-Android-arm64-debug.apk` | Sideload, firmato con chiave di debug |
| Web | `ElephantCoding-0.3.0-Web.zip` | Sito statico, nessun server applicativo |
| Tutti | `SHA256SUMS.txt` | Checksum SHA-256 |

## Installazione

### macOS

Aprire il DMG, trascinare `ElephantCoding` in `Applicazioni` e avviarla.

Gatekeeper può bloccare gli artefatti non notarizzati. Per la distribuzione
su macOS usare una build firmata e notarizzata (vedi *Firma e notarizzazione*).

### Windows

Eseguire `ElephantCoding-0.3.0-Windows-x86_64-Setup.exe`. L'installer non
richiede privilegi di amministratore, installa in
`%LOCALAPPDATA%\Programs\ElephantCoding`, crea i collegamenti nel menu Start e
sul desktop e registra la voce di disinstallazione. In alternativa scompattare
lo ZIP portabile e avviare `ElephantCoding.exe`.

Senza firma Authenticode SmartScreen può bloccare il pacchetto. Per firmare
l’installer usare `EC_WINDOWS_PFX`.

### Linux

```bash
sudo dpkg -i ElephantCoding-0.3.0-Linux-x86_64.deb
# oppure, senza root:
tar -xzf ElephantCoding-0.3.0-Linux-x86_64.tar.gz
cd ElephantCoding && ./install.sh
```

Il pacchetto installa in `/opt/elephantcoding`, crea
`/usr/bin/elephantcoding`, la voce desktop e l'icona. L'archivio portabile
installa in `~/.local` (o `$PREFIX`) tramite `install.sh`.

### Android

L'APK è una build **debug** firmata con la chiave di debug di Godot, pensata
per il sideload su tablet e telefoni (Android 6+), non per Google Play:

```bash
adb install ElephantCoding-0.3.0-Android-arm64-debug.apk
```

Per pubblicare sullo store servono una chiave di release e un AAB firmato
dall'autore.

### Web

Scompattare lo ZIP in una cartella servita via HTTP/HTTPS. Non serve
SharedArrayBuffer né COOP/COEP: la build è single-thread. Aprire
`index.html`. Per provarla in locale:

```bash
python3 -m http.server 8000
```

La build include un service worker per l'uso senza connessione dopo il primo
avvio. Servila via HTTPS (HTTP va bene su `localhost`). Apri `index.html` con
la rete attiva e lascia completare la preparazione della cache anche dopo che
compare il menu. Poi prova a ricaricare la stessa pagina senza connessione.
Il browser può eliminare la cache: in quel caso serve
tornare online. I dati dei profili sono legati al sito e al profilo del
browser; il backup è un file JSON separato.

Per aggiornare, sostituisci insieme tutti i file dello ZIP sullo stesso
indirizzo. Dopo l'aggiornamento, chiudi tutte le schede del gioco e riaprilo
con la rete attiva. Non cancellare i dati del sito per forzare l'aggiornamento:
potresti perdere i profili locali.

Il sito GitHub Pages <https://maestrolivio.github.io/ElephantCoding/> parte dallo
ZIP `0.2.0` con una correzione al service worker generato: gli indirizzi di
cartella come `/ElephantCoding/` usano `index.html` dalla cache, così anche la
radice è utilizzabile senza rete. Lo ZIP 0.3.0 integra questa correzione:
anche l'URL della cartella può essere ricaricato offline dopo il primo avvio.

## Verifiche delle versioni precedenti

Su questa macchina (macOS, Godot 4.7.2), per la versione **0.2.0**:

- verifiche di contenuto e test verdi prima della build: 90 missioni e 9 mondi,
  dati sincronizzati, voce valida, `PASS: 410 FAIL: 0`, smoke UI, tastiera e
  profili con 0 errori;
- tutte le esportazioni completate senza errori e gli 8 artefatti più
  `SHA256SUMS.txt` e `build-provenance.json` rigenerati in `dist/` con la
  versione 0.2.0; nove checksum SHA-256 validi;
- coerenza di versione su tutti gli artefatti: `Info.plist` macOS 0.2.0,
  `versionCode 3` / `versionName 0.2.0` dell'APK, `Version: 0.2.0` nel
  control del `.deb`, stringa `0.2.0` nei PCK Linux e Web;
- app macOS firmata ad-hoc, verificata con `codesign --verify --deep --strict`
  e avviata da ZIP con la verifica interna; DMG verificato e montato in sola
  lettura (app, collegamento ad Applicazioni e avvisi);
- ZIP web servito in locale e aperto in Chromium: menu caricato, versione
  0.2.0, prima visita completata e ricarica offline riuscita da `index.html`
  con il server irraggiungibile grazie alla cache del service worker;
- installer Windows estratto con 7-Zip e confrontato con lo ZIP portatile e la
  licenza NSIS; non eseguito su Windows;
- pacchetto `.deb` controllato nella struttura (control, data, dipendenze);
  non installato su una macchina Linux;
- APK Android firmato e verificato con `apksigner`, package
  `org.elephantcoding.nilo`, `minSdk 24`; installato in emulatore API 35, menu
  completo in orizzontale e processo attivo dopo 60 s senza crash; nessun
  tablet fisico.

### Ricostruzione del 28 ottobre 2026

Gli artefatti della release v0.1.1 sono stati rigenerati dopo le correzioni di
camera, orientamento, tavolozza e colori della savana:

- build completata con `BUILD_EXIT=0` usando il `makensis` corretto (la
  bottiglia Homebrew andava in crash sul bug #1333);
- `shasum -a 256 -c SHA256SUMS.txt` verde su tutti e nove gli artefatti;
- DMG montato in sola lettura: app, collegamento ad Applicazioni e
  `LEGGIMI.txt` presenti, `codesign --verify --deep --strict` superato (firma
  ad-hoc), `Info.plist` 0.1.1, app avviata con `--headless --quit` e uscita 0;
- `.deb` con i membri `ar` corretti (`debian-binary`, `control.tar.gz`,
  `data.tar.gz` senza slash finale: prima `dpkg` non li riconosceva), control
  con `Version: 0.1.1`, binario `0755` in `/opt/elephantcoding`;
- installer Windows di 27 MB riconosciuto come archivio self-extracting NSIS;
- APK firmato con la chiave di debug (`apksigner verify`), package
  `org.elephantcoding.nilo`;
- `spctl` continua a rifiutare l'app perché la firma resta ad-hoc: serve un
  Developer ID per togliere l'avviso di Gatekeeper.

## Limiti noti

- Gli artefatti pubblicati in `v0.3.0` non sono notarizzati né firmati con un
  certificato commerciale. La pipeline di firma e notarizzazione usa le
  variabili `EC_*` indicate sopra.
- L'installer Windows e i pacchetti Linux non sono stati provati sui rispettivi
  sistemi operativi.
- L'APK Android è una build debug, non una build di produzione.
- L'uso offline del Web richiede di aprire `index.html`: la sola radice `/`
  può non essere servita dalla cache senza rete, per il comportamento del
  service worker generato da Godot.
- iOS non è incluso: richiede un certificato di firma e un provisioning
  profile Apple.
- Il voice pack resta vuoto per scelta; la voce di sistema e i sottotitoli
  coprono la narrazione.
