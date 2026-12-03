# Test e verifica

## Comandi

Tutti i comandi si eseguono dalla radice del repository.

```bash
# Controlli sui contenuti (Python, nessuna dipendenza)
python3 tools/validation/validate_content.py

# Coerenza tra data/ e godot/data/
python3 tools/content/sync_data.py --check

# Manifest e voice pack
python3 tools/audio/build_voice_pack.py --check

# Importazione e suite in un progetto temporaneo, con profili separati
python3 tools/validation/run_godot_tests.py

# Screenshot di tutte le schermate (richiede un display)
python3 tools/validation/run_godot_tests.py --resolution 1280x720 --screenshots build/screenshots
```

Su macOS impostare `GODOT_BIN=/Applications/Godot.app/Contents/MacOS/Godot`
se il binario non è nel `PATH`.

## Che cosa coprono i test

### `tests/test_runner.gd`

- Tokenizer e parser del DSL italiano: comandi, numeri, ripetizioni, condizioni,
  cicli, procedure, espressioni, errori di sintassi con riga.
- Simulatore: movimento, rotazioni, ostacoli, raccolte, attivazioni, foto,
  variabili, timer, tracce, goal, limiti anti-loop.
- Tutte le 90 missioni: caricamento, schema, test dichiarati nel JSON
  (`reference_succeeds`, `incomplete_fails`), determinismo.
- Determinismo: la stessa esecuzione produce gli stessi eventi.

Output atteso: `FAIL: 0`. Il conteggio dipende dalle fixture del catalogo.

### `tests/ui_smoke.gd`

- Costruzione di menu, mondi, hub, laboratorio, impostazioni, area insegnante,
  crediti.
- Presenza dello stage 3D nelle schermate che lo usano.
- Apertura di una missione, esecuzione di `P1-01`, `S1-01` e `P4-01`
  attraverso l'interfaccia.
- Modalità grafica: tessere dei comandi, scheda testo nascosta, pannello aiuti
  chiuso nei livelli elementari.
- Pannelli minimizzabili: la chiusura del programma allarga il `safe_rect` della
  telecamera e la riapertura lo ripristina.
- Serializzazione dei blocchi: cicli e rotazioni.
- Replay senza tentativi duplicati, campo testuale senza render 3D, stato
  mostrato all'evento corretto, ritorno alla scheda e riapertura di una bozza.

Output atteso: `UI SMOKE: 0 failures`.

### Tastiera e profili

`keyboard_editor_test.gd` naviga e modifica tessere con eventi di tastiera.
`profile_storage_test.gd` usa profili sintetici per export individuale,
import ripetuto, scrittura interrotta, recupero, rifiuto di schemi futuri e
cancellazione delle copie interne.

### Validazione Python

- 90 missioni e 9 mondi, id coerenti, nessun orfano o duplicato.
- Campi obbligatori, griglia, spawn, entità dentro la griglia, goal riconosciuti,
  test presenti, tre aiuti progressivi, colori `#rrggbb`.
- `sync_data.py --check` fallisce se `godot/data/` diverge da `data/`.
- `build_voice_pack.py --check` fallisce su licenze non ammesse, attribuzioni
  mancanti, hash errati o audio non dichiarati.

## Verifica manuale

I test automatici non sostituiscono una prova su un dispositivo reale. Prima di
una consegna verificare:

- [ ] Avvio a 1600×900, 1280×720 e su schermo 16:10; nessun testo tagliato.
- [ ] Touch: joystick, trascinamento della vista, pinch zoom, tap sui portali.
- [ ] Mouse e tastiera: `F5`/`F6`/`F7`, `1`/`2`/`3`, `Esc`, `F11`.
- [ ] Le tre viste 3D inquadrano il campo e Nilo.
- [ ] Una missione per ogni editor (`icons`, `beads`, `text`, `structured`,
      `coordinates`, `pseudocode`, `systems`, `data`).
- [ ] Successo, fallimento, errore di sintassi, aiuti, soluzione (se attiva).
- [ ] Contrasto rinforzato e animazioni ridotte.
- [ ] Voce disattivata, sottotitoli attivi; TTS di sistema disponibile o
      assente.
- [ ] Due profili: progressi separati, cambio profilo, eliminazione.
- [ ] Export JSON e import su un secondo avvio.
- [ ] PIN docente: attivazione, accesso, rimozione.
- [ ] Nessuna richiesta di rete durante l'uso.

## CI

`.github/workflows/ci.yml` esegue su push a `main` e pull request:

1. validazione dei contenuti;
2. controllo di sincronizzazione dei dati;
3. controllo del voice pack;
4. suite isolate con Godot 4.7.2 scaricato dal sito ufficiale e verificato con SHA-256.

L'avvio manuale del workflow costruisce anche il pacchetto Linux e avvia le
copie estratte del portabile e del DEB in modalità di verifica. La modalità
non apre né salva profili reali e controlla catalogo, licenze e una missione.

## Export

Per esportare servono i template di esportazione di Godot 4.7.2 installati
nell'editor. I preset sono in `godot/export_presets.cfg`: **Linux**, **macOS**
(universal), **Windows**, **Android** (arm64) e **Web** (single-thread, senza
SharedArrayBuffer). Il modo consigliato è lo script di distribuzione:

```bash
./tools/dist/build_distributions.sh
```

Lo script esporta in `build/`, crea DMG/ZIP macOS, installer NSIS e ZIP
Windows, `.deb` e `.tar.gz` Linux, APK Android e ZIP web, e scrive
`dist/SHA256SUMS.txt`. Vedi [`DISTRIBUTION.md`](DISTRIBUTION.md).

Export manuale (dalla radice del repository):

```bash
mkdir -p build/linux build/macos build/web
godot --headless --path godot --export-release "Linux" "$PWD/build/linux/ElephantCoding.x86_64"
godot --headless --path godot --export-release "macOS" "$PWD/build/macos/ElephantCoding.zip"
godot --headless --path godot --export-release "Windows" "$PWD/build/windows/ElephantCoding.exe"
godot --headless --path godot --export-debug "Android" "$PWD/build/android/ElephantCoding.apk"
godot --headless --path godot --export-release "Web" "$PWD/build/web/index.html"
```

Le build leggono i dati dal PCK con percorsi `res://data`: `MissionRepository`
prova prima `res://data`, poi le copie su disco usate in sviluppo. La build
macOS universal richiede `rendering/textures/vram_compression/import_etc2_astc=true`
in `project.godot`. `build/` è esclusa da git ed è fuori da `godot/`, così i
file esportati non vengono importati e impacchettati di nuovo.

Verificato su questa macchina: tutte le esportazioni completano; i PCK di
macOS, Windows, Linux e Web contengono 90 missioni e 9 mondi e li caricano se
aperti con `--main-pack` da una cartella esterna al repository; l'app macOS è
avviata da ZIP e DMG; la build web si avvia in Chromium; l'APK Android è
firmato e verificato con `apksigner`. L'installer Windows e i pacchetti Linux
non sono stati eseguiti sui rispettivi sistemi operativi.

Checklist per una build:

- [x] `data/missions` e `data/worlds` sono presenti in `godot/data/`
      (`sync_data.py --check`).
- [x] La build parte dalla scena `main.tscn` e carica le 90 missioni.
- [x] La cartella `assets/audio/voice/it/` è inclusa anche se vuota (o con il
      pack dichiarato).
- [x] `LICENSE`, `THIRD_PARTY_NOTICES.md` e `docs/ATTRIBUTION.md` sono inclusi
      nei pacchetti da `tools/dist/build_distributions.sh`.
- [x] Su web: build single-thread; non servono COOP/COEP per l'avvio.
- [x] Su Android: APK arm64 installabile via sideload; orientamento orizzontale
      e touch sono definiti nel progetto.
- [ ] Su iOS: asset catalog e firma configurati dall'utente (build non inclusa).

## Limiti noti

- I test headless non verificano il rendering: usare `screenshots.gd` e una
  prova manuale.
- Installer Windows e pacchetti Linux non sono stati provati sui rispettivi
  sistemi operativi.
- L'APK Android non è stato installato su un dispositivo fisico.
- iOS non è incluso: richiede certificato e provisioning profile Apple.
- Il voice pack è vuoto: la copertura è 0/462 per scelta.
