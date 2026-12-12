# Progetto grafico e funzionale · dalla scena all'azione

[Diagnosi e priorità](README.md) · [Esercizi per mondo](MISSIONI.md)

**Principio guida:** la scenografia deve permettere di prevedere ciò che farà Nilo. Se coprendo un elemento l'esercizio si capisce meglio, toglierlo dal campo operativo. Se coprendolo si perde l'informazione essenziale, renderlo leggibile anche a distanza e nel campo testuale. Conservare il personaggio, la palette scura dei pannelli, le tessere e la possibilità di esplorare.

## 1. Percorso completo: cosa togliere, cosa mettere al suo posto

Le immagini collegate sono catture reali del 12 dicembre; le composizioni in caratteri sono proposte. I giudizi di leggibilità sono ispezioni visive, non misure strumentali.

### Entrata e scelta

| Vista e osservazione | Riduzione | Sostituzione e prova |
|---|---|---|
| Menu: profilo, Gioca, Officina, area docente, impostazioni, crediti e uscita convivono con un diorama | Tenere una sola azione primaria e una secondaria. Togliere slogan ripetuti e l'uscita dove non produce un'azione utile | Prima volta «Scegli un mondo», poi «Riprendi · titolo», con «Tutti i mondi» sempre raggiungibile. Mostrare profilo attivo prima di riprendere. Se cambia profilo, cambiare destinazione |
| [Mondi](02_worlds.png): `0/10` due volte nella stessa carta; prima fila parzialmente fuori vista nello scatto | Un solo conteggio vicino alla barra. Evitare nove pulsanti con lo stesso nome isolato | Carta azionabile «Entra nel Giardino delle Frecce», icona del concetto, una frase. Verificare su primo accesso che titolo e azione della carta a fuoco siano entrambi visibili; al ritorno conservare lo scorrimento |
| [Hub piccolo](03_hub.png) e [grande ridotto](hubwide.png): dieci portali con codici; il suggerimento in verticale spinge le schede oltre il bordo | Evitare che la mappa e una lista invisibile siano due percorsi concorrenti | Una riga «Continua: titolo» + schede visibili, modalità «Esplora la piazza» facoltativa. ID secondari. Non richiedere joystick o destrezza per scegliere |

![Nel Giardino il suggerimento è spezzato in singole lettere e le schede non sono visibili nella fascia inferiore.](03_hub.png)

**U1, riproduzione e correzione.** Aprire il Giardino con profilo vuoto e suggerimenti di ripasso disattivati: [il selettore](../../godot/scripts/core/learning_evidence.gd#L6) offre comunque la prima incompleta. Nella [fascia](../../godot/scripts/ui/hub_screen.gd#L126) alta 150 unità, lo scorrimento chiede almeno 110 e la separazione 6: restano al massimo 34 per intestazione, testo e margini. La label a capo nell'intestazione è il primo elemento da misurare, non una causa già isolata. Registrare rettangoli effettivi di fascia, testo, scorrimento e pulsante attivo; verificare anche la larghezza assegnata.

1. Assegnare al suggerimento lo spazio residuo, limitare l'anteprima a una riga e portare la motivazione completa in «Perché?», raggiungibile da tastiera. Con spazio insufficiente spostarla sopra le schede, ricalcolando altezza e area sicura della camera.
2. Scegliere una sola fonte per proposta, evidenziazione e focus: rientro esplicito > ultima scheda pertinente > suggerimento > prima. Oggi la prima incompleta evidenziata può differire dal ripasso e dalla scheda iniziale. Il ripasso non deve togliere accesso al seguito.
3. Testare profilo vuoto, prima incompleta numero 8, ripasso della 2, tutte completate, ritorno dalla 10. Criterio: pulsante attivo interamente entro l'area visibile, titolo leggibile, nessun focus nascosto, scorrimento senza trascinamento obbligatorio. Provare anche titolo lungo e dimensioni maggiorate.

### Missione e conclusione

| Evidenza | Rischio da verificare | Proposta |
|---|---|---|
| [INF-01](04c_mission_inf.png): 80 celle e 8 comandi per un solo passo; il testo descrive anche il pulsante | Il bambino cerca la farfalla in una distesa vuota, prova comandi casuali | Inquadrare due celle attive; se si restringe davvero la griglia, allineare simulatore e vista. Sagoma, freccia avanti, Vai, annulla. Leggi codice e camera in «Altri strumenti» |
| [P1-01](04_mission_icons.png): 14 comandi fra cui diverse azioni su oggetti non presenti | Cercare l'azione prevale sul conteggio | Avanti e regolatore di quantità, due svolte in seconda battuta; «Tutti» persistente per esplorare. Mostrare i gruppi di celle dopo la previsione |
| [P1-08](P1-08.png): il 6 manca e meta, porta e attivatore coincidono | Nessun vero confronto | Due archi identici con numeri su fondo opaco, stessa luminosità, nessuna spunta prima della scelta. Etichette spaziali nel campo testuale |
| [S1-01](07_mission_text.png): esempio segnaposto di movimento e foto, pannello diagnostico vuoto e 13 scorciatoie | Lo spazio per scrivere si restringe, manca l'esempio pertinente | Esempio minimo sul parametro, non soluzione completa. Tre inserimenti contestuali, tutti gli altri a richiesta. Diagnostica dopo il primo passo |
| [Successo](06_mission_success.png): finestra grigia al centro, cinque pulsanti, oltre allo stato e al sottotitolo | Si perde il percorso mentre si deve spiegarlo | Scheda non coprente: evidenza, una domanda, «Avanti» e «Rivedi». Variante espandibile; mantenere Mondo nella barra, modifica nell'editor. Ultima missione: riepilogo al posto di Avanti |
| [Officina](08_lab.png): elenco comandi e promemoria ripetono parte delle stesse voci | Due repertori da consultare prima di iniziare | Un'unica libreria: nome, spiegazione ed esempio inseribile. Scenari con miniatura e domanda opzionale. Distinguere ripristino del campo da cancellazione del programma; annullare il cambio di scenario |

**Lessico:** «Gioca» al menu, «Esegui» o «Vai» nell'editor, «Rivedi» per il replay, «Ripeti» soltanto per il ciclo. «Un passo» deve specificare se avanza di un evento, di una cella o di una riga; descrivere l'evento reale. Dopo un errore mantenere programma, riga, ultimo stato valido e una sola domanda. Esempio: «Davanti c'è un muro. Quale svolta lascia libera la prossima casella?». Non attribuire una causa certa se è noto solo l'obiettivo mancato.

### Impostazioni, docente e continuità

- [Impostazioni](09_settings.png): «Voce narrante» può essere attiva con sintesi disattivata e nessun clip. [Il codice](../../godot/scripts/core/narration.gd#L27) tenta la sintesi solo su opzione. Riunire le due scelte in «Lettura: spenta / voce del dispositivo / registrazione disponibile», con prova, esito e sottotitoli indipendenti. Nessuna attivazione di servizi esterni; se non c'è voce locale, pittogramma + testo persistente. Nascondere il volume inattivo o spiegarlo.
- Suddividere in «Lettura», «Vista e movimento», «Profilo e dati». Mostrare anteprima di testo e pulsante prima di applicare. Verificare le dimensioni locali oltre al font globale; controllare testo e campo dopo il filtro di contrasto. Offrire ripristino delle sole preferenze, distinto dalla cancellazione dei progressi.
- [Docente](10_teacher.png): «Panoramica della classe» presenta il singolo profilo, 90 righe e abbreviazioni. Rinominare «Progressi di [profilo]». Filtri mondo, iniziati, completati, ripasso, confronto su nuovi dati; indicare quanti risultati. Aprire il dettaglio su richiesta: obiettivo, ultima evidenza, domanda, assegna una variante. Non fare graduatorie. Espandere `t` e `a` in parole.
- L'indicatore di un completamento su 90 appare visivamente più ampio dell'1%: misurare il riempimento minimo agli estremi prima di cambiare il disegno. Tenere il numero esatto; sotto il minimo leggibile, usare una tacca e non una frazione fuorviante.
- Profilo: anteprima di import con conflitti e azioni esplicite; tenere separati «Esporta questo profilo» e «Backup del gruppo». Demo con etichetta permanente «Non salva». Nei crediti mantenere attribuzioni consultabili offline e licenze complete; spostare versione e dettagli tecnici in Informazioni, non nel compito.

## 2. Tre composizioni, un solo editor

**A · Scoperta INF–P2.** Il programma inizia vicino alla tavolozza; evitare un grande pannello quasi vuoto. Nelle perline, forma e posizione codificano l'ordine: [oggi](../../godot/scripts/ui/program_editor.gd#L186) icone e perline entrano entrambe in modalità grafica. Differenziare la rappresentazione senza duplicare la logica.

```text
‹ Mondo     Apri la porta col numero più grande        Ascolta   Aiuto
┌ Il mio programma ─────┐  ┌ Campo ────────────────────────────────┐
│ 1 Avanti · 2          │  │ [6]                                  │
│ 2 …                   │  │  ·                                   │
│ Annulla   Altri       │  │ Nilo →   ·   [9]                     │
│ Avanti  Gira  Apri    │  │ Dove vuoi andare?                    │
└ Vai      Un passo ────┘  └ Campo testuale        Altre viste ────┘
```

Le celle intermedie restano percorribili; schema non in scala. «Gira» espone destra e sinistra senza gesto nascosto. Il comando attivo ha icona, nome e cornice. Mai sottrarre Campo testuale o aiuto per guadagnare spazio.

**B · Spazio P3–P5.** Due colonne regolabili; consegna sopra, editor a sinistra, campo a destra. Sotto il campo alternare «Obiettivo», «Traccia», «Aiuto», non tre pannelli simultanei. Con una coordinata selezionata: guide tratteggiate alla scala X e Y, punto e coppia ordinata anche in testo. Separare le coordinate della griglia dalla direzione relativa del muso.

**C · Dati S1–S3.** Scegliere in base alla missione, non all'età. S3-04 richiede mappa e coda, S2-02 richiede tabella, S1-01 conserva la scena. Se lo spazio manca, cambiare vista senza perdere posizione nel codice.

```text
‹ Mondo    Calcola la media di letture, anche se cambia la lista
Programma                             Dati     | Passi | Aiuto
1  IMPOSTA somma = 0                  letture  [8, 10, 12, 9, 11]
2  PER OGNI v IN letture {            indice    valore   somma   n
3    …                                0         8        8       1
4  }                                  1         10       18      2
Esegui    Un passo    Ricomincia       Che cosa cambia alla riga 3?
```

Esempio a metà esecuzione: `n` è il numero di elementi visitati, distinguere contatore della vista da variabile del programma. Nessuna anticipazione delle righe future. Mostrare assegnazioni, indici, inserimenti, rimozioni e ramo valutato dagli eventi effettivi; se l'informazione manca, estendere prima la traccia. Per liste lunghe, mostrare una finestra intorno all'indice senza copiare ogni volta l'intera lista.

**Misure da prototipare sul risultato renderizzato:** bersaglio principale 48×48 px, 56×56 per i piccoli, distanza 8, testo operativo 18–22 px, secondario almeno 16; verificare sul dispositivo, non soltanto nelle unità interne. ≥4,5:1 per il testo normale e ≥3:1 per bordi funzionali e focus; misurare anche sugli sfondi più chiari. Sotto 1100 px effettivi preferire due regioni; sotto 800 passare a «Campo / Programma» con azione e sintesi persistenti. Con zoom 200% far scorrere i contenuti, non rimpicciolire l'intero gioco. Ordine da tastiera: consegna, editor, esecuzione, campo, aiuto, uscita; scorciatoia per saltare la tavolozza. Ripristinare il focus al controllo di origine e renderlo visibile dopo ogni cambio. Provare lettore di schermo reale: l'esistenza del campo testuale non ne certifica la lettura.

## 3. Modelli tridimensionali: specifica di produzione

![La pista speculare ha cinque colonne; Nilo visto da dietro occupa gran parte della cella e non è disegnato l'asse.](P2-05.png)

### Nilo come indicatore di direzione

Il [modello attuale](../../godot/scripts/game/nilo.gd#L73) ha già orecchie, occhi, zanne, proboscide segmentata, sciarpa e zaino. Il problema da risolvere è la lettura dall'alto: nello [scatto S3-04](S3-04.png) il muso è prossimo al blocco, in P2-05 dorso e testa hanno alte luci poco separate. Non aggiungere accessori prima di verificare la silhouette.

1. **Forma:** mantenere il profilo tondeggiante, separare testa e tronco mediante due valori tonali, allargare la base delle orecchie, dare alla proboscide una curva continua e un'estremità più scura. Arancio dello zaino solo sul retro. Preparare viste davanti, dietro, fianco e dall'alto con stessa scala.
2. **Scala:** radice al centro della cella sul terreno; corpo entro circa il 75% della larghezza proiettata utile nella vista didattica. Ridurre dettaglio, non aumentare la sagoma quando il campo è grande. Marcatore a cuneo esterno al corpo ma interno alla cella; direzione descritta anche come testo. Non indicare in anticipo il percorso corretto.
3. **Movimento:** posa neutra stabile; rotazione sul centro, poi traslazione, poi appoggio; zaino e ombra seguono il corpo. Piccolo gesto della proboscide per raccolta e attivazione, senza nascondere la cella. Nessuna rotazione celebrativa che lasci ambiguo l'orientamento finale. Con movimento ridotto passare direttamente alla posa finale e mantenere il segno statico dell'azione.
4. **Due livelli di dettaglio:** vista ravvicinata con occhi e articolazioni; vista lontana senza unghie, riflessi minuti o cinghie separate. Riutilizzare materiali e aggregare le parti rigide, mantenendo separati testa, proboscide e arti mobili. Provare a 24, 40 e 64 px proiettati; se il modello a 24 px è illeggibile passare a pedina con cuneo. Evitare cambi di dettaglio durante un passo.
5. **Approvazione:** foglio di 4 orientamenti × 3 scale × 3 fondi, anche in scala di grigi. Verificare con Nilo fermo, su un oggetto, col bordo alle spalle e vicino a un muro. Dopo ogni passo posizione e direzione devono coincidere con il simulatore e con la descrizione testuale.

### Oggetti: distinguere verbo e stato

In [world_builder.gd](../../godot/scripts/game/world_builder.gd#L233) `activate` e `target` condividono la geometria. Il nome dato al bersaglio non lo trasforma in farfalla o serra. Separare il **ruolo logico** dalla **forma visiva**: per esempio una porta è una sola figura con azione e destinazione, non due oggetti compenetrati. Usare un catalogo chiuso di forme locali, una sagoma di riserva e una descrizione accessibile per ogni stato.

| Ruolo | Aspetto iniziale | Risposta e stato persistente |
|---|---|---|
| Partenza / arrivo | Impronta incisa / arco o bandierina con bordo doppio | Nei giri chiusi segno unico «Partenza e arrivo»; quando Nilo lo copre resta il contorno |
| Raccogliere | Oggetto pieno con profilo riconoscibile: fiore, seme, cassa | Sagoma vuota sul suolo e icona nello zaino, contatore aggiornato; al reset ripristinare entrambi |
| Attivare | Leva inclinata, lanterna spenta o porta chiusa | Leva abbassata, segno inciso, porta aperta. Forma diversa anche senza luce o suono |
| Fotografare | Soggetto visibile con mirino ai quattro angoli | Miniatura contrassegnata e conteggio per soggetti distinti |
| Blocco / strada | Roccia bassa con tratteggio / lastra piana | A contatto bordo statico e direzione impedita. Mai lo stesso giallo del bersaglio come unico indizio |

Regola per le scritte: una sola etichetta per cella, priorità oggetto richiesto > numero > descrizione generica. Su collisione spostare il dettaglio nella legenda. Non sovrapporre «META» al nome. Al posto del taglio netto oltre 12 entità usare sintesi e dettaglio al focus: [S1-08](S1-08.png) ha 25 leve e una coperta da Nilo. Affiancare totale, riga/colonna e stato sotto il personaggio.

## 4. Scenografie: nove luoghi con una funzione diversa

La [costruzione attuale](../../godot/scripts/game/world_builder.gd#L294) usa lo stesso ramo per acacia e albero; il menu estrae oggetti di temi diversi. Usare una composizione stabile da libro illustrato: piano utile opaco, bordo basso, un punto di riferimento laterale e sfondo meno saturo. Evitare decorazioni che sembrino bersagli. Variare il paesaggio solo ai margini; durante le prove mantenere identiche le posizioni. Le ambientazioni dei problemi astratti possono restare nella cornice o nell'hub.

| Mondo | Kit minimo e identità | Strumento didattico, elemento da eliminare |
|---|---|---|
| Savana | Acacia piatta, ciuffi bassi, ocra e salvia, farfalla ad ali larghe | Orme per il conteggio; niente foresta o griglia completa per il primo passo |
| Giardino | Serra, aiuole in gruppi di cinque, cancelli numerati, verde smorzato | Targhe ad alto contrasto; evitare punto luminoso generico e indicazione anticipata della scelta |
| Officina | Rocchetto, binario, pinza; lilla e grafite | Filo, coppie e asse di riflessione; togliere gli ingranaggi che entrano sotto la barra |
| Borgo | Case basse, mulino e tre torri con tetti riconoscibili | Archi per i gruppi di comandi; niente facciate alte in primo piano |
| Isola | Molo di origine, due boe diverse per X e Y, oceano desaturato | Assi graduati, diagonale opzionale; evitare ciano dominante e palme sui numeri [P4-06](P4-06.png) |
| Centro | Serbatoio, indicatore graduato, ponte e batteria | Livelli/soglie collegati ai valori reali; evitare antenne puramente decorative sul campo |
| Cittadella | Archi modulari, cortile a lastre, torre sezionata | Parametri sugli ingressi; nelle matrici sostituire oggetti alti con piastre |
| Arcipelago | Banchina, barca e cassette numerate solo dove si naviga | Tabella o lista in primo piano per le medie: togliere il [mare di celle vuote](S2-02.png) |
| Metropoli | Isolati bassi, stazioni collegate e ponte mobile | Diagramma di stati, grafo o coda; nascondere torri e ombre che attraversano il piano di ricerca |

**Camera e luce.** Prima confrontare sullo stesso fotogramma il campo senza luci aggiuntive, con sola luce principale e con riempimento. [La scena](../../godot/scripts/game/world_builder.gd#L98) ha ambiente, sole e seconda luce: non attribuire le zone bianche a una sola causa senza confronto. Ridurre prima riflessi ed emissioni degli elementi chiari. Ombre corte, mai assimilabili a celle bloccate. Provare vista zenitale per coordinate e matrici, obliqua fissa per il percorso, camera libera solo a richiesta. Ricalcolare l'area utile a ogni pannello; non spostare automaticamente la camera mentre si legge un errore. Verificare i quattro angoli, la cella più lontana e l'ombra di Nilo, anche a pannelli chiusi.

## 5. Ottimizzazione verificabile

Per una griglia 10×8 [il costruttore](../../godot/scripts/game/world_builder.gd#L157) crea 80 tasselli, 20 linee e 4 bordi: **104 elementi** prima di Nilo, oggetti e decorazioni. Non sono necessariamente 104 chiamate di disegno. Misurare prima di aggregare. L'obiettivo è rendere il compito chiaro anche su dispositivi scolastici, senza sacrificare indicatori o feedback.

| Passo | Misura e modifica isolata | Decisione |
|---|---|---|
| 1. Baseline | Stessa macchina, alimentazione, versione, dimensione e camera; 3 avvii a freddo e 5 a caldo. Su Web distinguere trasferimento, preparazione e primo input accettato | Registrare mediana e intervallo, non usare il tempo headless come tempo al menu |
| 2. Carico | INF-01, P5-01, S1-08, S2-02, S3-04: 10 s di assestamento e 60 s di replay ripetibile, tre sessioni. Rilevare tempo per fotogramma, p95, memoria, oggetti e chiamate di disegno | Target iniziale p95 ≤33,3 ms sul profilo leggero; riportare anche picchi e pause. Se manca il dispositivo, segnare non misurato |
| 3. Geometria | Confrontare griglia unica con linee integrate, riuso di tasselli e materiali, poi decorazioni raggruppate. Separare selezione logica e aspetto | Tenere la soluzione più semplice a parità di prestazioni. Nessuna deriva della cella evidenziata o perdita di contrasto |
| 4. Scena leggera | Disattivare nell'ordine: fondali mobili, ombre decorative, dettagli secondari, ombre dinamiche. Conservare contatto, direzione, percorso e forme | Prova manuale della stessa missione con entrambi i profili. Rifiutare ottimizzazioni che cancellano informazioni |
| 5. Durata | Venti cicli hub→missione→replay→hub, profilo sintetico; registrare memoria dopo stabilizzazione, numero di nodi e comandi duplicati | Investigare crescita continua o >10% tra quinto e ventesimo ciclo; verificare rilascio, non concludere perdita dalla sola RAM |
| 6. Distribuzione | Confrontare peso compresso, risorse effettivamente trasferite e offline dopo aggiornamento. Budget proposto +10% rispetto allo ZIP Web 0.2.0 da 10.787.714 byte | Se si supera il budget, rivedere texture e dati duplicati; niente risorse obbligatorie da CDN. Conservare licenze |

### Matrice minima per chiudere il lavoro

- **Schermi**: 1024×768 verificando anche le bande, 1280×720, 1366×768, 1600×900, tablet orizzontale, LIM reale. Verificare almeno una volta display stretto e zoom 200%. Annotare dimensioni effettive e non solo richieste.
- **Interazione**: mouse, solo tastiera, touch, lettore di schermo, audio assente, contrasto elevato, movimento ridotto. Percorso comune: entra, scegli, inserisci, sbaglia, correggi, rivedi e torna. Ogni azione critica deve avere alternativa non gestuale.
- **Campioni per regressione visiva**: profilo nuovo e attivo, stato vuoto, errore di sintassi, ostacolo, obiettivo parziale, successo, ultimo livello, import invalido. Confrontare le aree dei controlli, non l'intera immagine animata pixel per pixel.
- **Sistemi**: macOS, Windows e Linux nativi, Android fisico, Web in almeno due motori di browser, macchina da 4 e 6 GB. Annotare esito per combinazione effettivamente provata. Una sessione in emulatore non sostituisce tablet e LIM.
- **Accettazione**: nessun comando critico tagliato, nessuna attività obbligata a dipendere da colore o suono, nessuna perdita di profili sintetici o progresso al replay. Allegare prima/dopo, log e decisione per eccezioni. Se un prototipo è più bello ma peggiora la previsione, mantenere la versione più leggibile.
