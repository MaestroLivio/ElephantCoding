# Audit dei contenuti — 90 missioni

**02/12/2026 · Analisi statica, non playtest.** Letti e analizzati tutti i 90 JSON canonici in [data/missions](../../data/missions/), esclusi copie runtime, catalogo di produzione e metadati macOS. Per ogni ID: consegna, metodo richiesto, matematica, obiettivo macchina, soluzione/starter, aiuti, feedback, estensione e casi di test. Per dirimere incongruenze: [editor](../../godot/scripts/ui/program_editor.gd), [simulatore](../../godot/scripts/core/simulator.gd), [schermata](../../godot/scripts/ui/mission_screen.gd) e [runner](../../godot/tests/test_runner.gd). Le note in tabella sono i riscontri prioritari, non certificazioni runtime.

## In sintesi

- **Blocca la pubblicazione come esercizio di debug:** P1-09 e P2-08 non caricano le tessere difettose nella vista effettiva. Si può ancora risolvere la mappa da zero, ma non fare l'esercizio promesso.
- **Blocca la pubblicazione con gli obiettivi attuali:** P2-05 non presenta una riflessione rispetto a P2-02; S2-05 non richiede una matrice; S3-04 non ricostruisce il percorso con BFS; S3-09 insegna una definizione errata di ciclo. Correggere o cambiare esplicitamente l'obiettivo.
- **Il successo macchina non basta a far fede del metodo.** L'oracolo verifica soprattutto risultati finali; non verifica automaticamente proprietà geometriche, generalizzazione o abilità di progettare test. Conservare soluzioni equivalenti; aggiungere prove mirate solo alle proprietà che si intendono valutare.
- **Gran parte dell'impalcatura è seriale:** 66 missioni riusano due terne identiche di aiuti; 90/90 condividono la stessa nota di accessibilità, lo stesso badge dichiarato e la stessa stima di 10 minuti.

**Collegamento al piano:** `CNT-003` copre i due starter; `CNT-004`, `CNT-005`, `CNT-006` e `CNT-007` coprono gli altri quattro blocchi. `DID-001` tratta i riscontri di revisione rimanenti. Una prova Godot successiva ha confermato i due starter invisibili (vedi [stato iniziale](CURRENT_STATE_ANALYSIS.md)); i quattro riscontri disciplinari provengono dal controllo dei dati e dei programmi.

## Come leggere la verifica

**B** = blocco didattico/funzionale rispetto alla consegna dichiarata; **R** = revisione locale raccomandata; **V** = nucleo e riferimento coerenti alla lettura statica, con verifica/miglioria suggerita. Confidenza alta per divergenze direttamente leggibili nei dati/codice; media per efficacia didattica e visibilità concreta lato giocatore. Un **B** non implica che il programma di riferimento non si avvii o che il gioco vada in crash.

Conteggi riproducibili raggruppando i 90 record per testi integrali della terna `hints`, cardinalità di `tests` e presenza di `starter_program`: 45 terne «Osserva la meta…», 21 «Leggi l'obiettivo matematico…»; solo 4 starter non vuoti (P1-09, P2-08, P3-09, P5-09); 76 missioni con 2 fixture, 13 con 3 e una con 7 (198 in totale). Ogni riferimento è già provato separatamente dal runner, oltre al fixture positivo. Otto missioni contengono override. Un negativo con output volutamente incompleto o che termina in errore valida poco della proprietà didattica.

**Semantica comune** ([simulatore, valutazione](../../godot/scripts/core/simulator.gd#L859)): `event_counts` è un **minimo**, `visit_order` una **sottosequenza**, `collect_all`, `activate_all` e `photo_all` verificano presenza, non ordine/esclusività; `trace_closed` controlla il ritorno al primo punto con traccia sufficientemente lunga, non lati, vertici, perimetro o orientamento. Per le missioni a `vars`, [il pannello](../../godot/scripts/ui/mission_screen.gd#L736) espone anche i valori da produrre: nelle missioni solo numeriche assegnare i risultati attesi può bastare (ad esempio S1-05, S2-02, S3-07). Non esigere una forma di codice solo per impedire scorciatoie: meglio variare dati con esiti propri, far prevedere e motivare, oppure dichiarare l'obiettivo come semplice verifica dell'output.

## Registro per missione

### INF — Savana delle Impronte (4–6)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| INF-01 | V | Un simbolo/un passo centrato; nascondere le svolte nel primo esempio, far indicare la casella d'arrivo. |
| INF-02 | V | Due passi e successione; un'inversione di due tessere identiche non mostra l'effetto dell'ordine: esplicitare che qui non cambia, poi provare con tessere diverse. |
| INF-03 | V | La L separa rotazione e traslazione; chiedere in quale direzione è rivolto Nilo appena dopo la svolta. |
| INF-04 | R | Quattro azioni nel riferimento, non il tetto «due o tre comandi» del curricolo se inteso come sequenza; proporre svolta, poi tratta e tocco come due mini-task. |
| INF-05 | R | La sola meta non misura la scelta breve; far contare due percorsi davvero percorribili e non certificare «più corto» dal solo arrivo. |
| INF-06 | R | I tre fiori hanno lo stesso tipo e glifo nel JSON; raccolta non prova l'ordine né il pattern cromatico. Inserire forme/trame A–B–A, chiedere B e verificare la sequenza se obbligatoria. |
| INF-07 | R | Due pause minime, non necessariamente nelle posizioni richieste. Provare due pause consecutive e una pausa extra come negativi; oppure chiamare il ritmo discussione dopo l'arrivo. |
| INF-08 | V | Lateralità rispetto al muso; offrire confronto di due scene speculari o di due viste, mantenendo un riferimento stabile. |
| INF-09 | R | Il testo garantisce [1,2,3], ma l'obiettivo controlla solo quali pietre sono attivate. Testare 2→1→3 e separare ordine di transito da ordine del tocco. |
| INF-10 | R | Sei tessere e più regole, non breve ingresso; dividere il percorso in due svolte e finale, usare la consegna aperta dopo. |

### P1 — Giardino delle Frecce (6–7)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| P1-01 | V | 4 caselle visibili e 4 avanzamenti; far separare la casella di partenza dalle caselle percorse. |
| P1-02 | R | 2+3 non è visibile nel programma piatto; marcare due tratti e confrontare con 1+4 senza esigere una sola scomposizione. |
| P1-03 | V | Quarto di giro più raccolta; aggiungere previsione con freccia di orientamento dopo la rotazione. |
| P1-04 | R | Raccolta e deposito ci sono, ma il goal verifica presenza, non ordine. Provare deposito senza semi e scambio PRENDI/DEPOSITA, contando l'effetto effettivo. |
| P1-05 | R | Otto tessere identiche non misurano il raggruppamento; aggiungere un segno/fascetta dopo la quinta e una variante 4+4. |
| P1-06 | R | Riferimento e consegna hanno 5 azioni, feedback/estensione parlano di 4; distinguere il primo AVANTI dalle due coppie DESTRA–AVANTI. |
| P1-07 | R | Tre attivazioni, ma nessun controllo dell'ordine; alternanza di azioni ≠ classificazione delle forme. Dare due forme distinguibili senza colore. |
| P1-08 | R | Nel JSON ci sono le due porte etichettate, non i gruppi di gettoni come entità. Mostrare 6 e 9 in gruppi leggibili e scambiarli in un caso di trasferimento. |
| P1-09 | **B** | Starter assente nella vista a tessere; inoltre il riferimento non è una sola sostituzione del starter DSL (cambia la sequenza, `AVANTI 2` compreso). Fornire 7 tessere con un'unica svolta errata o riscrivere il compito. |
| P1-10 | V | Arrivo e due attivazioni rappresentati; chiedere di spiegare in quali caselle cambiare azione prima del replay. |

### P2 — Officina dei Fili (7–8)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| P2-01 | V | Quattro elementi in fila; usare un filo reale/stampabile come alternativa e chiedere cosa cambia togliendo una perla. |
| P2-02 | R | L coerente nel riferimento, ma i colori detti non coincidono con la palette statica (svolte blu, AVANTI teal); basare la consegna sui simboli, oltre al colore. |
| P2-03 | R | Non ci sono due fili precompilati nei dati: mostrare due strisce 3 e 5 o dichiarare confronto fuori schermo. |
| P2-04 | R | Sono 5 istruzioni e non 4; distinguere tessera iniziale e gruppo di due ripetuto. Mostrare programma disteso e raggruppato. |
| P2-05 | **B** | Stesso spawn N, stesse coordinate (2,1) e identico programma di P2-02; nessuna riflessione. Spostare lo spawn al centro e specchiare X, con svolta opposta, oppure togliere l'obiettivo di simmetria. |
| P2-06 | R | La meta non assegna il «badge efficienza» promesso (la UI assegna il badge della missione); confrontare esplicitamente due stringhe per tessere, distanze e rotazioni. |
| P2-07 | R | Il solo arrivo non certifica due gruppi da cinque; l'estensione richiede una clip non offerta dal JSON. Consentire RIPETI o proporre raggruppamento fisico. |
| P2-08 | **B** | Starter non caricato nelle tessere. Il riferimento ha sette azioni e lo starter cinque: preparare una versione a sei tessere con una svolta errata e una mancante, o aggiornare la consegna; verificare la riparazione nel grafico. |
| P2-09 | R | Apertura e tocco non provano precondizione o concatenazione. Bloccare realmente la seconda interazione fino all'apertura o etichettare il confronto come osservazione. |
| P2-10 | R | Tre AVANTI e TOCCA non dimostrano modularità o multipli; preferire due segmenti ripetibili o un cartellino stampabile da spiegare. |

### P3 — Borgo dei Comandi (8–9)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| P3-01 | R | L'estensione cambia un 3 non presente nel riferimento (tre AVANTI 1). Dare anche `AVANTI 3` come esempio lavorato, quindi modificare. |
| P3-02 | V | Svolta e distanza coerenti; usare versione con righe e con punto e virgola, chiedendo quale segmento viene eseguito per primo. |
| P3-03 | R | Corridoio verifica l'arrivo, non i gruppi; mostrare esplicitamente tre gruppi di 2 e due di 3 con lo stesso totale. |
| P3-04 | R | Tre lati in riferimento, non nel predicato di arrivo; rappresentare i tre segmenti e accettare codici equivalenti se il focus è la traccia. |
| P3-05 | V | Tre foto in posizioni distinte, buon contrasto con spostamento compresso; se «nessun duplicato» è requisito, aggiungere un negativo per la foto extra. |
| P3-06 | R | Qualunque traccia chiusa può soddisfare il predicato: non garantisce quadrato, lato 3 o orientamento finale. Chiedere di indicare i quattro lati uguali e il perimetro. |
| P3-07 | R | Il goal non confronta due programmi o direzioni; fare due replay affiancati e chiedere un caso in cui stessi arrivo e direzione non bastano. |
| P3-08 | R | L'estensione usa il glifo tipografico × in codice; pubblicare la forma DSL con * e una meta a sei caselle per confrontare somma/prodotto. |
| P3-09 | V | Starter testuale con errori concreti; separare in due prove il separatore mancante e la parentesi graffa, poi una terza con sintassi valida ma rotta errata. |
| P3-10 | R | I tre saluti compaiono nel riferimento/testo ma non nel goal. Richiedere la sequenza di eventi se centrale, oppure presentarla come estensione. |

### P4 — Isola Cartesiana (9–10)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| P4-01 | V | Coppia (2,1) concreta; chiedere di distinguere origine, coordinata X e coordinata Y sulla vista fissa. |
| P4-02 | R | Solo arrivo: non prova «prima X». Aggiungere la tappa (3,0) sul tracciato e confrontarla con (0,2). |
| P4-03 | R | Due algoritmi previsti, uno solo nella fixture positiva. Testare entrambi e mostrare perché un blocco può distinguerli. |
| P4-04 | V | Sottosequenza dei quattro vertici pertinente; chiarire se altre tappe sono ammesse e che la figura non è ancora chiusa. |
| P4-05 | R | Traccia chiusa ≠ rettangolo 4×2 o 12 unità. Testare un giro chiuso diverso e distinguere misurazione e disegno. |
| P4-06 | R | Scambio rappresentato nel goal di visita; «bandiere posizionate» non è un'azione richiesta. Mostrare asse x=y e includere un punto fisso. |
| P4-07 | V | Tappe ordinate; aggiungere una tabella A–D leggibile e far calcolare una lunghezza in celle prima dell'esecuzione. |
| P4-08 | V | Ostacolo reale nei dati e deviazione; test negativo con rotta diretta, secondo positivo per un altro aggiramento valido. |
| P4-09 | R | Il valore di scala non è verificato dall'arrivo. Far completare «5 celle × 2 m/cella = 10 m» e variare scala senza cambiare la rotta. |
| P4-10 | R | Solo chiusura/arrivo, non quadrilatero richiesto; l'aiuto generico raccomanda VAI A e chiama «destinazione» (2,4), invece di TRACCIA/CHIUDI con ritorno ad A. |

### P5 — Centro di Ricerca (10–11)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| P5-01 | V | Due tappe ordinate con segni diversi; quotare i quattro quadranti e far classificare anche un punto su un asse. |
| P5-02 | V | Spostamento relativo ben delimitato; confrontare partenza, delta e arrivo prima di cambiare l'origine di partenza. |
| P5-03 | R | Goal raccolta + totale, ma non un aggiornamento a ogni raccolta. Visualizzare la sequenza 0→4 e variare numero di casse. |
| P5-04 | R | Valore iniziale 3: APRI incondizionato può far fede del risultato. Provare acqua 1, 2, 3 con esito distinto per i due rami. |
| P5-05 | R | Buona occasione di bordo (>20); la variante sotto soglia attende un fallimento globale, non certifica RICARICA. Test positivo per batteria 20 e ricarica. |
| P5-06 | R | Titolo «Finché il vaso è pieno» inverte la condizione; «finché manca acqua». Partire da 5 per mostrare zero iterazioni, poi da 4 e 2. |
| P5-07 | R | Introduce liste/PER OGNI prima di S2; prefornire tabella e una riga di starter, facendo modificare una sola coordinata. |
| P5-08 | V | Procedura nominale come anticipo di S1; confrontare chiamata, corpo ed effetti, senza usare i passi come misura della lunghezza del testo. |
| P5-09 | R | Starter incrementa di 2 sia x sia y: x=6 e y=4, non (4,2) come consegna (anche se quel punto compare nel negativo). Far coincidere difetto, previsione e negativo. |
| P5-10 | R | Il riferimento ha chiamate parametriche, ma nessun ciclo; goal non controlla energia intermedia. Lasciare un ponte verso S1 o fornire due fasi e un caso sotto budget. |

### S1 — Cittadella delle Funzioni (11–12)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| S1-01 | R | Il parametro è una coordinata x, non un codice/id d'apertura. Rinominare la consegna e aggiungere un quarto ingresso per evidenziare riuso. |
| S1-02 | R | Un solo caso vero/vero, senza negazioni nel riferimento. Dare tutte e quattro le combinazioni E/O e un caso batteria=30. |
| S1-03 | R | 4×2 insegna gruppi uguali, non potenze; cambiare titolo o aggiungere un'attività distinta su 2³ come prodotto di tre 2. |
| S1-04 | V | Attesa sul sensore a tick discreti; prevedere caso già aperto e caso che non apre, distinguendo tempo simulato e velocità dell'allievo. |
| S1-05 | R | Le tre aree sono corrette ma valori scritti a mano passano; usare dimensioni nuove, rettangoli disegnati e unità quadrate. |
| S1-06 | R | Quattro condizioni indipendenti sui dati fissati; non una funzione generale di classificazione. Aggiungere assi/origine e un classificatore riusabile. |
| S1-07 | R | 50, −1, 101 utili ma non verificano intervallo chiuso: includere 0 e 100 e chiedere quale ramo li accetta. |
| S1-08 | R | Il goal controlla 25 attivazioni, non «una volta ciascuna» né ordine per riga. Mostrare indici e verificare duplicati solo se centrali. |
| S1-09 | R | Nessuno starter difettoso né assert nel riferimento. Fornire una funzione senza ASS da riparare con input invertito e zero. |
| S1-10 | R | Buon esempio composto con override fuori intervallo; «ogni funzione testata» non è proprietà del goal. Far progettare almeno un caso valido e uno limite, separato dal tour. |

### S2 — Arcipelago degli Algoritmi (12–13)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| S2-01 | R | `PER OGNI` usa il valore ma non l'indice. Se indice zero è obiettivo, farlo leggere/marcare in tabella e confrontare i due cicli. |
| S2-02 | R | Media corretta ma 10 letterale basta; usare campioni di lunghezza diversa, chiedere denominatore e gestire lista vuota come estensione. |
| S2-03 | V | Scala per lista e coppie coerenti; rendere la scala 1/2 attività da tavolo se la vista non rende punti frazionari. |
| S2-04 | R | Goal richiede indice **e** valore, feedback dice «o». Aggiungere pari merito e chiarire prima/ultima occorrenza. |
| S2-05 | **B** | Non esiste matrice booleana nei dati iniziali, solo ostacoli; il riferimento è un itinerario fisso. Rinominare come percorso per tappe o fornire matrice + attività vera sui vicini. |
| S2-06 | R | Test a 75% controlla mancato successo globale rispetto al goal «ricarica=true», non una segnalazione riuscita. Aggiungere il bordo 70% e il ramo opposto con proprio oracolo. |
| S2-07 | R | L'array ordinato fisso può essere sostituito direttamente. Verificare anche multinsieme e comportamento con duplicati, casi già ordinati e altre lunghezze. |
| S2-08 | R | Filtro e ottimo coerenti; testare budget senza soluzioni, uguaglianza al vincolo e parità, evitando sentinella 999 se si generalizza. |
| S2-09 | R | NULLO ≠ 0 spiegato bene, ma nessuno starter difettoso, allerta o caso tutto mancante. Trattare lista vuota prima della divisione e separare valore/qualità. |
| S2-10 | R | Tre navi e vincoli ci sono; il riferimento non usa matrice, ricerca o cicli annidati. Potare la consegna o introdurre sottoproblemi realmente verificabili. |

### S3 — Metropoli dei Sistemi (13–14)

| ID | Esito | Riscontro → intervento |
| --- | --- | --- |
| S3-01 | R | La chiusura usa CHIUDI anche per terminare il moto; esplicitare tabella delle transizioni, direzione e significato di fine movimento; provare ciclo completo e sequenza illegale. |
| S3-02 | R | Il centro è liberato nello stesso tick, quindi il ramo collisione non è raggiunto dal calendario dato. Dare due richieste concorrenti e durata >1 o insegnare semplicemente parità/periodicità. |
| S3-03 | R | I dati e i conti sono coerenti per un grafo semplice non orientato, ma goal non verifica coincidenza con la vista; nel JSON sono presenti nodi, non entità-arco. Dichiarare convenzione e aggiungere diagramma o ridurre la promessa. |
| S3-04 | **B** | BFS a coda calcola la distanza, ma il riferimento non salva predecessori e percorre waypoint fissi indipendenti dalla ricerca. Insegnare prima solo distanza oppure ricostruire il percorso, con mappe nuove e nessuna rotta codificata a mano. |
| S3-05 | R | Funzione punteggio concreta, ma solo un dataset attesta la scelta. Aggiungere parità, inversione dei pesi e spiegazione del compromesso. |
| S3-06 | R | Turni e abbinamenti sono prefissati, nessun input concorrente: è un modello di prenotazione, non scheduling autonomo. Aggiungere risorsa contesa e due piani da confrontare. |
| S3-07 | R | Calcola lato², ma non misura tempo, memoria, visite o grafico. Rendere esplicita la differenza tra dimensione dell'input e lavoro, poi raccogliere un contatore reale. |
| S3-08 | R | Il riferimento esegue otto esempi predefiniti; l'alunno non progetta proprietà. Far aggiungere un caso che distingue una versione difettosa e una proprietà (es. simmetria). |
| S3-09 | **B** | Definizione e algoritmo riconoscono solo autoriferimenti e cicli di due nodi; A→B→C→A passa. `regressione_ok` non esegue test di regressione. Rinominare come «cicli di lunghezza 1 o 2» o usare rilevamento generale con verticale di test. |
| S3-10 | R | Le verifiche riguardano la distanza; collisioni è una costante e COMPLETATA è assegnato comunque. Rendere stati e soglia energetica osservabili, aggiungere consegna fuori budget e rubricare progettazione/presentazione a parte. |

## Criteri proposti per chiudere i blocchi

1. **P1-09/P2-08:** smoke UI apre il livello con starter modificabile nella vista grafica; il difetto fallisce per il motivo scritto; sostituzione/aggiunta prevista porta al successo; restart/reset dichiara se conserva o ripristina le tessere. In `ProgramEditor.set_mission` sono inizializzati `blocks=[]`, tab `blocks`, e il testo dello starter viene scritto soltanto nel tab testuale nascosto.
2. **P2-05:** confronto P2-02/P2-05 mostra due tracce speculari e svolte opposte; la vecchia soluzione non vince nella seconda scena.
3. **S2-05/S3-04:** i dati della mappa arrivano all'algoritmo; per BFS testare percorso alternativo minimo, blocco e meta irraggiungibile. Le quattro fixture `oracle_*` controllano esiti su mappe variate oltre alla base: utili per la distanza, non dimostrano che lo stesso riferimento generi e percorra la rotta per tutte le mappe. Consentire qualunque percorso minimo valido, non una sola sottosequenza predecisa, se quello è l'obiettivo.
4. **S3-09:** grafi aciclici, autociclo, ciclo a due, a tre e ramo disconnesso; distinguere relazione di dipendenza da regressione di comportamento. Se si conserva l'esercizio breve, specificare e testare solo dipendenze reciproche dirette.
5. **Negativi mirati e positivi diversi:** per ogni proprietà didattica critica un controesempio plausibile che soddisfa il resto, e almeno una seconda soluzione o un secondo input con proprio oracolo. Controllare il motivo del fallimento per distinguere errore di sintassi, runtime e criterio. Fare i fix nella [pipeline sorgente](../../tools/content/generate_missions.py) / [catalogo](../../data/missions/source_catalog.json), poi rigenerare, sincronizzare dati runtime e voce ove pertinente, e verificare su build; non correggere solo le copie generate.

## What We Don't Know — Cosa resta da verificare

Non sono stati eseguiti gioco, build o test headless; le incongruenze qui sopra derivano dalla lettura dei dati e del codice. Non sappiamo quali proprietà emergano visivamente o oralmente nel contesto della classe, né quanto i ragazzi usino le scorciatoie. Prima di dichiarare un task bloccato su tutte le piattaforme, confermare i due starter su dispositivo, i rendering di gettoni/perle/grafi e la possibilità di provare le estensioni dal laboratorio. Per età, feedback, gamification e pilotaggio: [audit pedagogico](PEDAGOGICAL_AUDIT.md).
