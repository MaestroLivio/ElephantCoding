# Piano di esecuzione — tutte le 43 proposte autorizzate

L'utente ha scelto «Conferma tutte le proposte» nella procedura di selezione. Tutti i P0 e le dipendenze obbligatorie sono inclusi; nessun escluso o conflitto rilevato. Le stime sono di lavoro umano, non una durata di sessione automatica. Autorizzazione alla pubblicazione condizionata al gate.

## Base e isolamento

- Branch `improvements/elephantcoding`, base `d19b1db9626c60c35f385eb050f305f850dd0290`, origine `MaestroLivio/ElephantCoding`.
- Il branch parte da HEAD pulito in un worktree indipendente. Le modifiche applicative preesistenti nel checkout originale non sono integrate automaticamente. Conservare il confronto: baseline storica HEAD 272/0; 288/0 del working tree originale sono una baseline distinta.
- Test solo con profili sintetici e directory verificata. Export di prova e installer fuori dal checkout dell'utente. Artefatti di release solo da commit pulito, senza dati o percorsi del test.
- Sorgente applicativo in GDScript e dataset in JSON; mantenere offline e compatibilità v2. Aggiungere dipendenze solo se giustificate dai criteri selezionati e compatibili con le licenze.

## Sequenza

| Milestone | Obiettivo e verifica |
|---|---|
| 0 — Baseline | Isolare ed eseguire test, integrare tracciabilità e criteri dal registro, ricostruire log e screenshot per la comparazione. |
| 1 — Blocchi P0 | Salvataggio recuperabile, export circoscritto, tastiera, sei esercizi, licenze e tracciabilità pacchetti. Test mirati e regressioni sui 90 riferimenti. |
| 2 — Nucleo | Interpretazione, ciclo di esecuzione, dati e navigazione. Aggiungere proiezione passo a passo e al più lavoro incrementale già profilato. |
| 3 — Apprendimento e accesso | Aiuti, strumenti di revisione, modalità alternative, preferenze, qualità visiva, bridge e varianti. Test di tastiera e scenari sintetici. |
| 4 — Strumenti evolutivi | Docente, adattamento, pilota editoriale IA. Nessun servizio o costo; se mancano modello con diritti verificati, docenti o dati non personali, bloccare o misurare il sottoscopo senza adozione implicita. |
| 5 — Validazione e release | Assicurare criteri e test di ogni ID, scorecard prima/dopo, build e installer, freeze, PR/CI/tag, verifica degli asset pubblici. |

Dipendenze e criteri per ID: `BACKLOG.json`. Ordine di integrazione: fondazioni e contenuti prima delle UI che li consumano; aiuti e ripasso dopo la tipizzazione degli esiti e la cura delle missioni; strumenti di authoring dopo il contratto del catalogo; package al freeze. Gli interventi indipendenti possono proseguire mentre altri sono in prova.

## Gate

- Target dei preset: macOS universal, Windows x64, Linux x64, Web statico e Android arm64. La baseline Mac/Web non sostituisce verifiche native sugli altri sistemi. Verificare su CI o ambienti reali disponibili; evidenziare i limiti relativi a LIM, AT e prove con classi.
- Conservare dati preesistenti; usare esempi sintetici con vecchi salvataggi. Evidenza trasferimento/promozione in classe: solo se osservata con condizioni autorizzate.
- Nessun intervento in attesa, escluso implicitamente o bloccato; solo esclusioni successive approvate consentono un perimetro ridotto. Nessuna attestazione di conformità o supporto non misurata.
- La versione si determina al termine dei cambiamenti effettivi. Firma e notarizzazione solo da credenziali autorizzate; se mancano verifiche essenziali, conservare build e impedimento senza pubblicare stabile.
