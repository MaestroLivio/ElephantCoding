# Checklist di selezione

Apri [la checklist interattiva](SELECTION.html) oppure seleziona le caselle qui sotto e trasmetti gli ID. Sono valide anche scelte come «solo P0 e P1» o «tutto tranne gamification». L’impegno è espresso in giornate-persona.

Le dipendenze obbligatorie entrano nella selezione; quelle consigliate restano facoltative. Se un P0 viene escluso, la release stabile resta bloccata secondo il relativo criterio di rilascio.

Completa con **APPLICA I MIGLIORAMENTI SELEZIONATI E PUBBLICA LA RELEASE**, nella chat, insieme agli ID o al file di selezione. Il pulsante della pagina prepara il riepilogo da inviare; non modifica il repository.

## Privacy e sicurezza

- [ ] **PRIV-001 — Esporta solo il profilo scelto** (P0 · impatto 5/5 · complessità 2/5 · 1–2 gg · quick win). Condividere solo ciò che è stato scelto. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **LIC-001 — Completa gli avvisi di licenza nei pacchetti** (P0 · impatto 5/5 · complessità 3/5 · 2–4 gg). Distribuzione con obblighi verificabili. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **PRIV-002 — Controlla cancellazione e copie locali** (P1 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). Scuola e famiglie sanno dove restano i dati. Dipendenze obbligatorie: PRIV-001. Consigliate: nessuna.
- [ ] **PRIV-003 — Rendi espliciti offline e uso della voce di sistema** (P1 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). Si comprende se il dispositivo parla e con quali limiti. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Correzione bug

- [ ] **SAVE-001 — Proteggi i progressi da salvataggi interrotti** (P0 · impatto 5/5 · complessità 4/5 · 3–6 gg). Si può recuperare da un’interruzione senza perdere la copia precedente. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **DSL-001 — Interrompi i programmi fuori dai limiti** (P1 · impatto 5/5 · complessità 3/5 · 2–4 gg). Il gioco risponde anche dopo un programma troppo lungo. Dipendenze obbligatorie: nessuna. Consigliate: QA-001.
- [ ] **DSL-002 — Interpreta in modo coerente sintassi ed errori** (P1 · impatto 5/5 · complessità 3/5 · 2–4 gg). Il programma non sembra riuscito dopo un errore. Dipendenze obbligatorie: nessuna. Consigliate: QA-001.
- [ ] **RUN-001 — Una prova, un risultato e un programma salvato** (P1 · impatto 5/5 · complessità 3/5 · 2–4 gg). Risultati e creazioni corrispondono al programma visto. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **SAVE-002 — Importa e seleziona profili senza duplicazioni accidentali** (P1 · impatto 4/5 · complessità 3/5 · 2–4 gg). Si capisce quali profili sono stati aggiunti. Dipendenze obbligatorie: SAVE-001. Consigliate: nessuna.
- [ ] **CNT-003 — Rendi disponibili le sequenze da correggere** (P0 · impatto 5/5 · complessità 2/5 · 1–3 gg · quick win). I bambini possono correggere anziché riscrivere da zero. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Distribuzione

- [ ] **DIST-001 — Collega pacchetti, versione e commit** (P0 · impatto 5/5 · complessità 4/5 · 3–6 gg). Pacchetti verificabili e istruzioni attendibili. Dipendenze obbligatorie: nessuna. Consigliate: LIC-001, QA-001.

## Accessibilità

- [ ] **ACC-001 — Scegli una missione e programma con la sola tastiera** (P0 · impatto 5/5 · complessità 3/5 · 2–5 gg). Si può giocare senza puntatore dall’inizio al risultato. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **ACC-002 — Usa editor, esiti e finestre senza perdere il focus** (P1 · impatto 5/5 · complessità 4/5 · 3–6 gg). L’intera sequenza di lavoro è più prevedibile. Dipendenze obbligatorie: ACC-001. Consigliate: nessuna.
- [ ] **ACC-003 — Leggi e usa il campo senza dipendere dalla vista 3D** (P1 · impatto 5/5 · complessità 4/5 · 3–6 gg). Il campo si può esplorare e descrivere anche senza vedere il 3D. Dipendenze obbligatorie: ACC-002. Consigliate: nessuna.

## Inclusione

- [ ] **INC-001 — Rendi effettive le preferenze di accessibilità** (P1 · impatto 4/5 · complessità 3/5 · 2–4 gg). Testi leggibili e meno movimento indesiderato. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **INC-002 — Aggiungi consegne brevi e simboli coerenti** (P2 · impatto 4/5 · complessità 3/5 · 2–5 gg). I simboli servono a capire anche la consegna. Dipendenze obbligatorie: DID-001. Consigliate: nessuna.

## Pedagogia e didattica

- [ ] **DID-001 — Allinea consegne, aiuti e obiettivi verificati** (P1 · impatto 5/5 · complessità 3/5 · 2–5 gg). Più chiarezza e prove di comprensione migliori. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **DID-002 — Trasforma gli errori in un aiuto utilizzabile** (P1 · impatto 5/5 · complessità 3/5 · 2–4 gg). Capire che cosa controllare invece di leggere solo “riprova”. Dipendenze obbligatorie: DID-001, RUN-001. Consigliate: nessuna.
- [ ] **DID-003 — Prevedi, esegui, spiega e modifica** (P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). Più attività di ragionamento durante il gioco. Dipendenze obbligatorie: DID-001. Consigliate: nessuna.
- [ ] **DID-004 — Mostra che cosa cambia a ogni passo** (P1 · impatto 4/5 · complessità 3/5 · 2–4 gg). Docenti e alunni possono verificare quale comando ha causato un cambiamento. Dipendenze obbligatorie: RUN-001. Consigliate: nessuna.

## Nuovi esercizi e contenuti

- [ ] **CNT-001 — Aggiungi varianti di recupero e trasferimento** (P2 · impatto 4/5 · complessità 3/5 · 3–5 gg). Provare lo stesso concetto in un contesto nuovo. Dipendenze obbligatorie: DID-001. Consigliate: nessuna.
- [ ] **CNT-002 — Costruisci il ponte dai simboli al testo** (P2 · impatto 4/5 · complessità 3/5 · 2–5 gg). Si capisce che un pittogramma e una riga possono esprimere la stessa istruzione. Dipendenze obbligatorie: DID-001. Consigliate: nessuna.
- [ ] **CNT-004 — Mostra una vera simmetria nel percorso** (P0 · impatto 4/5 · complessità 2/5 · 1–2 gg · quick win). I due percorsi permettono un confronto reale. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **CNT-005 — Distingui una matrice da una lista** (P0 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). L’attività esercita davvero il concetto annunciato. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **CNT-006 — Fa ricostruire il percorso dall’algoritmo BFS** (P0 · impatto 5/5 · complessità 3/5 · 2–4 gg). La soluzione si adatta a un grafo diverso. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
- [ ] **CNT-007 — Riconosci anche i cicli con tre o più nodi** (P0 · impatto 5/5 · complessità 3/5 · 2–4 gg). Risultati corretti anche se il grafo cambia. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Apprendimento adattivo

- [ ] **ADP-001 — Suggerisci il prossimo esercizio, lasciando la scelta** (P2 · impatto 4/5 · complessità 3/5 · 3–5 gg). Aiuto nel trovare una pratica affine al bisogno del momento. Dipendenze obbligatorie: DID-001, DID-002. Consigliate: nessuna.
- [ ] **ADP-002 — Organizza richiami distribuiti nel tempo** (P3 · impatto 3/5 · complessità 4/5 · 4–8 gg). Si può riprendere una competenza dopo una pausa. Dipendenze obbligatorie: ADP-001, SAVE-001. Consigliate: nessuna.

## Grafica

- [ ] **UI-001 — Rendi più chiari percorso, meta e comandi di Nilo** (P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). Migliore lettura da lontano e su schermi piccoli. Dipendenze obbligatorie: nessuna. Consigliate: INC-001.

## Esperienza utente

- [ ] **UX-001 — Annulla modifiche e riprendi un programma** (P2 · impatto 4/5 · complessità 3/5 · 2–4 gg). Meno tempo perso quando si cambia idea o si interrompe. Dipendenze obbligatorie: RUN-001. Consigliate: nessuna.
- [ ] **UX-002 — Ritorna al punto giusto e non aprire schermate doppie** (P2 · impatto 4/5 · complessità 3/5 · 2–4 gg). Si ritrova la missione aperta. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Gamification

- [ ] **GAME-001 — Premia la riflessione senza penalizzare gli aiuti** (P2 · impatto 4/5 · complessità 2/5 · 1–3 gg · quick win). L’alunno può chiedere aiuto senza perdere riconoscimento. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Strumenti per il docente

- [ ] **TEACH-001 — Mostra evidenze, non solo il numero di missioni** (P1 · impatto 4/5 · complessità 3/5 · 2–5 gg). Capire su cosa proporre una discussione o una prova. Dipendenze obbligatorie: DID-001, RUN-001, PRIV-001. Consigliate: nessuna.
- [ ] **TEACH-002 — Prepara schede stampabili e una dimostrazione LIM** (P2 · impatto 4/5 · complessità 2/5 · 2–4 gg · quick win). Docenti possono preparare attività anche senza computer per tutti. Dipendenze obbligatorie: DID-001. Consigliate: COMP-002.
- [ ] **TEACH-003 — Crea e assegna missioni personalizzate** (P3 · impatto 4/5 · complessità 5/5 · 6–12 gg). Riutilizzare percorsi e scenari con altri docenti. Dipendenze obbligatorie: ARC-001, DID-001. Consigliate: nessuna.

## Prestazioni

- [ ] **PERF-001 — Rendi fluida la riproduzione dei percorsi lunghi** (P2 · impatto 4/5 · complessità 3/5 · 2–5 gg). Percorsi complessi più fluidi su PC scolastici. Dipendenze obbligatorie: RUN-001. Consigliate: DID-004.
- [ ] **PERF-002 — Misura avvio e consumi sui dispositivi scolastici** (P2 · impatto 3/5 · complessità 2/5 · 1–3 gg). Decisioni basate su hardware realmente presente a scuola. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Architettura

- [ ] **ARC-001 — Rendi aggiungibili nuove missioni senza cambiare il motore** (P2 · impatto 4/5 · complessità 4/5 · 4–7 gg). Nuovi contenuti più semplici da mantenere. Dipendenze obbligatorie: RUN-001. Consigliate: nessuna.

## Compatibilità

- [ ] **COMP-001 — Usa la build browser con connessione scolastica instabile** (P2 · impatto 4/5 · complessità 3/5 · 2–5 gg). Accesso più affidabile da Chromebook e browser supportati. Dipendenze obbligatorie: PERF-002, PRIV-003. Consigliate: nessuna.
- [ ] **COMP-002 — Adatta il layout a tablet, notebook e LIM** (P2 · impatto 4/5 · complessità 3/5 · 2–4 gg). Controlli raggiungibili anche su finestre piccole e tablet. Dipendenze obbligatorie: ACC-001. Consigliate: nessuna.

## Testing

- [ ] **QA-001 — Isola i test e prova il pacchetto reale** (P1 · impatto 5/5 · complessità 2/5 · 1–3 gg · quick win). Verifiche affidabili senza toccare profili esistenti. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Documentazione

- [ ] **DOC-001 — Aggiorna curricolo, guida e note di versione** (P2 · impatto 3/5 · complessità 1/5 · 1–2 gg). Istruzioni più chiare e verificabili. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.

## Intelligenza artificiale

- [ ] **AI-001 — Sperimenta parafrasi offline per chi prepara le attività** (P3 · impatto 2/5 · complessità 3/5 · 2–5 gg). Si valuta se la preparazione realmente migliora. Dipendenze obbligatorie: nessuna. Consigliate: nessuna.
