# Stato iniziale — ElephantCoding 0.1.1

| Oggetto | Riscontro |
|---|---|
| Prodotto | Gioco 3D italiano e offline: Nilo esegue sequenze costruite con pittogrammi, perle o testo. Nove mondi, 90 missioni, laboratorio libero, area docente, impostazioni, crediti e profili locali. |
| Destinatari dichiarati | 4–14 anni; infanzia, primaria e secondaria di primo grado. Aula, lavoro individuale o a coppie, LIM e attività a casa sono contesti plausibili o descritti nella guida; efficacia e adeguatezza su campo da verificare. |
| Fonti locali | Codice GDScript, `data/`, `godot/data/`, script Python e packaging, `.github/workflows/ci.yml`, `godot/export_presets.cfg`, documentazione e cronologia. `docs/DIAGNOSTIC_REPORT.md` era già presente e non tracciato: considerato come pista, non come prova. |
| Riferimento | HEAD `d19b1db9626c60c35f385eb050f305f850dd0290`; ultima release `v0.1.1`, tag `cf24f667467eb24071f5b07c50640413f9762ac9`. Le prove visuali rappresentano la copia di lavoro, che includeva modifiche preesistenti. |
| Differenze locali | 145 file con variazioni di contenuto rispetto a HEAD prima del piano, inclusi generatore/catalogo, missioni canoniche/copiate, editor e test. Molti altri cambi di modalità e file AppleDouble. Nessuna bonifica o integrazione implicita in questo audit. |
| Remoto consultato | `MaestroLivio/ElephantCoding` pubblico, `main`, zero issue aperte al momento del controllo; release 0.1.0 e 0.1.1, ultime cinque CI elencate riuscite, ultimo run `40742266728`. Nessuna modifica remota. |
| Architettura | Godot 4.7.2 Compatibility/GLES3, singola scena radice, UI runtime, DSL → simulatore → eventi → playback 3D. JSON locali; nessun servizio o database SQL. Procedure Python standard library. |
| Asset | Personaggio, terreni e oggetti prodotti da primitive; pittogrammi/icone originali. Voice pack a 0/462; fallback TTS del sistema. Nessun filmato di gioco o modello esterno rilevato negli asset runtime. |

## Evidenze eseguite

| Verifica | Esito |
|---|---|
| `validate_content.py`, `sync_data.py --check`, `build_voice_pack.py --check` | Pass: 90 missioni, 9 mondi, 100 file sincronizzati; manifesto valido senza clip. |
| Godot editor `--headless --import` | Exit 0 su HEAD e copia di lavoro. |
| `test_runner.gd` | HEAD: 272 pass, 0 fail; copia di lavoro: 288 pass, 0 fail. Verifica gli esiti di 90 riferimenti e 198 casi dichiarati nella copia di lavoro; non confronta le timeline evento per evento. |
| `ui_smoke.gd` | 0 errori su entrambi; monta tutte le schermate, prova INF-01 da tessera e tre missioni aggiuntive, serializzazione grafica e riduzione del cassetto. |
| Screenshot Godot reale | 13 PNG a 1280×720, renderer Compatibility Apple M2, da sorgente di lavoro. |
| Prova grafica con profili sintetici | Pass a 1280×720 e 1024×768 su macOS: segnali UI e simulatore per menu → mondi → hub, un riferimento per mondo, un errore e un aiuto, laboratorio, PIN errato/corretto, isolamento tra profili e riapertura. I programmi di riferimento testuali sono stati inseriti dal runner anche nelle attività a tessere; il percorso grafico dal vassoio è verificato dallo smoke su INF-01. |
| Regressioni osservate nella prova grafica | Scheda hub e tessere `FOCUS_NONE` (`ACC-001`); P1-09 e P2-08 con starter nel JSON e sequenza iniziale vuota (`CNT-003`); export e import dello stesso archivio portano da 2 a 4 profili (`SAVE-002`). |
| Export diagnostici | macOS, Windows, Linux, Android debug e Web completati da copia di lavoro; avvio Web in Chromium su loopback, firma APK Android verificata. L’export ZIP macOS grezzo non supera la verifica firma senza lo staging/firma del flusso di packaging. |
| Packaging di prova isolato | `build_distributions.sh` ha prodotto i nove artefatti più il manifesto, con NSIS patchato e `NSISDIR` esplicito. SHA-256 tutti validi; app estratta da ZIP, firma ad-hoc `codesign --verify --deep --strict`, versione 0.1.1 e avvio headless riusciti; APK verificato con `apksigner`; DEB contiene i tre membri attesi. Nessuna notarizzazione o installazione nativa non macOS. |
| Integrità `dist/` preesistente | Tutte le 9 righe di `SHA256SUMS.txt` corrispondono agli artefatti locali v0.1.1. |

Il primo smoke test non ha isolato il profilo preesistente: Godot macOS ha ignorato `XDG_DATA_HOME`. Il file locale è stato scritto. I controlli visuali successivi usano una cartella dati dedicata confermata da `OS.get_user_data_dir()`; i dettagli locali sono in `Contesto.md`.

## Screenshot della baseline

[Menu](screenshots/01_menu.png) · [Mondi](screenshots/02_worlds.png) · [Hub](screenshots/03_hub.png) · [Missione grafica](screenshots/04_mission_icons.png) · [Campo espanso](screenshots/04b_mission_field.png) · [Infanzia](screenshots/04c_mission_inf.png) · [Esecuzione](screenshots/05_mission_running.png) · [Successo](screenshots/06_mission_success.png) · [Missione testuale](screenshots/07_mission_text.png) · [Officina](screenshots/08_lab.png) · [Impostazioni](screenshots/09_settings.png) · [Docente](screenshots/10_teacher.png) · [Crediti](screenshots/11_credits.png).

## Limiti

Il smoke pilota principalmente nodi e segnali, e non equivale a completare tutte le missioni con mouse, tastiera o touch. I risultati del simulatore per tutte le missioni e le prove grafiche rappresentative sono evidenze distinte. La validazione su classi reali, lettori di schermo, LIM e dispositivi fisici non è disponibile in questa baseline; la release precedente non è stata reinstallata sulle cinque piattaforme.
