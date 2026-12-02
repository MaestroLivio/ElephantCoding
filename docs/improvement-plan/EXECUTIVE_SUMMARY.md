# ElephantCoding — esito dell’audit e scelta per la prossima release

**ElephantCoding ha una base solida per insegnare il pensiero computazionale dai 4 ai 14 anni.** Le 90 missioni collegano programmazione e matematica, con un passaggio dai pittogrammi al codice italiano e un laboratorio libero. Sulla copia esaminata sono passati 288 controlli Godot, ma sei missioni non offrono l’esercizio che annunciano. La via principale è inoltre incompleta da tastiera e l’esportazione dei progressi include tutti i profili, anche quando si intende condividere quello attivo.

## Prima di una release stabile

| Area | Scelte proposte |
|---|---|
| Percorso didattico | `CNT-003`–`CNT-007`: rendere disponibili le sequenze da correggere, mostrare una vera simmetria, chiarire riga/colonna, verificare la ricostruzione del percorso BFS e il rilevamento dei cicli. |
| Accessibilità | `ACC-001`: permettere di scegliere una missione e completare la programmazione a tessere solo con la tastiera. |
| Dati | `PRIV-001` e `SAVE-001`: condividere un solo profilo per impostazione predefinita e preservare la copia precedente dei progressi se il salvataggio fallisce. |
| Distribuzione | `LIC-001` e `DIST-001`: verificare gli avvisi di licenza, il legame con il commit, i pacchetti e le prove sulle piattaforme dichiarate. |

Il piano contiene **43 proposte**: 10 P0, 14 P1, 16 P2 e 3 P3; 11 sono quick wins. Per la prossima release raccomando i **10 P0** (18–39 giornate-persona stimate, escluse le attese esterne). **Solo P0 e P1** aggiunge interventi fondamentali su feedback, profili, limiti dell’interprete e test. Il filtro **Solo quick wins** evidenzia modifiche a impatto alto e complessità contenuta; non basta da solo per il rilascio stabile. Personalizzazione e ripasso sono proposti con regole spiegabili senza modello nel gioco. L’opzione IA è una prova separata per il lavoro editoriale, con revisione docente.

## Evidenze e documenti

- [Stato effettivo, prove e 13 screenshot](CURRENT_STATE_ANALYSIS.md) · [Scorecard iniziale con criteri](SCORECARD_BEFORE.json)
- [Pedagogia](PEDAGOGICAL_AUDIT.md) · [Registro di tutte le missioni](CONTENT_AUDIT.md) · [Fonti](BIBLIOGRAPHY.md) · [Benchmark di 12 prodotti](COMPETITOR_BENCHMARK.md)
- [UX/UI](UX_UI_AUDIT.md) · [Inclusione e accessibilità](ACCESSIBILITY_AND_INCLUSION.md) · [Sistema visivo](DESIGN_SYSTEM.md) · [Anteprima prima/proposta](SELECTION.html)
- [Tecnica](TECHNICAL_AUDIT.md) · [Architettura proposta](PROPOSED_ARCHITECTURE.md) · [Prestazioni](PERFORMANCE_ANALYSIS.md) · [Privacy, licenze e release](SECURITY_PRIVACY_LICENSES.md) · [Adattamento e IA](AI_OPPORTUNITIES.md) · [Verifiche previste](TESTING_STRATEGY.md)
- [Tutte le proposte e i criteri di accettazione](IMPROVEMENT_BACKLOG.md) · [Checklist Markdown](SELECTION_CHECKLIST.md) · [Selezione interattiva](SELECTION.html)

Le prove visuali rappresentano il codice con le modifiche locali già presenti. L’audit ha eseguito il gioco su macOS e avviato il Web in Chromium; installazione nativa sugli altri sistemi, LIM, assistive technology e risultati di apprendimento restano da verificare. Nessuna versione è stata modificata o pubblicata. Il lavoro successivo parte dalla selezione confermata.
