# Checklist di implementazione

Il blocco di compilazione del simulatore è risolto. Le prove isolate su macOS
con Godot 4.7.2 danno `410 PASS / 0 FAIL`, smoke UI, tastiera e profili con
zero errori. La release `0.2.0` è stata pubblicata il 3 dicembre 2026 su
richiesta dell'autore **senza firma commerciale e senza revisione docente**;
restano le verifiche di campo e i due interventi bloccati (`PERF-002` e
`AI-001`).

Selezione autorizzata: 43. Registrare risultati e commit; i criteri completi restano in [BACKLOG.json](BACKLOG.json).

| ID | Stato | File / commit | Test, risultati e limiti |
|---|---|---|---|
| QA-001 | Verifica parziale | `run_godot_tests.py`, CI, modalità verifica pacchetto | Profili separati per suite e prova nell’app macOS esportata; matrice nativa incompleta. |
| SAVE-001 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Scrittura interrotta, recupero da backup, rifiuto schema futuro. |
| PRIV-001 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Export individuale senza altri profili, creazioni o preferenze; backup gruppo separato. |
| ACC-001 | Verificato localmente | `hub_screen.gd`, `program_editor.gd`, `keyboard_editor_test.gd` | Tutte le schede e due percorsi con input da tastiera; lettori di schermo non collaudati. |
| CNT-003 | Verificato localmente | `P1-09`, `P2-08`, `keyboard_editor_test.gd` | Caricamento, correzione con tastiera, esecuzione e ripristino delle tessere. |
| CNT-004 | Verificato localmente | `P2-02`, `P2-05` | Riferimenti, controllo della sequenza non specchiata e comando alternativo. |
| CNT-005 | Verificato localmente | `S2-05` | Matrice riga/colonna, sonda al bordo e caso trasposto. |
| CNT-006 | Verificato localmente | `S3-04` | Verifiche automatiche su griglie e percorsi in `tests` della missione. |
| CNT-007 | Verificato localmente | `S3-09` | Fixture per autoanello e cicli di due o più nodi; grafo di riferimento aciclico. |
| LIC-001 | Verificato localmente | `release_metadata.py`, `credits_screen.gd` | Avvisi upstream e Crediti offline; payload NSIS estratto e confrontato con ZIP portabile e licenza NSIS. |
| DIST-001 | Verifica parziale | `build_distributions.sh`, `release_metadata.py`, CI | Provenienza, firme diagnostiche e checksum locali; upgrade nativo e firme di distribuzione mancanti. |
| DSL-001 | Verifica parziale | `dsl_parser.gd`, `simulator.gd`, `test_runner.gd` | Limiti sintetici e regressione missioni superati; hardware scolastico da provare. |
| DSL-002 | Verificato localmente | `dsl_parser.gd`, `simulator.gd`, `test_runner.gd` | Sintassi, tipi, coordinate, chiamate e riuso dopo errore. |
| RUN-001 | Verificato localmente | `playback.gd`, `mission_screen.gd`, `lab_screen.gd`, smoke | Pausa, errore, replay, abbandono, cambio profilo e sorgente inviata al laboratorio. |
| SAVE-002 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Reimport idempotente, conferma con anteprima e capacità esaurita. |
| PRIV-002 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Cancellazione verificata su salvataggio, backup interno e copia esportata. |
| PRIV-003 | Verifica parziale | `narration.gd`, impostazioni, guida | Sottotitoli separati, voce di sistema facoltativa; voce su tutti i target da collaudare. |
| UX-002 | Verificato localmente | `main.gd`, `hub_screen.gd`, `ui_smoke.gd` | Un solo stage e ritorno alla scheda con argomenti e scroll memorizzati. |
| ARC-001 | Verifica parziale | `mission_repository.gd`, smoke | Diagnostica e rifiuto di missioni sconosciute; il modello dell'editor è ancora nella UI. |
| PERF-002 | Bloccato sul campo | `PERFORMANCE_ANALYSIS.md` | Mancano dispositivi scolastici comparabili da 4 e 6 GB. |
| DID-004 | Verifica parziale | `mission_screen.gd`, `simulator.gd`, smoke | Celle distinte dalle istruzioni; assegnazioni e timer proiettati per evento. Mutazioni di liste non esposte singolarmente. |
| PERF-001 | Verifica parziale | `playback.gd`, `world_builder.gd` | Traccia aggiornata per segmenti e contatore incrementale; p95 lungo non misurato prima/dopo. |
| DID-001 | Verifica parziale | JSON delle missioni, `generate_missions.py` | Anomalie corrette e fixture; revisione didattica indipendente delle 90 consegne non eseguita. |
| DID-002 | Verifica parziale | `mission_advice.gd`, `test_runner.gd` | Consigli per codice di errore; soglia di pertinenza e assenza spoiler da rivedere con docenti. |
| DID-003 | Verificato localmente | impostazioni, `mission_screen.gd` | Pilot facoltativo in P1 e P4; efficacia didattica non misurata. |
| ACC-002 | Verifica parziale | editor, dialogo di esito, suite tastiera | Focus dei controlli ripristinato; VoiceOver e Web da provare. |
| ACC-003 | Verificato localmente | `mission_screen.gd`, smoke | INF-01 e P4-01 completate con campo testuale; verifica con lettore di schermo ancora necessaria. |
| INC-001 | Verifica parziale | `nilo.gd`, `playback.gd`, schermate | Meno animazioni in replay e transizioni; scala 200% e contrasti non collaudati. |
| INC-002 | Verifica parziale | catalogo, `program_editor.gd` | Consegne riviste e ponte con simboli; comprensione con alunni e docenti non misurata. |
| CNT-001 | Verificato localmente | `P1-01`, `P4-01`, `test_runner.gd` | Due famiglie, programma parziale, alternativa positiva e starter negativo. |
| CNT-002 | Verifica parziale | `program_editor.gd` | Anteprima testuale per INF-01/P1-01/P2-01; prove con primi lettori mancanti. |
| GAME-001 | Verificato localmente | `mission_screen.gd`, `game_state.gd` | Stesso riconoscimento con o senza aiuto; replay senza nuova ricompensa. |
| UI-001 | Verifica parziale | `world_builder.gd`, screenshot macOS | Linee più leggibili, marker META con testo e traccia dalla partenza. Mancano confronti visivi su tutti i dispositivi. |
| UX-001 | Verificato localmente | editor, bozze locali, suite UI/tastiera | Undo annulla l’ultima modifica; riapertura opzionale senza esecuzione. |
| COMP-001 | Verifica parziale | preset Web e ZIP PWA | Primo avvio, offline e aggiornamento verificati in Chromium locale; altri browser/reti da collaudare. |
| COMP-002 | Verifica parziale | screenshot macOS, emulatore Android | Finestra 1024×768 e APK arm64 su emulatore API 35 con menu completo in orizzontale; touch su hardware Android e LIM da provare. |
| ADP-001 | Verificato localmente | `learning_evidence.gd`, hub | Suggerimento con motivo, libero da ignorare; vecchi dati non inferiscono padronanza. |
| ADP-002 | Verificato localmente | `learning_evidence.gd`, area docente | Ripasso facoltativo, soglia 3 giorni, storico senza data escluso. |
| TEACH-001 | Verifica parziale | `teacher_screen.gd`, `learning_evidence.gd` | Raggruppamento per competenza del mondo, ultima riuscita e storico parziale; verifica docente ancora aperta. |
| TEACH-002 | Verifica parziale | `docs/SCHEDE_STAMPABILI.md`, modalità demo | Tre schede e sessione senza salvataggio del profilo; verifica su LIM mancante. |
| TEACH-003 | Verifica parziale | `classroom_activity.gd`, dialogo e smoke | Validazione, assegnazione persistente, import/export e avvio verificati; prova docente non eseguita. |
| AI-001 | Bloccato | `AI_OPPORTUNITIES.md` | Modello offline con diritti di redistribuzione e revisori docenti non verificati. |
| DOC-001 | Verifica parziale | documenti guida, test, distribuzione | Guide aggiornate al candidato; note di rilascio definitive dopo il gate. |
