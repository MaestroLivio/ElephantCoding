# Registro dei miglioramenti

P0: blocco di rilascio o del percorso essenziale; P1: fondamentale; P2: importante; P3: sperimentale/evolutivo. Impatto 1–5: da locale a critico; complessità 1–5: da intervento puntuale a estensione multi-componente. Le stime sono giornate-persona, senza attese per device, prove con classi, firme, CI o revisioni. Quick win: impatto ≥4 e complessità ≤2.

I riferimenti `Txx` appartengono all’audit tecnico. Le dipendenze sono obbligatorie solo quando dichiarate. Non sono state individuate incompatibilità tra proposte; le verifiche di rollout restano necessarie. [Registro strutturato](BACKLOG.json) · [Checklist](SELECTION_CHECKLIST.md).

## Privacy e sicurezza

### PRIV-001 — Esporta solo il profilo scelto

- **Priorità e stima:** P0 · impatto 5/5 · complessità 2/5 · 1–2 gg · quick win.
- **Problema e prova:** Il file include tutti i profili anche da Impostazioni. GameState.export_progress e audit privacy.
- **Soluzione:** Export singolo minimo con anteprima; backup di gruppo separato e deliberato, appunti solo su richiesta.
- **Motivazione pedagogica:** Permette documentazione senza esporre altri alunni.
- **Motivazione tecnica:** Decoupla i payload mirati dal backup storico.
- **Beneficio e componenti:** Condividere solo ciò che è stato scelto. Componenti: GameState, impostazioni, docente, guida.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Vecchi import devono restare leggibili.
- **Accettazione:** Due profili sintetici: il JSON predefinito contiene solo l’attivo, senza creazioni, dati di accessibilità o PIN.
- **Test:** Confronto JSON da entrambi i punti di accesso; import legacy.
- **Rollback:** Ritirare il nuovo export in caso di regressione; non ripristinare l’export multiplo implicito.

### LIC-001 — Completa gli avvisi di licenza nei pacchetti

- **Priorità e stima:** P0 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Non è verificabile che tutti i formati rechino le attribuzioni di runtime e installer. Audit licenze; indici ZIP e APK; Godot MIT e componenti incorporati.
- **Soluzione:** Inventario dei componenti effettivi e avvisi leggibili offline in app e in ogni formato, inclusi font/stub.
- **Motivazione pedagogica:** Materiale didattico riusabile con attribuzioni chiare.
- **Motivazione tecnica:** Separa licenze del progetto, build e file redistribuiti.
- **Beneficio e componenti:** Distribuzione con obblighi verificabili. Componenti: Crediti, THIRD_PARTY_NOTICES, script dist, CI.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. La licenza applicabile dipende dalla composizione di ciascun template.
- **Accettazione:** Ogni formato presenta gli avvisi richiesti, con provenienza e versione.
- **Test:** Estrazione ZIP, DEB, DMG, installer, APK e ispezione su avvio.
- **Rollback:** Sospendere il formato non conforme senza rimuovere avvisi esistenti.

### PRIV-002 — Controlla cancellazione e copie locali

- **Priorità e stima:** P1 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** L’ultimo profilo non si elimina dalla UI e i backup non seguono il reset. GameState, menu, audit privacy.
- **Soluzione:** Cancellazione con conferma, nuovo placeholder anonimo, controllo/guida per gli export e informativa per scuola.
- **Motivazione pedagogica:** Dispositivi condivisi senza confondere rilevazioni tra classi.
- **Motivazione tecnica:** Scope esplicito, cartelle locali e distinzione PIN/protezione OS.
- **Beneficio e componenti:** Scuola e famiglie sanno dove restano i dati. Componenti: Menu profili, export, documentazione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: PRIV-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Una cancellazione non deve coinvolgere file estranei o altre persone.
- **Accettazione:** Dopo conferma il file attivo non conserva dati del profilo eliminato; copie già condivise spiegate.
- **Test:** Reset, annulla, ultimo profilo, permessi, riapertura.
- **Rollback:** Disabilitare operazioni distruttive e conservare guida e salvataggi.

### PRIV-003 — Rendi espliciti offline e uso della voce di sistema

- **Priorità e stima:** P1 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** La voce può dipendere da servizi della piattaforma e ha interazioni incoerenti coi sottotitoli. Narration.gd, preset Web e audit privacy.
- **Soluzione:** Consegne persistenti, diagnostica locale della voce e fallback verificato o esplicitamente scelto; documentare hosting e storage.
- **Motivazione pedagogica:** L’accesso alla consegna non dipende da connessione o audio.
- **Motivazione tecnica:** Una pipeline coerente rispetta le preferenze.
- **Beneficio e componenti:** Si comprende se il dispositivo parla e con quali limiti. Componenti: Narrazione, impostazioni e documentazione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Piattaforme non dichiarano tutte lo status offline delle voci.
- **Accettazione:** Opzioni voce/sottotitoli rispettate e percorso offline indipendente dall’audio.
- **Test:** TTS presente/assente, browser offline e native con rete osservata.
- **Rollback:** Disabilitare fallback non verificato lasciando testo e voce registrata lecita.

## Correzione bug

### SAVE-001 — Proteggi i progressi da salvataggi interrotti

- **Priorità e stima:** P0 · impatto 5/5 · complessità 4/5 · 3–6 gg.
- **Problema e prova:** Il solo file viene sovrascritto direttamente e un errore può apparire come profilo vuoto. T04; GameState.load_state/save_state.
- **Soluzione:** Scrittura sostitutiva con backup, validazione schema e ripristino esplicito, mantenendo v2.
- **Motivazione pedagogica:** Preserva il lavoro dell’alunno e la continuità didattica.
- **Motivazione tecnica:** Distingue dati assenti da illeggibili ed evita troncamento dell’unica copia.
- **Beneficio e componenti:** Si può recuperare da un’interruzione senza perdere la copia precedente. Componenti: GameState, profili, I/O.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Rinomina e flush differiscono fra piattaforme.
- **Accettazione:** A ogni fallimento rimane leggibile la copia precedente; versione futura non sovrascritta.
- **Test:** Fixture v2 e migrazione, interruzione, due istanze, Web/native.
- **Rollback:** Leggere backup v2 verificato e disattivare la nuova scrittura prima di tornare a codice precedente.

### DSL-001 — Interrompi i programmi fuori dai limiti

- **Priorità e stima:** P1 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Il lavoro di parsing e alcune operazioni non sono tutte coperte dai contatori attuali. Audit T01; integrazione sincrona prima di Pausa.
- **Soluzione:** Definire budget complessivi, limiti strutturali e messaggio recuperabile.
- **Motivazione pedagogica:** Errori accidentali non devono interrompere una lezione.
- **Motivazione tecnica:** Contabilità coerente tra parser, valutazione ed eventi.
- **Beneficio e componenti:** Il gioco risponde anche dopo un programma troppo lungo. Componenti: Parser, simulatore, messaggi UI.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: QA-001; incompatibilità: nessuna rilevata. Limiti eccessivi respingono soluzioni valide.
- **Accettazione:** Tutte le 90 missioni e le soluzioni alternative restano valide, limite diagnosticato e editor riutilizzabile.
- **Test:** Test sintetici dei limiti e cronometraggio su hardware scolastico; nessun programma operativo offensivo.
- **Rollback:** Tornare alle soglie precedenti soltanto se preservano la copertura; isolare variazioni di policy.

### DSL-002 — Interpreta in modo coerente sintassi ed errori

- **Priorità e stima:** P1 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Parser e simulatore possono proseguire dopo errori anziché comunicarli coerentemente. Audit T02–T03; parser e conversioni simulatore.
- **Soluzione:** Fissare grammatica con il corpus; diagnostica strutturata coerente prima degli effetti non validi.
- **Motivazione pedagogica:** La spiegazione deve corrispondere al programma visibile.
- **Motivazione tecnica:** Risultati e diagnostica con contratto unico.
- **Beneficio e componenti:** Il programma non sembra riuscito dopo un errore. Componenti: DslParser, CodingSimulator, contenuti.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: QA-001; incompatibilità: nessuna rilevata. La semantica implicita può essere usata dal corpus.
- **Accettazione:** Errore con riga/codice esclude successo; esempi validi storici restano accettati.
- **Test:** Fixture di sintassi, tipi, coordinate e chiamate; regressione 90 missioni.
- **Rollback:** Separare commit per grammatica e simulatore, preservando fixture e compatibilità.

### RUN-001 — Una prova, un risultato e un programma salvato

- **Priorità e stima:** P1 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** La traccia precedente e i callback possono disallinearsi; il laboratorio rilegge l’editor a fine replay. Audit T05; MissionScreen, LabScreen e Playback.
- **Soluzione:** Identità di esecuzione e snapshot della sorgente; cancellazione distinta dal rewind e finalizzazione unica.
- **Motivazione pedagogica:** Il resoconto rispecchia l’azione effettiva dell’alunno.
- **Motivazione tecnica:** Replay e animazione non alterano la valutazione.
- **Beneficio e componenti:** Risultati e creazioni corrispondono al programma visto. Componenti: MissionScreen, LabScreen, Playback, GameState.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Doppia finalizzazione o cambio profilo durante run.
- **Accettazione:** Errore, pausa, passo, replay e abbandono non usano tracce precedenti e non alterano altri profili.
- **Test:** Sequenze UI e contatori su profili sintetici.
- **Rollback:** Rollback del controller isolato; mantenere snapshot e guardie contro duplicati.

### SAVE-002 — Importa e seleziona profili senza duplicazioni accidentali

- **Priorità e stima:** P1 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Un import può clonare profili o annunciare riuscita senza aggiunte; cancellare può cambiare il profilo attivo. Riproduzione su profili sintetici e T04.
- **Soluzione:** Riconoscere formato e identità, anteprima e conflitti, distinzione fra aggiunti/scartati; identità attiva stabile.
- **Motivazione pedagogica:** Riduce l’attribuzione del lavoro alla persona sbagliata.
- **Motivazione tecnica:** Import transazionale su schema documentato.
- **Beneficio e componenti:** Si capisce quali profili sono stati aggiunti. Componenti: GameState, impostazioni, menu.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: SAVE-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Nickname uguali non sono prova di identità.
- **Accettazione:** Due import dello stesso file non duplicano in modo implicito e il limite è espresso chiaramente.
- **Test:** File v2, payload non validi, pieno, duplicato, cancellazione e riavvio.
- **Rollback:** Conservare esportazioni compatibili e rimettere in sola lettura l’import problematico.

### CNT-003 — Rendi disponibili le sequenze da correggere

- **Priorità e stima:** P0 · impatto 5/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** P1-09 e P2-08 chiedono di correggere tessere già pronte, ma l’editor grafico le mostra vuote. CONTENT_AUDIT; inizializzazione ProgramEditor.
- **Soluzione:** Convertire gli starter supportati in tessere e allineare la consegna al numero reale di modifiche.
- **Motivazione pedagogica:** Permette di esercitare il debugging prima del DSL testuale.
- **Motivazione tecnica:** Un solo sorgente iniziale normalizzato nell’editor effettivo.
- **Beneficio e componenti:** I bambini possono correggere anziché riscrivere da zero. Componenti: ProgramEditor, generatore, P1-09/P2-08, UI tests.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Modifica o reset non devono perdere lo starter.
- **Accettazione:** Al primo avvio si vedono le sequenze previste, e le modifiche richieste sono sufficienti.
- **Test:** Entrambe le esperienze solo con tessere e reset; corpus sync.
- **Rollback:** Se non ripristinabile, correggere temporaneamente la consegna con esplicita revisione disciplinare prima di rilasciare.

## Distribuzione

### DIST-001 — Collega pacchetti, versione e commit

- **Priorità e stima:** P0 · impatto 5/5 · complessità 4/5 · 3–6 gg.
- **Problema e prova:** Un tag esistente non dimostra l’origine esatta degli allegati e la CI non prova gli installer. Audit privacy/licenze, asset v0.1.1 ricostruiti dopo il tag.
- **Soluzione:** Build da commit pulito, preflight, inventario, pin/digest toolchain e manifesto con SHA-256; matrice nativa e riscontro firme.
- **Motivazione pedagogica:** L’installazione deve funzionare quando serve in classe.
- **Motivazione tecnica:** Rende riproducibili controlli e provenienza senza riscrivere tag.
- **Beneficio e componenti:** Pacchetti verificabili e istruzioni attendibili. Componenti: CI, export preset, packaging, versioni, guida.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: LIC-001, QA-001; incompatibilità: nessuna rilevata. Ambienti nativi e credenziali ufficiali possono mancare.
- **Accettazione:** Ogni asset corrisponde a versione/tag, hash, input e prova di avvio prevista; nessuna guida a bypass delle protezioni.
- **Test:** Checkout pulito, boot/install/upgrade su target, scan pacchetti e verifica SHA.
- **Rollback:** Sospendere pubblicazione e preservare gli artefatti verificati; nuovo tag per ricostruzione.

## Accessibilità

### ACC-001 — Scegli una missione e programma con la sola tastiera

- **Priorità e stima:** P0 · impatto 5/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Schede hub e tessere non ricevono focus; il percorso principale resta bloccato. hub_screen.gd, ProgramEditor e verifica focus_mode NONE.
- **Soluzione:** Schede e tessere azionabili, azioni ordina/elimina, focus iniziale, ordine, scorrimento e ritorno al contesto.
- **Motivazione pedagogica:** Consente di ideare ed eseguire un programma con tastiera o commutatori.
- **Motivazione tecnica:** Riusa l’attivazione standard Godot e conserva mouse e touch.
- **Beneficio e componenti:** Si può giocare senza puntatore dall’inizio al risultato. Componenti: Hub, mondi, menu, editor grafico, stile focus.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Doppia attivazione touch/mouse e focus fuori vista.
- **Accettazione:** Da menu a ogni scheda; in una missione a icone e una a perle si compone, modifica ed esegue solo da tastiera.
- **Test:** Tab inverso/avanti, Invio/Spazio, click e tap, lista orizzontale e tessere annidate.
- **Rollback:** Ripristinare la disposizione visuale mantenendo la via semantica da tastiera.

### ACC-002 — Usa editor, esiti e finestre senza perdere il focus

- **Priorità e stima:** P1 · impatto 5/5 · complessità 4/5 · 3–6 gg.
- **Problema e prova:** Controlli a icona e modali non comunicano uniformemente nome, stato e contesto. Audit accessibilità; editor, aiuti, profili, successo.
- **Soluzione:** Nomi AccessKit, trattamento dialoghi, stato annunciato e focus ripristinato; alternative ai gesti essenziali.
- **Motivazione pedagogica:** L’alunno sa cosa è cambiato e dove continuare.
- **Motivazione tecnica:** Semantica centralizzata e testabile attraverso controlli standard.
- **Beneficio e componenti:** L’intera sequenza di lavoro è più prevedibile. Componenti: Palette, editor, profili, modali, HUD.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: ACC-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Backend AT diverso fra piattaforme.
- **Accettazione:** Percorsi core con tastiera e VoiceOver senza focus sullo sfondo; limiti Web espliciti.
- **Test:** Tab, VoiceOver/NVDA, finestre con errori e conferme.
- **Rollback:** Mantenere nomi e azioni migliorati, isolare eventuali personalizzazioni del focus.

### ACC-003 — Leggi e usa il campo senza dipendere dalla vista 3D

- **Priorità e stima:** P1 · impatto 5/5 · complessità 4/5 · 3–6 gg.
- **Problema e prova:** Posizione, orientamento, oggetti e ostacoli sono soprattutto visuali. Screenshot missioni e assenza di una rappresentazione semantica completa.
- **Soluzione:** Vista testuale/2D navigabile derivata dallo stato e dagli eventi; coordinate e indicazioni relative.
- **Motivazione pedagogica:** Permette ragionamento spaziale con una rappresentazione alternativa.
- **Motivazione tecnica:** La stessa fonte dati evita duplicazione del motore.
- **Beneficio e componenti:** Il campo si può esplorare e descrivere anche senza vedere il 3D. Componenti: Missione, AST/stato, proiezione campo, AccessKit.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: ACC-002; consigliate: nessuna; incompatibilità: nessuna rilevata. Annunci troppo verbosi e perdita di sincronizzazione.
- **Accettazione:** Provare INF-01 e P4-01 con la sola vista alternativa e distinguere evento da stato finale.
- **Test:** Confronto cella/direzione/obiettivi, tastiera e AT.
- **Rollback:** Disattivare la vista alternativa difettosa mantenendo descrizioni testuali.

## Inclusione

### INC-001 — Rendi effettive le preferenze di accessibilità

- **Priorità e stima:** P1 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Controlli dimensionati manualmente, opzioni globali e movimento non governato in tutti i punti. Impostazioni, Palette, Playback, Main, audit inclusione.
- **Soluzione:** Scala coerente, contrasto semantico, modalità calma su tutte le scene e preferenze chiare.
- **Motivazione pedagogica:** Ogni alunno può regolare la fruizione individualmente.
- **Motivazione tecnica:** Token comuni al posto di override incoerenti; stesso renderer.
- **Beneficio e componenti:** Testi leggibili e meno movimento indesiderato. Componenti: Palette, layout, camera, playback e impostazioni.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Layout può eccedere display corti.
- **Accettazione:** Testo a 200% in flusso, focus visibile, contrasti misurati e modalità calma senza animazioni non essenziali.
- **Test:** Snapshot 1280×720, 1024×768 e ingrandito; interazioni reali.
- **Rollback:** Rollback singolo dei token; conservare impostazioni salvate.

### INC-002 — Aggiungi consegne brevi e simboli coerenti

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Le note di accessibilità nei dati non diventano automaticamente facilitazioni operative. JSON, ProgramEditor, assenza di selettore di consegna.
- **Soluzione:** Pilot INF/P1 con testo semplice, simboli originali annotati, riferimenti persistenti e scelte individuali.
- **Motivazione pedagogica:** Riduce la barriera linguistica senza semplificare l’obiettivo.
- **Motivazione tecnica:** Asset locali con licenza verificata, senza dipendenze online.
- **Beneficio e componenti:** I simboli servono a capire anche la consegna. Componenti: Missioni, GameIcon, guida, VoicePack.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Pittogrammi ambigui e licenze non compatibili.
- **Accettazione:** Docente verifica comprensione su almeno quattro missioni, con e senza audio.
- **Test:** Legenda, significati, contrasto, tastiera e feedback con utenti se accessibili.
- **Rollback:** Spegnere il set opzionale lasciando il testo canonico.

## Pedagogia e didattica

### DID-001 — Allinea consegne, aiuti e obiettivi verificati

- **Priorità e stima:** P1 · impatto 5/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Passare una missione può non dimostrare la competenza dichiarata; molte consegne o aiuti riciclati non corrispondono. Audit contenuti; P1-01, S1-01, 66 missioni con due sequenze di aiuti condivise.
- **Soluzione:** Separare obiettivo osservabile da discussione; correggere i rilievi R e aggiungere controesempi senza prescrivere una soluzione unica. I blocchi B hanno proposte proprie.
- **Motivazione pedagogica:** Una buona attività misura ciò che chiede di esercitare.
- **Motivazione tecnica:** Fixture collegate a obiettivo, bacino canonico e sync.
- **Beneficio e componenti:** Più chiarezza e prove di comprensione migliori. Componenti: Catalogo, generatore, JSON, docente e test.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Vincoli sintattici rigidi possono escludere strategie valide.
- **Accettazione:** Ogni missione specifica cosa verifica e cosa va osservato; anomalie R affrontate o motivate.
- **Test:** Programmi alternativi e negativi pedagogici, revisione docente.
- **Rollback:** Ripristinare per famiglia i dati e rigenerare copie e manifest.

### DID-002 — Trasforma gli errori in un aiuto utilizzabile

- **Priorità e stima:** P1 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Gli aiuti sono ordinati ma statici e il feedback è spesso tecnico. Audit pedagogico e AI, MissionScreen e risultato simulatore.
- **Soluzione:** Pilot con invito a prevedere, fatto osservato e indizio graduato; schede curate con fallback.
- **Motivazione pedagogica:** Sostiene debugging, metacognizione e un nuovo tentativo.
- **Motivazione tecnica:** Regole deterministiche su esiti tipizzati; nessun modello o persistenza necessaria.
- **Beneficio e componenti:** Capire che cosa controllare invece di leggere solo “riprova”. Componenti: Simulatore, aiuti, contenuti, narrazione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001, RUN-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Diagnosi impropria o soluzione rivelata.
- **Accettazione:** Almeno 90% pertinenza su fixture revisionate; zero spoiler, nessuna penalità per l’aiuto.
- **Test:** 24 casi sintetici, prove in tre famiglie e fallback/annullamento.
- **Rollback:** Interruttore che ritorna ai tre aiuti standard.

### DID-003 — Prevedi, esegui, spiega e modifica

- **Priorità e stima:** P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** Il ragionamento è incoraggiato dalla guida ma il ciclo è facoltativo e poco visibile. Guida docente, assenza del prompt nella missione e confronto PRIMM.
- **Soluzione:** Tre prompt non bloccanti e ruoli a coppie; confronto tra esito atteso e osservato.
- **Motivazione pedagogica:** Rende esplicita la verifica delle ipotesi e sostiene la discussione.
- **Motivazione tecnica:** Riusa replay, testi e modalità classe senza scrivere risposte personali.
- **Beneficio e componenti:** Più attività di ragionamento durante il gioco. Componenti: Missione, guida docente, LIM.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Ripetizione del prompt aumenta il carico.
- **Accettazione:** Pilot in due fasce, disattivabile e senza countdown o obbligo di lettura.
- **Test:** Osservazione docente di previsione e spiegazione, tastiera e touch.
- **Rollback:** Disabilitare prompt lasciando la guida.

### DID-004 — Mostra che cosa cambia a ogni passo

- **Priorità e stima:** P1 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Il watch legge valori finali durante il replay e il contatore mescola celle e istruzioni. T07, audit pedagogico, P1-01 screenshot 04/06 e codice MissionScreen.
- **Soluzione:** Dati e posizione al cursore di replay, distinzione fra celle, istruzioni e tick; evidenzia programma attivo dove disponibile.
- **Motivazione pedagogica:** Sostiene previsione e spiegazione causale senza anticipare l’esito.
- **Motivazione tecnica:** Proiezione condivisa dello stream; significati storici rimangono documentati.
- **Beneficio e componenti:** Docenti e alunni possono verificare quale comando ha causato un cambiamento. Componenti: Playback, simulatore, pannello debug, area docente.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: RUN-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Variabili e sorgente non hanno riferimenti per tutti gli eventi; non inventare collegamenti.
- **Accettazione:** Per P1-01 quattro celle sono distinte da una istruzione se si usa AVANTI 4; un valore futuro non appare prima del suo evento.
- **Test:** Prove di passo/pausa, variabili, cicli e confronto eventi/stato.
- **Rollback:** Ripristinare il solo pannello dettagliato, dichiarando esplicitamente le metriche mostrate.

## Nuovi esercizi e contenuti

### CNT-001 — Aggiungi varianti di recupero e trasferimento

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 3–5 gg.
- **Problema e prova:** Le estensioni sono soprattutto testo e non offrono una seconda prova giocabile. Curricolo, campo extension nei JSON, audit contenuti.
- **Soluzione:** Pilot di famiglie parallele con griglia e vincoli diversi, esempi guidati e pratica aperta.
- **Motivazione pedagogica:** Distingue ripetizione dalla generalizzazione.
- **Motivazione tecnica:** Nuove voci esplicite, riuso motore e validatore; nessuna generazione runtime.
- **Beneficio e componenti:** Provare lo stesso concetto in un contesto nuovo. Componenti: Generatore, repository, missioni pilota, test.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Peggioramento della gradualità o eccesso di volume.
- **Accettazione:** Almeno due famiglie offrono esempio, variante e alternativa di soluzione verificata.
- **Test:** Solubilità, negativi e revisione pedagogica dei prerequisiti.
- **Rollback:** Rimuovere le nuove voci dai percorsi mantenendo risultati storici leggibili.

### CNT-002 — Costruisci il ponte dai simboli al testo

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Il salto dalle perle al DSL richiede lettura e sintassi insieme. Progressione P2/P3, ProgramEditor e curricolo.
- **Soluzione:** Esempi affiancati e completamento parziale con una variabile nuova per volta.
- **Motivazione pedagogica:** Riduce il carico estraneo nel passaggio concreto–simbolico.
- **Motivazione tecnica:** Usa lo stesso AST verificato e un editor già esistente.
- **Beneficio e componenti:** Si capisce che un pittogramma e una riga possono esprimere la stessa istruzione. Componenti: Editor, P2/P3, attività preparatorie.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Conversioni parziali possono sembrare complete.
- **Accettazione:** Tre attività di ponte con corrispondenza esplicita e nessuna perdita del sorgente.
- **Test:** Round trip sui verbi ammessi e prove con primi lettori.
- **Rollback:** Rimuovere il percorso opzionale preservando gli editor correnti.

### CNT-004 — Mostra una vera simmetria nel percorso

- **Priorità e stima:** P0 · impatto 4/5 · complessità 2/5 · 1–2 gg · quick win.
- **Problema e prova:** P2-05 duplica coordinate e sequenza di P2-02. Confronto diretto dei JSON in CONTENT_AUDIT.
- **Soluzione:** Specchiare i percorsi attorno a un asse esplicito, con rotazioni opposte e previsione visuale.
- **Motivazione pedagogica:** La riflessione è una trasformazione geometrica osservabile.
- **Motivazione tecnica:** Controesempio separa i due casi senza imporre una sintassi.
- **Beneficio e componenti:** I due percorsi permettono un confronto reale. Componenti: P2-02/P2-05, generatore e test.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Un asse o partire dalla direzione sbagliata rende l’esempio ambiguo.
- **Accettazione:** Riflessione verificabile su coppie di coordinate, riferimento ed esiti coerenti.
- **Test:** Confronto lato per lato e tentativo con vecchia sequenza.
- **Rollback:** Tornare a un compito di percorsi dichiaratamente senza simmetria solo con revisione didattica.

### CNT-005 — Distingui una matrice da una lista

- **Priorità e stima:** P0 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** S2-05 annuncia una matrice senza attività di scelta di riga e colonna. Consegna, riferimento e goal di S2-05 in CONTENT_AUDIT.
- **Soluzione:** Introdurre una struttura a righe e colonne con valori distinti o riallineare obiettivo a liste; preferire casi trasposti e nuovi dati.
- **Motivazione pedagogica:** Chiarisce l’accesso bidimensionale e la differenza tra indici.
- **Motivazione tecnica:** Fixture con dati variati prova la proprietà dichiarata.
- **Beneficio e componenti:** L’attività esercita davvero il concetto annunciato. Componenti: S2-05, DSL supportato, contenuti e test.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Evitare di introdurre sintassi non supportata senza istruzione.
- **Accettazione:** Accesso riga/colonna riproducibile con esempio lavorato, oppure obiettivo aggiornato esplicitamente come lista.
- **Test:** Riga/colonna invertite, secondo set di dati ed editor previsto.
- **Rollback:** Se le matrici non sono utilizzabili, esplicitare la variante sulle liste anziché ripristinare la promessa.

### CNT-006 — Fa ricostruire il percorso dall’algoritmo BFS

- **Priorità e stima:** P0 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** S3-04 sceglie in parte un cammino predeterminato anziché ricostruirlo con la ricerca. Riferimento e casi S3-04 in CONTENT_AUDIT.
- **Soluzione:** Ottenere il percorso dai predecessori; distinguere grafo non pesato e irraggiungibile, o dichiarare un obiettivo più ristretto.
- **Motivazione pedagogica:** Collega struttura FIFO, scoperta e risultato generalizzabile.
- **Motivazione tecnica:** Casi alternativi collaudano l’algoritmo e non la mappa di esempio.
- **Beneficio e componenti:** La soluzione si adatta a un grafo diverso. Componenti: S3-04, attività guidata, simulatore e test.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Budget DSL, aumento del livello di astrazione e instradamenti equivalenti.
- **Accettazione:** Almeno due grafi e un caso irraggiungibile, percorsi minimi equivalenti accettati.
- **Test:** Fixture con grafo variato e revisione algoritmo indipendente.
- **Rollback:** Se troppo oneroso, rendere esplicito il più ristretto obiettivo sulla visita anziché sul percorso.

### CNT-007 — Riconosci anche i cicli con tre o più nodi

- **Priorità e stima:** P0 · impatto 5/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** S3-09 tratta un ritorno locale come se fosse un rilevatore di cicli generico. Riferimento e goal S3-09 in CONTENT_AUDIT.
- **Soluzione:** Percorso guidato su grafo orientato con casi aciclici, triangolo e convergenza di archi; dichiarare semantica del ciclo.
- **Motivazione pedagogica:** Previene una generalizzazione matematica errata.
- **Motivazione tecnica:** I casi distinguono visita, ricorsione attiva e cammini convergenti.
- **Beneficio e componenti:** Risultati corretti anche se il grafo cambia. Componenti: S3-09, contenuti, test e guida.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Definizione di grafo da esplicitare e verificare col DSL.
- **Accettazione:** Il rilevatore distingue almeno triangolo orientato, nessun ciclo e riconvergenza.
- **Test:** Esempi positivi e negativi, senza richiedere testo identico al riferimento.
- **Rollback:** Restringere esplicitamente la consegna al sottocaso insegnato finché non è validata.

## Apprendimento adattivo

### ADP-001 — Suggerisci il prossimo esercizio, lasciando la scelta

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 3–5 gg.
- **Problema e prova:** Percorso prevalentemente lineare e nessun ripasso motivato. GameState, mondi e AI_OPPORTUNITIES.
- **Soluzione:** Grafo curato pilota, proposta facoltativa e spiegabile, evidenze di sessione.
- **Motivazione pedagogica:** Differenzia sostegno e autonomia senza etichette.
- **Motivazione tecnica:** Decisioni a regole, deterministiche e senza nuova persistenza.
- **Beneficio e componenti:** Aiuto nel trovare una pratica affine al bisogno del momento. Componenti: Contenuti, servizi didattici, docente.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001, DID-002; consigliate: nessuna; incompatibilità: nessuna rilevata. Evidenze scarse non devono produrre inferenze forti.
- **Accettazione:** Aiuto e autonomia distinti, fallback se evidenza insufficiente, sempre ignorabile.
- **Test:** Profili sintetici, prove contrastanti, grafo senza cicli, nessun invio.
- **Rollback:** Interruttore globale torna a ordine curricolare.

### ADP-002 — Organizza richiami distribuiti nel tempo

- **Priorità e stima:** P3 · impatto 3/5 · complessità 4/5 · 4–8 gg.
- **Problema e prova:** Non si può distinguere successo immediato da richiamo successivo. Curricolo, aggregate progressi e AI_OPPORTUNITIES.
- **Soluzione:** Calibrare richiami facoltativi per docente e quattro stati con evidenze esplicite e reversibili.
- **Motivazione pedagogica:** Un richiamo successivo documenta consolidamento meglio della sola ripetizione.
- **Motivazione tecnica:** Calendario locale minimale con regole trasparenti e schema versionato.
- **Beneficio e componenti:** Si può riprendere una competenza dopo una pausa. Componenti: Grafo, salvataggi, prove e strumenti docente.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: ADP-001, SAVE-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Ritenzione di più dati e classificazione impropria.
- **Accettazione:** Opt-in docente, nessun automatismo sulle scadenze, vecchi profili mostrano evidenza insufficiente.
- **Test:** Clock sintetico, sessioni varie, prova trasferimento e cancellazione.
- **Rollback:** Disabilitare e rimuovere i soli dati opzionali dopo esportazione sicura.

## Grafica

### UI-001 — Rendi più chiari percorso, meta e comandi di Nilo

- **Priorità e stima:** P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** Sullo stage chiaro griglia ed etichette si perdono; icone secondarie e azione primaria competono. Screenshot 04 e 04c, Palette, GameIcon.
- **Soluzione:** Token di superficie e stati, contorno per meta e orientamento, scala gerarchica e anteprime.
- **Motivazione pedagogica:** Distingue segnali di apprendimento da ornamento.
- **Motivazione tecnica:** Centralizza token e riduce stili isolati.
- **Beneficio e componenti:** Migliore lettura da lontano e su schermi piccoli. Componenti: Palette, GameIcon, WorldBuilder, menu e missione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: INC-001; incompatibilità: nessuna rilevata. Il redesign non deve eliminare i riferimenti spaziali.
- **Accettazione:** Marker leggibili senza solo colore, screenshot prima/dopo su tre scene.
- **Test:** Confronti 16:9 e 4:3 e misure contrasto applicabili.
- **Rollback:** Ripristinare separatamente palette/stage senza cambiare dati.

## Esperienza utente

### UX-001 — Annulla modifiche e riprendi un programma

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** L’editor grafico non offre annulla; abbandonare un’attività può far perdere la composizione. ProgramEditor, MissionScreen, LabScreen.
- **Soluzione:** Undo/redo locale, bozza opzionale con recupero separata dal progresso; testo e blocchi senza conversione distruttiva.
- **Motivazione pedagogica:** Sostiene esplorazione senza paura di sbagliare.
- **Motivazione tecnica:** Confini chiari tra bozza, run e creazione persistente.
- **Beneficio e componenti:** Meno tempo perso quando si cambia idea o si interrompe. Componenti: Editor, UI, eventualmente profili.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: RUN-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Bozze possono trattenere testo non richiesto.
- **Accettazione:** Annulla elimina solo l’ultima modifica; riapertura opzionale non avvia il programma.
- **Test:** Blocchi annidati, testo, cambio profilo, riapertura e reset.
- **Rollback:** Disabilitare bozza mantenendo undo in memoria.

### UX-002 — Ritorna al punto giusto e non aprire schermate doppie

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** La navigazione concorrente e la history senza parametri rendono fragile il rientro. Audit T09, Main.show_screen e go_back.
- **Soluzione:** Transizioni serializzate e route complete; ritorno a mondo/scheda e indicazioni chiare.
- **Motivazione pedagogica:** Riduce disorientamento e ripetizione di passaggi.
- **Motivazione tecnica:** Elimina scene concorrenti e dipendenza da tempi di fade.
- **Beneficio e componenti:** Si ritrova la missione aperta. Componenti: Main, AppScreen, menu, hub.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Back multiplo o input simultaneo durante fade.
- **Accettazione:** Una sola schermata e un solo stage attivo, indietro ripristina argomenti e scroll.
- **Test:** Navigazione rapida, Esc, cambio mondo e ritorno.
- **Rollback:** Ripristino del router come commit unitario se fail.

## Gamification

### GAME-001 — Premia la riflessione senza penalizzare gli aiuti

- **Priorità e stima:** P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** Le stelle scendono quando si chiede supporto. MissionScreen._show_success e screenshot 06.
- **Soluzione:** Obiettivo completato, scoperta narrativa ed estensione facoltativa; aiuti descritti in modo neutro.
- **Motivazione pedagogica:** Normalizza richiesta di supporto e motivazione intrinseca.
- **Motivazione tecnica:** Conserva badge e progressi; cambia la presentazione, non la valutazione.
- **Beneficio e componenti:** L’alunno può chiedere aiuto senza perdere riconoscimento. Componenti: Schermata esito, narrazione e guida.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Non alterare contatori o giochi esistenti.
- **Accettazione:** Stesso riconoscimento a parità di compito, senza tempi/classifiche e con ripetizione disponibile.
- **Test:** Confronto esiti con 0–3 aiuti, contrasto e AT.
- **Rollback:** Mantenere dati e ripristinare solo layout, preservando neutralità degli aiuti.

## Strumenti per il docente

### TEACH-001 — Mostra evidenze, non solo il numero di missioni

- **Priorità e stima:** P1 · impatto 4/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Tentativi e passi aggregati non dimostrano autonomia o strategie. TeacherScreen, metrica ambigua in screenshot 06, GameState.
- **Soluzione:** Rubrica con obiettivo, risultato, tipo di supporto ed evidenza disponibile; distingue dimostrazione e pratica.
- **Motivazione pedagogica:** Supporta decisioni formative senza voti automatici.
- **Motivazione tecnica:** Metriche definite prima di salvare nuovi dati; nessuna reinterpretazione storica.
- **Beneficio e componenti:** Capire su cosa proporre una discussione o una prova. Componenti: TeacherScreen, GameState, guida, piani di lezione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001, RUN-001, PRIV-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Rischio di pseudo-precisione e dati superflui.
- **Accettazione:** Storici marcati come parziali, raggruppamento per competenza tracciabile e nessuna classifica.
- **Test:** Due profili, risultato con supporto, dati vecchi e export minimo.
- **Rollback:** Presentare il riepilogo esistente senza migrare distruttivamente.

### TEACH-002 — Prepara schede stampabili e una dimostrazione LIM

- **Priorità e stima:** P2 · impatto 4/5 · complessità 2/5 · 2–4 gg · quick win.
- **Problema e prova:** Mancano strumenti per trasferire l’attività alla lavagna e fuori dallo schermo. Guida docente e schermate docente/lab.
- **Soluzione:** Schede PDF o stampa HTML da contenuti curati e modalità prova guidata senza salvare i progressi.
- **Motivazione pedagogica:** Sostiene pair programming, role play e generalizzazione unplugged.
- **Motivazione tecnica:** Generazione locale da contenuti esistenti con asset originali.
- **Beneficio e componenti:** Docenti possono preparare attività anche senza computer per tutti. Componenti: Guida, layout stampa, LIM, missioni.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: DID-001; consigliate: COMP-002; incompatibilità: nessuna rilevata. Stampe prive di alternative o risultati del profilo in aula.
- **Accettazione:** Tre schede per fasce diverse, leggibili in b/n e nessun dato nominativo; prova LIM senza scritture.
- **Test:** Stampa A4, navigazione e verifica profilo prima/dopo.
- **Rollback:** Rimuovere la voce opzionale; PDF statici restano leggibili.

### TEACH-003 — Crea e assegna missioni personalizzate

- **Priorità e stima:** P3 · impatto 4/5 · complessità 5/5 · 6–12 gg.
- **Problema e prova:** Il docente non può preparare un percorso importabile con l’app. TeacherScreen e pipeline contenuti di sviluppo.
- **Soluzione:** Editor guidato con anteprima, validatore, esempio e import/export senza dati alunni; gruppi e assegnazioni restano facoltativi.
- **Motivazione pedagogica:** Adatta attività a classe e obiettivi locali.
- **Motivazione tecnica:** Formato versionato e simulatore condiviso, senza servizi o DSL esterno.
- **Beneficio e componenti:** Riutilizzare percorsi e scenari con altri docenti. Componenti: Editor contenuti, schema, docente, import protetto.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: ARC-001, DID-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Pacchetti corrotti, complessità e licenze dei materiali condivisi.
- **Accettazione:** Impossibile assegnare una missione invalida; import non sovrascrive i contenuti originali.
- **Test:** Round trip, file malformati, accessibilità e prova docente.
- **Rollback:** Disabilitare import/creazione, conservare contenuti già esportati.

## Prestazioni

### PERF-001 — Rendi fluida la riproduzione dei percorsi lunghi

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Contatori e griglia di traccia ricostruiscono prefissi crescenti a ogni evento. Audit T07; Playback, MissionScreen, WorldBuilder.
- **Soluzione:** Traccia incrementale, reset incrementale dove misurato e viewport che non rende fuori scena.
- **Motivazione pedagogica:** Il feedback passo passo rimane leggibile senza scatti.
- **Motivazione tecnica:** Passaggio da aggiornamenti quadratici a incrementali; il significato dei dati resta in DID-004.
- **Beneficio e componenti:** Percorsi complessi più fluidi su PC scolastici. Componenti: Playback, WorldBuilder, MissionScreen, viewport.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: RUN-001; consigliate: DID-004; incompatibilità: nessuna rilevata. Differenze di traccia o visibilità tra replay e riduzione animazioni.
- **Accettazione:** Stesso esito logico, traccia e proiezioni; riduzione p95 frame time su replay lungo.
- **Test:** Profilazione build esportata, fixture lunghe e confronto visivo.
- **Rollback:** Switch alla vecchia proiezione conservando le misure di sviluppo locale.

### PERF-002 — Misura avvio e consumi sui dispositivi scolastici

- **Priorità e stima:** P2 · impatto 3/5 · complessità 2/5 · 1–3 gg.
- **Problema e prova:** La baseline isolata su Mac non rappresenta dispositivi da 4/6 GB o browser reali. PERFORMANCE_ANALYSIS, preset e asset Web.
- **Soluzione:** Harness ripetibile, soglie misurate; scegliere profilo leggero su evidenza, senza riduzione implicita di accessibilità.
- **Motivazione pedagogica:** Una classe deve poter usare il gioco senza attese non previste.
- **Motivazione tecnica:** Budget e misure prima delle ottimizzazioni.
- **Beneficio e componenti:** Decisioni basate su hardware realmente presente a scuola. Componenti: Test di performance, menu, Web, Android e renderer.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Hardware disponibile e variabilità browser.
- **Accettazione:** Tabella comparabile 4/6/8 GB dove disponibile, metriche e limiti espliciti.
- **Test:** Misure ripetute per dispositivo, avvio/sospensione/missione, reti instabili.
- **Rollback:** Rimuovere tuning non efficace lasciando metodologia e dati.

## Architettura

### ARC-001 — Rendi aggiungibili nuove missioni senza cambiare il motore

- **Priorità e stima:** P2 · impatto 4/5 · complessità 4/5 · 4–7 gg.
- **Problema e prova:** Validazione al confine e separazione tra modello editor e UI sono incomplete. T06 e PROPOSED_ARCHITECTURE.
- **Soluzione:** Schema e diagnostica del catalogo, modello/serializzazione editor separati, contratti minimi e versionati.
- **Motivazione pedagogica:** Nuovi compiti riusano le stesse regole verificabili.
- **Motivazione tecnica:** Estrazione incrementale evita riscrittura e duplicati.
- **Beneficio e componenti:** Nuovi contenuti più semplici da mantenere. Componenti: Repository, editor, validatore e pipeline canonica.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: RUN-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Cambio schema senza compatibilità rompe il catalogo.
- **Accettazione:** Tutti i 90 dati e DSL conservati; file invalido segnala la causa e non apre una missione sbagliata.
- **Test:** Golden test serializzazione e test catalogo dentro il PCK.
- **Rollback:** Migrazione compatibile e reversione per componente.

## Compatibilità

### COMP-001 — Usa la build browser con connessione scolastica instabile

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** Il Web carica WASM grande e non è PWA con cache offline. Preset PWA false e baseline loopback non compressa.
- **Soluzione:** Hosting statico compresso, annuncio download, pilot cache/offline versionata solo ove supportato; documentare ChromeOS/iPadOS verificati.
- **Motivazione pedagogica:** Un’interruzione non deve trascinare con sé il lavoro.
- **Motivazione tecnica:** Cache atomiche e gestione esplicita del cambio origine/versione.
- **Beneficio e componenti:** Accesso più affidabile da Chromebook e browser supportati. Componenti: Export Web, hosting, documentazione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: PERF-002, PRIV-003; consigliate: nessuna; incompatibilità: nessuna rilevata. Service worker stale e salvataggi per origine.
- **Accettazione:** Primo avvio, nuovo avvio offline e aggiornamento documentati e provati sui browser dichiarati.
- **Test:** Chromium/Safari dove disponibili; profilo persistente, rete lenta e offline.
- **Rollback:** Ritirare service worker con strategia controllata; mantenere build statica.

### COMP-002 — Adatta il layout a tablet, notebook e LIM

- **Priorità e stima:** P2 · impatto 4/5 · complessità 3/5 · 2–4 gg.
- **Problema e prova:** Pannelli e testi scalano da un riferimento 1600×900 e la navigazione fisica non è verificata. project.godot, screenshot e audit UI.
- **Soluzione:** Layout compatto e landscape, azioni equivalenti ai gesti e profilo LIM testato.
- **Motivazione pedagogica:** Consente uso in aula da diverse distanze e input.
- **Motivazione tecnica:** Breakpoints espliciti, nessuna nuova piattaforma dichiarata senza prova.
- **Beneficio e componenti:** Controlli raggiungibili anche su finestre piccole e tablet. Componenti: Missione, Lab, settings, touch e guide.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: ACC-001; consigliate: nessuna; incompatibilità: nessuna rilevata. Frammentazione e scorrimento accidentale.
- **Accettazione:** Non taglia controlli a 1024×768 e mantiene preset desktop; percorso touch equivalente su Android reale.
- **Test:** Prove reali touch, mouse, tastiera e 16:10/4:3.
- **Rollback:** Tornare al layout precedente per breakpoint specifici.

## Testing

### QA-001 — Isola i test e prova il pacchetto reale

- **Priorità e stima:** P1 · impatto 5/5 · complessità 2/5 · 1–3 gg · quick win.
- **Problema e prova:** Lo smoke può scrivere nel profilo normale; alcuni negativi accettano qualsiasi errore. Scrittura locale osservata; audit T08 e suite di repository.
- **Soluzione:** Fail-fast su profilo fittizio, attese a segnali, riscontro di errori specifici, catalogo dal PCK.
- **Motivazione pedagogica:** Le prove non alterano dati o risultati delle classi.
- **Motivazione tecnica:** Test robusti e riproducibili fuori dal repo.
- **Beneficio e componenti:** Verifiche affidabili senza toccare profili esistenti. Componenti: Godot tests, CI e guide.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Isolamento diverso su macOS, Linux e browser.
- **Accettazione:** Smoke su tutte le piattaforme candidate non tocca la cartella reale e rileva asset mancanti dal pacchetto.
- **Test:** Sandbox dedicata, verifica provenienza user:// e fixture positive/negative.
- **Rollback:** Non riabilitare il test senza sandbox; isolare aggiunte difettose.

## Documentazione

### DOC-001 — Aggiorna curricolo, guida e note di versione

- **Priorità e stima:** P2 · impatto 3/5 · complessità 1/5 · 1–2 gg.
- **Problema e prova:** Guide, punteggi, formati e pratiche dichiarate non sempre coincidono col codice o con prove locali. Curricolo, distribuzione, README, test e audit.
- **Soluzione:** Mappa fonti vigenti, chiarisce metriche e limiti delle piattaforme; changelog con versione da fonte unica.
- **Motivazione pedagogica:** Docente progetta attività coerenti con obiettivi e bisogni.
- **Motivazione tecnica:** Riduce divergenze tra documentazione e release.
- **Beneficio e componenti:** Istruzioni più chiare e verificabili. Componenti: README, guide, changelog, crediti e versione.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Non dichiarare conformità o supporto non testati.
- **Accettazione:** Link funzionanti, passaggi riprodotti e separazione fra ipotesi e riscontro.
- **Test:** Revisione editoriale e installazione seguendo la guida.
- **Rollback:** Revert dei soli capitoli interessati.

## Intelligenza artificiale

### AI-001 — Sperimenta parafrasi offline per chi prepara le attività

- **Priorità e stima:** P3 · impatto 2/5 · complessità 3/5 · 2–5 gg.
- **Problema e prova:** La stesura di varianti può essere onerosa; non ci sono prove che un modello faccia risparmiare tempo. AI_OPPORTUNITIES piano D e assenza di IA runtime.
- **Soluzione:** Studio interno locale con fixture pubbliche/sintetiche e confronto cieco, utilizzando solo modello con diritti verificati; nessuna adozione runtime.
- **Motivazione pedagogica:** Può facilitare la preparazione, con revisione docente obbligatoria.
- **Motivazione tecnica:** Output statici validati; nessuna dipendenza nel gioco.
- **Beneficio e componenti:** Si valuta se la preparazione realmente migliora. Componenti: Pipeline editoriale isolata dalla build.
- **Dipendenze, incompatibilità e rischi:** obbligatorie: nessuna; consigliate: nessuna; incompatibilità: nessuna rilevata. Licenze, errori linguistici e requisiti RAM; adozione condizionata.
- **Accettazione:** Qualità equivalente e tempo mediano almeno 20% minore su 12 schede, zero spoiler approvati.
- **Test:** Confronto cieco, validazione schema e budget hardware.
- **Rollback:** Mantenere o tornare a stesura manuale; niente modello nel pacchetto.
