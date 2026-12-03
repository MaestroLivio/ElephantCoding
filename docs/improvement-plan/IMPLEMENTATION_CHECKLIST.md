# Checklist di implementazione

Il blocco di compilazione del simulatore è risolto. Le prove isolate su macOS
con Godot 4.7.2 danno `400 PASS / 0 FAIL`, smoke UI, tastiera e profili con
zero errori. Il gate di pubblicazione resta aperto: il backlog e le verifiche
sui dispositivi non sono ancora completati.

Selezione autorizzata: 43. Registrare risultati e commit; i criteri completi restano in [BACKLOG.json](BACKLOG.json).

| ID | Stato | File / commit | Test, risultati e limiti |
|---|---|---|---|
| QA-001 | Verifica parziale | `run_godot_tests.py`, CI, modalità verifica pacchetto | Test isolati; verifica distribuzioni in corso. |
| SAVE-001 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Scrittura interrotta, recupero da backup, rifiuto schema futuro. |
| PRIV-001 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Export individuale senza altri profili, creazioni o preferenze; backup gruppo separato. |
| ACC-001 | Verificato localmente | `hub_screen.gd`, `program_editor.gd`, `keyboard_editor_test.gd` | Tutte le schede e due percorsi con input da tastiera; lettori di schermo non collaudati. |
| CNT-003 | Verificato localmente | `P1-09`, `P2-08`, `keyboard_editor_test.gd` | Caricamento, correzione con tastiera, esecuzione e ripristino delle tessere. |
| CNT-004 | Verificato localmente | `P2-02`, `P2-05` | Riferimenti, controllo della sequenza non specchiata e comando alternativo. |
| CNT-005 | Verificato localmente | `S2-05` | Matrice riga/colonna, sonda al bordo e caso trasposto. |
| CNT-006 | Verificato localmente | `S3-04` | Verifiche automatiche su griglie e percorsi in `tests` della missione. |
| CNT-007 | Verificato localmente | `S3-09` | Fixture per autoanello e cicli di due o più nodi; grafo di riferimento aciclico. |
| LIC-001 | In implementazione | — | — |
| DIST-001 | In implementazione | — | — |
| DSL-001 | Verifica parziale | `dsl_parser.gd`, `simulator.gd`, `test_runner.gd` | Limiti sintetici e regressione missioni superati; hardware scolastico da provare. |
| DSL-002 | Verificato localmente | `dsl_parser.gd`, `simulator.gd`, `test_runner.gd` | Sintassi, tipi, coordinate, chiamate e riuso dopo errore. |
| RUN-001 | In implementazione | `playback.gd`, `mission_screen.gd`, `lab_screen.gd` | Smoke positivo; sequenze con pausa e cambio profilo da verificare. |
| SAVE-002 | Verifica parziale | `game_state.gd`, `profile_storage_test.gd` | Reimport idempotente verificato; saturazione limite da provare. |
| PRIV-002 | Verificato localmente | `game_state.gd`, `profile_storage_test.gd` | Cancellazione verificata su salvataggio, backup interno e copia esportata. |
| PRIV-003 | Pianificato | — | — |
| UX-002 | Pianificato | — | — |
| ARC-001 | Pianificato | — | — |
| PERF-002 | Pianificato | — | — |
| DID-004 | Pianificato | — | — |
| PERF-001 | Pianificato | — | — |
| DID-001 | In implementazione | — | — |
| DID-002 | Pianificato | — | — |
| DID-003 | Pianificato | — | — |
| ACC-002 | Pianificato | — | — |
| ACC-003 | Pianificato | — | — |
| INC-001 | Pianificato | — | — |
| INC-002 | Pianificato | — | — |
| CNT-001 | Pianificato | — | — |
| CNT-002 | Pianificato | — | — |
| GAME-001 | Pianificato | — | — |
| UI-001 | Pianificato | — | — |
| UX-001 | Pianificato | — | — |
| COMP-001 | Pianificato | — | — |
| COMP-002 | Pianificato | — | — |
| ADP-001 | Pianificato | — | — |
| ADP-002 | Pianificato | — | — |
| TEACH-001 | Pianificato | — | — |
| TEACH-002 | Pianificato | — | — |
| TEACH-003 | Pianificato | — | — |
| AI-001 | Pianificato | — | — |
| DOC-001 | Pianificato | — | — |
