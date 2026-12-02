# Strategia di verifica e gate

## Automazione

1. Da checkout pulito su storage locale: validatore, sync, manifesto voce; import Godot; verifica che report e log non contengano errori applicativi. Eseguire anche la riproducibilità del catalogo canonico e confrontare un report d’interpretazione pedagogica sui 90 ID.
2. Parser/simulatore: sintassi e coordinate, limiti, invarianti di movimento, procedure/liste secondo semantica dichiarata, obiettivi mancanti, esempi positivi e negativi, prove che distinguano la competenza dal semplice arrivo.
3. E2E: menu → mondo → hub → missione → laboratorio; almeno un percorso completo per modalità, tutto il percorso INF grafico, salvataggio/riapertura, impostazioni, aiuti, pausa, passo, tentativi e profili. Attendere uno stato esplicito, non un ritardo arbitrario. Usare `OS.get_user_data_dir()` per far fallire il test se il profilo non è isolato.
4. Persistenza: v2 e backup, file alternativo, schema futuro, dati incompleti, import ripetuto e limite profili, due istanze dello stesso dispositivo, permessi, crash durante la scrittura, rinnovo/annullamento. Usare solo profili fittizi.
5. Packaging: costruire da commit pulito, eseguire sanity check su elenco contenuti e versione; verificare da estrazione fuori dal repo, installazione, primo avvio, offline, aggiornamento conservativo, disinstallazione, SHA-256, firme e filiera delle licenze. Separare `esportato`, `installato`, `usato` per OS.

## Percorsi e profili

| Scenario simulato | Verifica |
|---|---|
| Primi lettori e uso di simboli | INF-01, INF-05, P2; identificazione del prossimo comando e ripresa dopo errore senza usare la tastiera testuale. |
| Sola tastiera e input assistito | Tab e Shift+Tab da menu all’hub, scelta scheda, composizione, dialoghi, stato finale, rientro; nessuna trappola, nessuna scorciatoia indispensabile. |
| Esploratore in difficoltà | Risposte casuali e due errori diversi; l’aiuto lascia un nuovo tentativo e non etichetta la persona. Riapertura dopo interruzione. |
| Alunno autonomo | Due strategie per lo stesso goal; test in una variante, ripasso distanziato se selezionato. |
| Docente in aula condivisa | Due profili, raccomandazioni e un’esportazione con dati minimizzati; uso in modalità LIM. |

## Accessibilità e qualità pedagogica

- Automazione: focus iniziale, ordine, ritorno, delimitazione overlay, etichette AccessKit, controlli non coperti, area minima, palette/tokens misurati. I test DOM, se applicati all’involucro web, non analizzano il contenuto Godot del canvas.
- Test umano: mouse, tastiera, VoiceOver/NVDA, touch su tablet, 1280×720 e 1024×768, aumento testo/zoom e contrasto; misurare WCAG 2.2 AA applicabili tramite criteri in `ACCESSIBILITY_AND_INCLUSION.md`. Verificare anche la documentazione e EN 301 549 secondo ambito.
- Prova formativa con docenti e alunni previo consenso e minimizzazione: chiedere previsione, spiegazione dell’errore e trasferimento; misurare osservazioni e risposte su esercizi paralleli. La riuscita dei test automatici non fornisce evidenze di efficacia.

## Prima di pubblicare

Controlli obbligatori: criteri degli interventi approvati, zero blocchi irrisolti, prove delle piattaforme effettivamente dichiarate, passaggio CI e protezioni rispettate, corrispondenza versione/tag/commit/asset, licenze e firma o chiara indicazione dello stato. Verificare URL, download e SHA-256 dopo la pubblicazione.
