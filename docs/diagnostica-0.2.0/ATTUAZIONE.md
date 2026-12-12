# Attuazione del piano — candidato 0.3.0

Base: [diagnostica 0.2.0](README.md) e [matrice delle missioni](MISSIONI.md).
Il lavoro è un primo lotto locale. Le proposte non attuate restano nel piano.

| Intervento | Realizzato nel candidato | Da completare |
|---|---|---|
| U1 | Fascia missioni visibile, suggerimento su una riga, focus iniziale coerente; contrasto per gli ID | Test LIM, testo molto ingrandito, percorso separato per l'esplorazione |
| D1 | INF-01: due celle e farfalla; P1-08: due porte, stato aperto, seconda pista con targhe invertite, nessuna meta rivelatrice | Osservazione con bambini |
| D2 | Distinti compito di base e trasferimento; il quadrato richiede quattro lati uguali e svolte ortogonali, indipendentemente dal codice | Verifiche per tutte le sonde, osservazione della spiegazione |
| U2 | Consegna sempre visibile sui campioni, rilettura su richiesta, avviso realistico sulla disponibilità della voce | Prova di lettura locale, annuncio per tecnologie assistive e confronto in aula |
| T1 | Regressioni su layout, cambio dati e progressi; nuove prove di contenuto | Profilazione comparabile e misure di contrasto |
| D3 | «Prova altri dati» per P5-05, S1-05, S2-02, S3-08 e S3-09, usa lo stesso sorgente e non registra tentativi | Risultato temporaneo: nessuno storico di trasferimento |
| U3 | Comandi consigliati più repertorio espandibile; scorciatoie testuali contestuali; replay distinto da `RIPETI`; successo con una scelta in meno | Rimpiazzare il dialogo di riuscita, ridisegnare Officina, riprogettare l'editor per schermi stretti |
| V1 | Nilo più piccolo nel campo, marcatore di direzione, celebrazione senza rotazione, farfalla e porte originali | Nuovo modello completo, versione leggera, collaudo delle quattro direzioni |
| V2 | Assi P4, due punti e diagonale in P4-06, colonna dello specchio in P2-05, vista dati e stato in S1-05/S2-02/S3-08 | Tabelle interattive, indici evidenziati e sovrapposizione delle due piste |
| D4 | Tutti e nove i campioni toccati con modifiche di diversa entità; inoltre S3-08 e S3-09 | Completare le prove discriminanti e le rappresentazioni dei campioni, incluse le fasi visuali della BFS in S3-04 |
| U4 | Vista «Progressi del profilo attivo», filtro per stato, contatore e testo esteso | Filtri per mondo, dettaglio, evidenze persistenti e collaudo docente |
| T2 | Scenari sintetici e controllo grafico locale | Prove in aula e su hardware scolastico, tablet, LIM e lettori di schermo |
| D5 | — | Revisione editoriale dei lotti A–C |
| V3 | Tasselli in due gruppi per griglia, mantenendo celle e materiali; correzione offline della radice nella generazione Web | Scenografie complete dei nove mondi, misure prestazionali e collaudo multipiattaforma |

Per una griglia 10×8 il costruttore crea due nodi di rendering dei tasselli invece di 80. Non sono state misurate variazioni di FPS o RAM. Non sono stati aggiunti asset di terzi né servizi remoti. I progressi esistenti conservano la struttura e gli ID; le bozze precedenti possono richiedere modifiche se cambia la consegna.

## Evidenze del candidato locale

- Sorgente dei pacchetti: `53d79ac5b8b97cb1a136b0e73087fa74fe23cca7`. Cartella: `dist/ElephantCoding-0.3.0-53d79ac5b8b9-macOS+Windows+Linux+Web+Android/`.
- Godot: 422 controlli superati, 0 falliti; smoke UI, tastiera e archiviazione senza errori. La prova della media conferma che un risultato scritto a mano supera il caso base ma non i due casi di trasferimento, senza registrare ulteriori tentativi.
- Otto pacchetti e il manifesto di provenienza verificati con `SHA256SUMS.txt`; macOS ad-hoc e Android debug. Web avviato in Chromium; `/ElephantCoding/` si ricarica dalla cache con il server spento. Online, la richiesta di un file inesistente ha restituito 404.
- Nessun tag pubblico e nessuna modifica al sito. Per la release restano i lotti didattici A–C, le scenografie definitive, il collaudo con dispositivi e modalità di accesso del piano e le osservazioni in aula.
