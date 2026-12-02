# Architettura proposta — fase 1

**Stato:** proposta da validare, non implementata. Evidenze e priorità: [audit tecnico](TECHNICAL_AUDIT.md).

## Direzione

Mantenere Godot, il DSL italiano chiuso, il motore deterministico e l'esecuzione offline. Cambiare pochi confini alla volta: non serve un framework di dependency injection, un backend o una conversione in massa delle schermate. Ogni estrazione deve risolvere un problema osservato e rendere più semplice almeno un test.

```text
Main (composizione)
  UI Missione / Laboratorio ──→ RunSession ──→ Parser + simulatore + regole dei goal
                │                  │
                │                  └───────→ porta progressi/creazioni → GameState → ProfileStore
                ├──→ Playback / proiettore ──→ stage 3D
                └──→ Narration / stato UI

MissionRepository → decodifica + validazione → definizioni missione
                                                ↓
                                    RunSession e costruzione stage
```

Le frecce indicano uso, non import obbligatori nuovi. Il core non importa schermate, renderer, file o autoload. `Main` può inizialmente comporre i collaboratori tramite i meccanismi esistenti: mantenere l'autoload come facciata, non come contratto del core. Le interfacce diventano necessarie dove si sostituiscono I/O, tempo e storage nei test. Catalogo e simulatore condividono il significato dei dati, non l'API di caricamento.

## ADR-01 — Motore sincrono con lavoro limitato e risultati espliciti

**Contesto:** T01–T03, T07. Il replay attuale è un buon confine; i limiti DSL non coprono uniformemente il lavoro effettivo e gli esiti di parsing/esecuzione non sono univoci.

**Decisione proposta**

- Introdurre un contratto di diagnostica con fase (sintassi, esecuzione, vincolo, contenuto o storage), codice stabile e, se presente, intervallo sorgente. Messaggi italiani leggibili dall'allievo; test sui codici/posizioni, non sul testo. Un blocco o una lista di argomenti vuoti sono successi espliciti, non sentinel di errore.
- Distinguere gli esiti `parse_error`, `runtime_error`, `limit_reached`, `goal_unmet`, `goal_met`; aggiungere l'errore di missione all'ingresso del caso d'uso, non alla grammatica. L'esecuzione libera senza goal ha un esito proprio o una mappatura esplicita, senza fingere un completamento curricolare. Adattare l'attuale risultato a questo contratto durante la migrazione.
- Budget deterministico separato dalle metriche didattiche: sorgente/token/nodi/nesting in parser; profondità delle espressioni e chiamate, operazioni aggregate, dimensioni dei valori, tick ed eventi in simulazione. Rifiutare i valori fuori limite prima di allocazioni o operazioni costose; contare anche lavoro senza eventi. Limitare rappresentazioni e copie del log e dei valori; vietare o gestire esplicitamente strutture cicliche nel modello dei valori se non servono al curricolo. Riservare una via di ritorno per la diagnostica anche a buffer pieno.
- Mantenere separati istruzioni eseguite, celle percorse, tick e costo interno. Prima di scegliere cosa mostrare all'allievo, conservare il significato storico di `best_steps`: nessuna riscrittura silenziosa della metrica. Il valutatore dei goal consuma uno snapshot e non muta l'interprete; un goal non raggiunto non è un errore DSL.
- Correggere il rifiuto della sintassi e gli errori di tipo prima di spezzare file grandi. Le prime estrazioni naturali sono valutazione dei goal e conversioni/validazione dei valori; evitare una classe per nodo AST. Ogni esecuzione riceve uno stato nuovo; risultati ed eventi non devono mutare quando cambia lo stato corrente.

**Alternative e tradeoff:** spostare subito tutto su thread attenua il blocco UI ma non corregge la crescita di lavoro/memoria; inoltre complica il replay e il target Web single-thread. Limiti troppo prudenti possono penalizzare esercizi legittimi. Configurare il profilo dei limiti al punto di composizione, con default unici e limiti ridotti nei test. Riconsiderare esecuzione a tranche solo se i casi validi misurati superano il budget di latenza del target più debole.

**Accettazione:** corpus invariato salvo semantiche concordate e documentate; prima diagnostica non vuota con posizione sui casi sintattici; flag di successo incompatibile con un errore di esecuzione; risultati deterministici tra istanze; test sotto/al/oltre soglia con budget ridotti, senza bloccare il processo di test.

## ADR-02 — Una sessione di esecuzione governa replay e completamento

**Contesto:** T05, T07, T09. Missione e Laboratorio interpretano gli stessi meccanismi con callback e stato duplicati; la scena non deve rimanere proprietaria dei record della simulazione.

**Decisione proposta**

- Introdurre un piccolo `RunSession` costruibile senza scene: cattura sorgente, contesto missione/preset, profilo destinatario e identificatore del run. Espone stato esplicito (vuoto, pronto, in riproduzione, sospeso, terminato, annullato) e comandi di avvio, step, pausa e reset. Un errore di parse non eredita eventi dal run precedente.
- Preservare inizialmente la registrazione al termine di un replay valido, sia per Step sia per Play. Fatto storico da caratterizzare: errori di sintassi che non entrano in playback non sono registrati sul percorso Play; la proposta uniforma i due percorsi. Reset, uscita e preset invalidano il run e le callback tardive. Decidere esplicitamente quando catturare gli aiuti per il record; una creazione usa sempre la sorgente catturata all'avvio.
- Un solo completamento per run, con tentativo e badge nello stesso aggiornamento di stato. Proteggere anche il retry di scrittura da duplicazioni; un nuovo avvio esplicito produce un nuovo run. La UI decide presentazione, audio e cosa mostrare in caso di mancato salvataggio.
- `Playback` gestisce solo sequenza e tempo; `clear/cancel` è distinto da `rewind`. Un proiettore aggiorna contatore di celle, variabili visibili e traccia da ciascun evento; il reset li azzera. Per una timeline coerente, registrare anche le mutazioni rilevanti di liste e timer con snapshot limitati o delta; usare lo snapshot finale come vista dichiaratamente finale, non come vista “del passo corrente”.
- Separare la correzione del router: una sola transizione può pubblicare la schermata e lo stage; la history contiene route e argomenti e il back non reinserisce la route in uscita.

**Alternative e tradeoff:** condividere solo una funzione `simulate()` riduce duplicazione ma non possiede il ciclo di vita. Spostare l'intero controller UI in un nuovo oggetto renderebbe il confine più fragile. Una sessione piccola e testabile richiede un protocollo con Playback ma elimina dipendenze su controlli privati e timer.

**Accettazione:** step e autoplay sullo stesso sorgente portano allo stesso esito e fanno una sola registrazione; replay, errore, modifica del testo, reset, cambio preset e uscita non attribuiscono esiti al run sbagliato; avanzamento e variabili non anticipano gli eventi.

## ADR-03 — Salvataggi locali versionati e recuperabili

**Contesto:** T04, T05, T08. `GameState` gestisce regole di profilo e JSON su disco nello stesso oggetto. Una scrittura fallita non deve trasformarsi in un falso successo.

**Decisione proposta**

- Tenere in una facciata regole di dominio (progressi, badge, profili, impostazioni); estrarre codec/validatore con migrazioni pure e un `ProfileStore` sostituibile. Separare esplicitamente formato salvataggio da formato scambio, con lettura compatibile dei file esistenti. Distinguere formato non valido, schema futuro, profili pieni, profili saltati/importati ed errore I/O; comunicare all'utente ciò che è stato effettivamente conservato.
- Validare dimensioni, tipi annidati, campi noti, intervalli e capienza prima del commit; non alterare né sovrascrivere l'originale in caso di parsing o versione non recuperabile. Backup/recovery restano locali. Conservare l'identità selezionata al cambio elenco; introdurre ID locali stabili solo tramite migrazione verificata, senza confondere due nickname uguali.
- Scrivere su temporaneo accanto al file, controllare esito e leggibilità, preservare l'ultima copia valida e sostituire con una strategia adatta al filesystem. Specificare la sequenza di recupero per ogni punto di interruzione, incluso backup valido con primario non valido. Non promettere la stessa atomicità o durabilità su Web e su filesystem nativi: collaudare un riavvio reale e una sessione browser in cui lo storage è indisponibile. Per impostazioni a frequenza alta, raggruppare gli aggiornamenti con un flush esplicito.
- Definire e testare cosa accade alla UI e alla memoria dopo un errore di persistenza (commit rifiutato oppure stato non salvato esplicito con retry); mai segnalare “salvato” prima della conferma. Nessuna raccolta remota; il PIN docente resta un controllo di interfaccia locale, non un meccanismo per proteggere il file.

**Alternative e tradeoff:** SQLite offrirebbe transazioni ma aggiungerebbe una dipendenza cross-platform e una migrazione onerosa per un piccolo store locale. JSON con recupero mantiene l'ispezionabilità, al prezzo di testare attentamente il protocollo di scrittura e limitarne le dimensioni.

**Accettazione:** round-trip e migrazione di salvataggi rappresentativi; profili indipendenti; lettura fallita o schema futuro preservano l'originale; scrittura interrotta o fallita lascia almeno una copia valida recuperabile nei target verificati; import negato o senza aggiunte non dichiara successo.

## ADR-04 — Catalogo validato al confine, CI sul prodotto reale

**Contesto:** T06, T08. Il curriculum ha già un formato JSON e due copie sincronizzate; il runner non percorre lo stesso ingresso usato dal pacchetto.

**Decisione proposta**

- Conservare `data/` canonico e `godot/data/` come mirror verificato. Validare tipi, range, unicità di ID, coordinate, riferimenti, goal e policy di fallback; testare il contratto condiviso con fixture valide/non valide in CI. Il check Python protegge la pipeline; il loader Godot controlla il suo ingresso. Per evitare divergenze, condividere fixture e inventario dei vincoli prima di introdurre generazione di schema.
- Costruire il catalogo candidato prima di pubblicarlo, segnalare gli errori con file/campo/ID e impedire che il dato non valido raggiunga simulatore e renderer. Se un livello non è disponibile, non sostituirlo con un altro. Restituire definizioni validate con ownership chiara (es. copie al confine, non a ogni accesso interno).
- Separare log diagnostico locale e feedback UI: codice, fase, ID di missione e contatori non personali sono sufficienti; non scaricare o tracciare per default sorgente, profilo, percorso personale o PIN. Usare contatori di lavoro e tempi misurati localmente per tarare i limiti, non telemetria di prodotto.

**Alternative e tradeoff:** solo validazione pre-build è economica ma non diagnostica pacchetti incompleti o dati runtime diversi; un formato binario custom non risolve il contratto e peggiora gli strumenti del curricolo. Un controllo runtime leggero va eseguito una sola volta, non dentro ogni run.

**Accettazione:** catalogo valido con 9 mondi e 90 missioni, stesso insieme ID da editor e pacchetto; riferimento mancante o dato invalido genera un errore diagnosticabile; il pacchetto parte fuori repository senza fallback a contenuti di sviluppo.

## Piano di verifica e consegna

| Passo | Cosa consegnare | Verifica di uscita |
| --- | --- | --- |
| 0 — Baseline ripetibile | Confermare la versione Godot effettivamente disponibile, eseguire i job esistenti, isolare `user://` dei test o sostituire lo store. Fissare dataset/commit e annotare i risultati, senza assumere i numeri del report locale. | Corpus non vuoto con cardinalità esplicita; stessi risultati su due esecuzioni; nessuna scrittura sul profilo personale. |
| 1 — DSL sicuro per la lezione | Test parser (precedenza, vuoti/parziali, coordinate sorgente), interpreter (tipi, effetti, goal, successi/fallimenti), determinismo e budget con casi ridotti; correzioni T01–T03. | Per almeno un caso per famiglia DSL, asserire fase, causa, snapshot/eventi ordinati dove pertinenti; verificare soglie e durata su un target rappresentativo, includendo Web e un dispositivo poco potente prima del rilascio. |
| 2 — Persistenza affidabile | Codec, migrazioni e adapter file; fake che simula lettura/scrittura/sostituzione fallita; fixture temporanee e prova di riavvio reale. | Profilo precedente recuperabile secondo il protocollo; nessuna perdita nei casi testati; input invalido non muta lo stato pubblicato. |
| 3 — Sessione e replay | Eseguire missione e laboratorio tramite la sessione; rendere lo smoke deterministico per quanto possibile; test di play/step/pause/cancel e profilo/preset; contatori incrementali. | Record e creazioni corrispondono al run; nessun esito duplicato o obsoleto; misurare il costo del replay e confrontare tracciati su sequenze di diversa lunghezza. |
| 4 — Catalogo e pacchetto | Fixture per il contratto contenuti; smoke del pacchetto in directory separata; revisione della history e transizioni dopo caratterizzazione. | Il catalogo caricato è quello distribuito, con diagnosi esplicite; almeno un percorso grafico e uno testuale si concludono sui target di verifica selezionati. |

I passi 1 e 2 possono procedere in parallelo dopo la baseline. Mantenere ogni rilascio compatibile con i record esistenti; non unire in un singolo cambio migrazione, nuovo replay e nuova semantica DSL. Il rollback non deve richiedere cancellare profili: specificare il formato compatibile in lettura o conservare la copia precedente fino a verifica completata.
