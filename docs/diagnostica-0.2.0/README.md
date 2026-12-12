# ElephantCoding 0.2.0 — diagnosi e piano di miglioramento

12 dicembre 2026 · base `9d26fb7` · confronto con `v0.2.0`: nessuna differenza in `godot/` e `data/`. Documento di progetto, non elenco di funzioni già consegnate.

**Decisione consigliata:** prima di aggiungere mondi o dettagli grafici, rendere possibile scegliere la missione, vedere ciò che la consegna nomina e capire che cosa l'esecuzione ha dimostrato. Solo dopo estendere il nuovo stile ai nove mondi. La prova più utile sarà far risolvere tre compiti diversi con la stessa interfaccia: raggiungere una farfalla, confrontare due porte e calcolare una media.

1. [Revisione puntuale delle 90 missioni](MISSIONI.md) — cambiamento e prova discriminante per ciascun ID.
2. [Direzione visiva, modelli, scenografie e interfacce](PROGETTO_VISIVO.md) — specifiche, composizioni e collaudo.
3. [Sonda riproducibile](sonda.gd) — dieci programmi accettati, da interpretare sotto.
4. [Checklist della versione precedente](../improvement-plan/IMPLEMENTATION_CHECKLIST.md) — resta storica. I codici D, U, V, T qui sotto sono nuovi pacchetti di lavoro.

## 1. Come leggere i risultati

**Osservato** = esecuzione o cattura; **rilevato** = lettura di dati e codice; **ipotesi** = conseguenza possibile sull'apprendimento, da osservare in aula. Tempi di lavoro, soglie di qualità e layout proposti sono obiettivi, non misure ottenute. Non sono stati coinvolti alunni o docenti. Nessuna deduzione di competenza dai soli clic.

### Controlli ripetuti

| Controllo | Risultato | Cosa non dimostra |
|---|---|---|
| Catalogo, sincronizzazione, voce | 90 missioni, 9 mondi, 100 file sincronizzati; manifest valido ma **0/462** righe registrate | Adeguatezza didattica, disponibilità della voce italiana sul dispositivo |
| Godot 4.7.2, profili sintetici separati | **410 superati, 0 falliti**; UI, tastiera editor e archiviazione: 0 errori | Visibilità dei pulsanti, comprensione o qualità dell'esercizio |
| Rendering locale, Mac M2 | 13 catture per configurazione più 6 casi mirati. Richiesti 1024×768 e 1600×900, immagini effettive **1024×576** e **1600×900** | Non equivale a un collaudo 4:3 nativo, touch, LIM o schermate ingrandite |
| Prova di soluzioni alternative | 10/10 accettate sul caso base; vedi §3 | Non è una percentuale di difetti né un campione casuale |

Durante l'import grafico è comparso un avviso di connessione al demone ADB; le immagini sono state prodotte. Nessun nuovo test Android in questa diagnosi. Per installazione, firme, Web e prove pregresse usare il [rapporto di release](../../FINAL_IMPROVEMENT_REPORT.md) e le [differenze ZIP/Pages](../DISTRIBUTION.md#web). Nessuna nuova misura di frame, RAM, avvio o qualità della rete. Nessuna certificazione di accessibilità, sicurezza o compatibilità.

**Riproduzione** dalla radice con l'eseguibile Godot nel percorso indicato o `GODOT_BIN` configurato. La copia temporanea usa il commit analizzato e il runner isolato. Le catture mirate aggiuntive sono state prodotte aprendo direttamente gli ID indicati nei nomi dei file tramite `show_screen`, dopo un secondo; non dimostrano che un utente sappia arrivarci.

```sh
export GODOT_BIN=/Applications/Godot.app/Contents/MacOS/Godot
python3 tools/validation/validate_content.py
python3 tools/content/sync_data.py --check
python3 tools/audio/build_voice_pack.py --check
python3 tools/validation/run_godot_tests.py
T=$(mktemp -d)
git archive 9d26fb7 godot tools/validation | tar -xf - -C "$T"
cp docs/diagnostica-0.2.0/sonda.gd "$T/godot/tests/sonda_test.gd"
python3 "$T/tools/validation/run_godot_tests.py" sonda_test
python3 "$T/tools/validation/run_godot_tests.py" --screenshots "$T/piccolo" --resolution 1024x768
python3 "$T/tools/validation/run_godot_tests.py" --screenshots "$T/grande" --resolution 1600x900
```

### 2. Il catalogo in numeri

Analisi dei JSON `data/missions/*-??.json` senza indice e senza espandere le varianti. «Solo meta» e «solo valori» significano che le uniche chiavi di `goal` sono rispettivamente `reach` o `vars`. Un oggetto è un elemento di `entities`, non un ostacolo o un elemento scenografico.

| Fascia (10 ciascuna) | Solo meta | Solo valori | Programma iniziale non vuoto | Senza oggetti | Terne di aiuti distinte nella fascia | Caratteri del riferimento più lungo |
|---|---:|---:|---:|---:|---:|---:|
| INF | 4 | 0 | 0 | 1 | 1 | 53 |
| P1 | 5 | 0 | 1 | 0 | 1 | 71 |
| P2 | 6 | 0 | 1 | 0 | 1 | 89 |
| P3 | 7 | 0 | 1 | 0 | 2 | 60 |
| P4 | 4 | 0 | 0 | 0 | 9 | 62 |
| P5 | 2 | 1 | 1 | 1 | 2 | 152 |
| S1 | 1 | 4 | 1 | 5 | 2 | 207 |
| S2 | 0 | 8 | 0 | 8 | 2 | 428 |
| S3 | 0 | 8 | 0 | 9 | 1 | 989 |
| **Totale** | **29** | **21** | **5** | **24** | **10 nell'intero catalogo** | **989** |

- **Aiuti:** 270 posizioni, 16 testi distinti; due terne coprono 46 e 35 missioni. In 29 riferimenti privi di `DESTRA` e `SINISTRA` il terzo aiuto parla di prima svolta. È un filtro per la revisione, non prova di 29 errori: uno spostamento per coordinate può cambiare direzione. In P1-01 la strada è effettivamente dritta.
- **Prove:** 208 casi dichiarati, 71 missioni con soli due casi, 54 prove negative usano solo `DESTRA`. È un controllo di incompletezza debole per distinguere un errore concettuale. Undici missioni contengono `override` di test; soltanto P1-01 e P4-01 hanno `variants` giocabili. Le due cose non coincidono.
- **Calibrazione:** tutte dichiarano 10 minuti, le stesse note di accessibilità e `allowed_ops` vuoto. Il primo passo e la ricerca in ampiezza non richiedono lo stesso supporto. La lunghezza del riferimento misura il testo da gestire, non la difficoltà cognitiva.
- **Scena:** 51 oggetti `target`, 49 `activate`, 13 `collect`, 10 `photo`. Solo P1-08 ha due entità nella medesima cella; P3-06, P4-05, P4-10 sovrappongono invece partenza e arrivo per ragioni matematiche. Vanno disegnati diversamente. In S2–S3 **17 su 20** non hanno entità: valutare la rappresentazione in funzione dei dati e non del mondo.

### 3. Che cosa significa «Missione compiuta»?

Nel [runner](../../godot/tests/test_runner.gd#L61) ogni caso può cambiare dati e programma. In [missione](../../godot/scripts/ui/mission_screen.gd#L743) si esegue il sorgente nel caso corrente; [gli obiettivi](../../godot/scripts/core/simulator.gd#L1036) controllano lo stato, gli eventi e alcune proprietà del percorso. Non c'è equivalenza tra superare le prove dell'autore e riutilizzare la soluzione del ragazzo su nuovi dati. Inoltre [l'interfaccia](../../godot/scripts/ui/mission_screen.gd#L923) espone il valore atteso per `vars`. È utile in un esercizio di assegnazione; può dare direttamente la risposta nel calcolo.

| Sonda accettata | Interpretazione corretta | Decisione proposta |
|---|---|---|
| INF-07: due pause subito, poi tre passi | Rispetta «almeno due», non prova l'alternanza | Conservare il conteggio; usare una seconda pista con ritmo da imitare |
| P1-01: `AVANTI 4` | Equivalente a quattro passi unitari | **Conservare**. Far vedere quattro celle e una istruzione |
| P3-03: `AVANTI 6` | Distanza corretta; non evidenzia 2×3 | Affiancare tre gruppi da due e chiedere un secondo modo |
| P3-06: avanti, inversione, ritorno | Traccia chiusa, non quadrato | Separare «torna» da «disegna quattro lati di tre» |
| P5-05: `AVANTI 1` | Funziona a 21, non verifica la soglia | Riprovare lo stesso codice a 20 e 19 |
| S1-01: tre visite e attivazioni scritte per esteso | Cancelli corretti; riuso di `apri(x)` non osservato | Chiedere di aggiungere un quarto ingresso e confrontare le modifiche |
| S1-05: tre aree assegnate come costanti | Prodotti corretti per quei rettangoli | Rendere modificabili le misure e osservare la funzione con altre coppie |
| S2-02: `IMPOSTA media = 10` | Risposta visibile nella [schermata](S2-02.png), nessun calcolo necessario | Mostrare `letture`, provare anche `[2,4]` e `[3,4]` |
| S3-08: `IMPOSTA test_superati = 8` | Il racconto fornisce già il totale | Sostituire il totale con una sequenza mista |
| S3-09: `IMPOSTA ciclo_presente = FALSO` | Classifica solo il grafo iniziale | Alternare grafo aciclico, autoanello e ciclo in componente separata |

**Regola di valutazione:** non vietare le scorciatoie per parola chiave; una formula diversa può essere corretta e un ciclo inutile può contenere la parola attesa. Distinguere:

1. **Riuscito qui**: obiettivo del caso corrente. Mantiene l'avanzamento 0.2.0.
2. **Funziona anche con altri dati**: stesso sorgente, esecuzioni indipendenti su casi dichiarati e visibili. Non equivale a prova generale dell'algoritmo.
3. **So spiegare la strategia**: domanda breve o dimostrazione, senza voto automatico. Se la strategia è l'obiettivo, esplicitarla prima e registrare al massimo «strategia da discutere» finché manca prova. Mai dedurre padronanza, autonomia o difficoltà dagli aiuti aperti.

### 4. Interventi ordinati per dipendenza

Stime in **giornate-persona**, incluse prove interne, escluse attese per hardware e osservazioni esterne. P0 = accesso o validità della consegna; P1 = utilità didattica e leggibilità; P2 = estensione dopo verifica. Non sostituiscono le voci precedenti ancora aperte. Le responsabilità sono ruoli, non assegnazioni.

| ID · priorità · stima | Lavoro e responsabile | Dipende da | Verifica di uscita |
|---|---|---|---|
| U1 P0 · 1–2 | UI: riparare la fascia missioni, larghezza del suggerimento e focus iniziale | — | Schede visibili, decima raggiungibile, ritorno alla stessa scheda, anche con testo lungo |
| D1 P0 · 2–3 | Contenuti + grafica: correggere INF-01 e P1-08, due porte realmente distinte, niente meta rivelatrice | — | Scambio dei numeri cambia la risposta; porta piccola aperta non completa il compito |
| D2 P0 · 3–5 | Didattica + simulazione: separare caso, trasferimento e strategia nei dieci esempi | — | Matrice §3 discussa voce per voce; alternative lecite ancora valide |
| U2 P0 · 2–3 | UI + audio: consegna permanente, pittogramma coerente, prova voce, ripeti consegna | D1 | INF-01 eseguibile senza lettura né audio; nessuna promessa vocale se manca la voce |
| T1 P1 · 2–3 | QA: controlli di contenuto, ritaglio, contrasto e registrazione prestazioni prima delle modifiche grafiche | — | Baseline replicabile; le anomalie note producono un rapporto con ID |
| D3 P1 · 4–7 | Motore: casi multipli isolati per P5-05, S2-02, S3-09; esito separato e confronto | D2, T1 | Costanti passano il primo caso ma non il confronto; nessun tentativo duplicato |
| U3 P1 · 4–6 | UI: comandi per missione, separare riesecuzione e ciclo, esito integrato, laboratorio | U1, U2 | Completare INF, P2 e S1 da tastiera e touch; nessuna perdita di codice |
| V1 P1 · 4–7 | Artista + sviluppo: Nilo, marcatori e luce su tre fondi; modello semplificato alternativo | D1, T1 | Prova di orientamento in quattro direzioni, nessuna etichetta sovrapposta |
| V2 P1 · 4–6 | Grafica + UI: assi P4, specchio P2 e tabella S2; equivalenti testuali | T1, U3 | Distinguere (2,4)/(4,2) e leggere un accumulatore prima/dopo senza spiegazione esterna |
| D4 P1 · 4–6 | Redazione: nove missioni campione, una per mondo, nuovi aiuti e prove d'errore | D2, D3, V2 | Nove schede complete, comprese due soluzioni quando applicabile |
| U4 P1 · 2–4 | Dati + UI: scheda profilo, filtri, evidenza e import retrocompatibile | D3 | Vecchi profili leggibili, dato assente distinto da prova fallita, export minimo |
| T2 P1 · 3–5 | QA + osservatore: due cicli di confronto e test su dispositivo debole | U4, D4, V1 | Esiti e dispositivi documentati; correzioni prioritarie riprovate |
| D5 P2 · 15–27 | Redazione + QA: altre 81 schede in tre lotti, usando la matrice allegata | T2 | Per ogni ID: consegna, prova plausibile, aiuti, soluzione e variante o motivo dell'assenza |
| V3 P2 · 8–14 | Grafica + sviluppo: estensione scenografie e visualizzatori, riuso, misure finali | T2 | Nove mondi riconoscibili e prove prestazionali entro budget oppure versione leggera |

**Taglio minimo:** U1, D1, D2, U2 e T1, 10–16 giornate. **Prototipo da provare:** aggiungere D3, U3, V1, V2, D4, U4, T2. **Totale indicativo:** 58–98 giornate, da ricalibrare dopo i nove campioni. Se il tempo scarseggia, rinviare la varietà di fondali e gli abbellimenti, non la leggibilità delle consegne. Evitare di sviluppare contemporaneamente nove editor o sostituire tutto il motore 3D.

### 5. Realizzazione e gestione dei rischi

- **Dati:** modificare solo `data/`, sincronizzare la copia runtime. Introdurre campi opzionali per azione richiesta, rappresentazione, comandi consigliati, aiuti, esempi di trasferimento ed evidenza. In assenza dei campi usare il comportamento originale. Non trasformare `allowed_ops=[]` in un divieto. Distinguere il sottoinsieme mostrato dalla grammatica accettata.
- **Casi:** per ogni prova esplicitare dati iniziali, sensori coerenti, obiettivo e messaggio. Non copiare ciecamente i `tests`: includono anche programmi deliberatamente errati. Riutilizzare la sorgente consegnata, un simulatore nuovo per caso, limite per caso e totale, interruzione e annullamento al cambio profilo. Nessun salvataggio intermedio. Se scade il budget: «Prova non conclusa», mai «Risposta sbagliata». Registrare solo il riepilogo locale.
- **Interfaccia:** lasciare al simulatore la correttezza, al replay gli eventi e alla schermata la presentazione. Separare progressivamente documento dell'editor e controlli grafici. Quando una conversione testo→tessere non è reversibile, conservare il testo e spiegare il limite. Ripristinare cursore, selezione e cronologia dopo annullamento.
- **Regressioni:** confrontare progressi precedenti con copia sintetica, import doppio, file corrotto, spazio esaurito, uscita a metà prova e cambio profilo. Verificare che demo, variante, attività assegnata e replay non sostituiscano il percorso principale. Su Web provare cache vuota, secondo accesso, offline e aggiornamento con profilo esistente. Portare il comportamento della radice Pages nella generazione futura verificando anche le URL estranee al gioco.
- **Ripristino:** attivare i nuovi visualizzatori per ID. Conservare il campo testuale e la scena precedente fino al collaudo. Se fallisce un secondo caso, conservare l'esito base; se un modello rallenta, usare quello leggero. Nessuna migrazione distruttiva, nessuna richiesta remota, nessun servizio a pagamento. Tracciare autore e licenza per ogni eventuale risorsa nuova.

### 6. Come decidere se il cambiamento aiuta

**Disegno di prova proposto, non effettuato.** Due cicli brevi: prima osservazione della 0.2.0, poi confronto con il prototipo. Per fascia INF–P2, P3–P5 e S1–S3 coinvolgere, se disponibili, almeno cinque partecipanti per ciclo con differenti modalità di input. Alternare ordine A/B e B/A, usare problemi equivalenti ma non identici. Per i più piccoli consentire gesto e risposta orale. Rispettare le procedure della scuola, interrompere a richiesta. Nessun nome, account, registrazione, testo libero dell'alunno o telemetria. Conservare solo conteggi aggregati locali.

| Compito | Osservare prima di intervenire | Soglia proposta per iterare |
|---|---|---|
| Dal menu trova P1-08 e torna | Tocchi errati, richiesta di aiuto, focus e posizione al rientro | 4/5 autonomi; nessun percorso bloccato |
| Indica il muso e la prossima casella | Quattro orientamenti, anche con colore attenuato; distinguere schermo e corpo | ≥18/20 indicazioni corrette; investigare ogni direzione sistematicamente confusa |
| Scegli la porta maggiore, poi scambia le targhe | Segue il numero o ricorda il percorso? | 4/5 cambiano porta e indicano il motivo |
| P4: posiziona due punti speculari | Scambio di assi, lettura dell'origine, trasferimento a nuova coppia | 4/5 corretti sulla seconda coppia senza indicazione |
| S2: calcola la media e cambia lista | Codice invariato, denominatore, interpretazione dello zero | 4/5 spiegano il divisore su una lista nuova |
| Docente: trova una riuscita e proponi un seguito | Distingue risultato locale, aiuto e trasferimento, sa esportare il singolo profilo | Nessuna attribuzione di voto implicito o export involontario del gruppo |

Registrare per compito: versione, formato schermo, input, n avvii, n conclusi, n autonomi, tipo di ostacolo, mediana del tempo **solo per i conclusi** e intervallo, n rinunce, decisione. Standardizzare l'aiuto: rileggere, poi indicare il controllo, mai suggerire il risultato. Una prova con pochi partecipanti orienta la revisione; non misura efficacia generale. Non premiare la rapidità a scapito della spiegazione. Se il tempo cala ma peggiora il trasferimento, correggere e riprovare. Riesaminare il lotto dopo ogni mondo, senza usare i 410 controlli come indicatore di apprendimento.
