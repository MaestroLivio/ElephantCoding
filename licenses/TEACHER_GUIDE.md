# Guida per l'insegnante

> **Progetto in sviluppo iniziale.** ElephantCoding non è ancora un prodotto
> finito e le versioni pubblicate sono sperimentali: scaricale, installale e
> usale **a proprio rischio**. Possono contenere errori o perdere i dati
> salvati, quindi esporta e conserva una copia dei profili prima di ogni
> utilizzo in classe. Vedi [Stato del progetto](../README.md#stato-del-progetto).

## In tre minuti

1. Avvia il gioco su PC, tablet o lavagna interattiva.
2. Scegli **GIOCA** e un mondo, oppure entra nell'**AREA INSEGNANTE** per
   configurare la classe.
3. Ogni studente crea il proprio profilo dal menu (massimo 8 profili per
   dispositivo). I profili restano sul dispositivo.
4. Al termine, esporta il JSON del profilo dall'area insegnante.

Il gioco nativo non richiede account o connessione. La voce di sistema è
facoltativa e usa il servizio configurato sul dispositivo. La build Web
richiede un primo caricamento online prima di poter funzionare dalla cache.

## Profili

- Il primo avvio crea il profilo **Esploratore**.
- `CAMBIA` nel menu apre l'elenco: si può creare, selezionare o eliminare
  un profilo.
- Ogni profilo ha progressi, badge e creazioni separati.
- Il limite è di 8 profili. Per classi più numerose si possono usare più
  dispositivi o esportare e azzerare i progressi tra i turni.

## Area insegnante

Alla voce **AREA INSEGNANTE** si trovano:

- riepilogo del profilo attivo e progresso per mondo;
- tabella per mondo e competenza, con stato, tentativi, istruzioni e aiuti.
  La dicitura **Storico parziale** indica che mancano dati sull'ultima
  riuscita. L'uso degli aiuti non riduce il riconoscimento;
- preferenze di classe;
- PIN locale facoltativo;
- esportazione delle evidenze.

### Preferenze di classe

| Preferenza | Effetto |
| --- | --- |
| Mondi sempre accessibili | Permette di aprire qualsiasi mondo senza completare il precedente (predefinito: attivo). |
| Suggerisci la soluzione | Mostra il pulsante `SOLUZIONE` nelle missioni. Usarlo per la dimostrazione, poi disattivarlo. |
| Modalità classe | Attiva testi grandi, sottotitoli e controlli semplificati. |
| Controlli grandi | Aumenta testo e bersagli touch. |
| Suggerimenti di ripasso | Opzionale. Propone una missione già riuscita dopo tre giorni, se la data è disponibile. Nessun promemoria o blocco. |

In **Impostazioni** si possono attivare **Ricorda le bozze** e **Domande di
riflessione**. Una bozza riapre il programma senza avviarlo. Le domande
facoltative sono disponibili in `P1-01` e `P4-01`, che offrono anche una variante
separata dai progressi. Nelle altre impostazioni trovi voce, sottotitoli,
contrasto, animazioni, comandi touch, vista 3D e volume.

### PIN

Il PIN è un **blocco cortese** per la lavagna condivisa: impedisce a un alunno
di aprire l'area docente per caso. Non cifra i dati e non è una misura di
sicurezza. Si imposta e si rimuove dall'area stessa. Se viene dimenticato, il
file di salvataggio può essere rimosso manualmente (vedi sotto).

### Schede personalizzate

Seleziona il profilo che userà la scheda. Nell'area insegnante scegli
**Prepara una scheda**, inserisci un titolo, una meta e un programma d'esempio.
**Verifica** prova l'esempio sulla griglia. L'assegnazione è possibile solo
quando l'esempio raggiunge la meta; dal menu del profilo si apre poi
**Attività assegnata**. La scheda non cambia i progressi delle missioni originali.
Da desktop puoi esportare e importare il solo modello della scheda in JSON,
senza includere dati del profilo.

### Esportazione

**Esporta profilo attivo** salva un JSON con nome del profilo, identificativo,
progressi e badge. **Esporta copia del gruppo** include anche le creazioni e
le bozze. PIN e preferenze del dispositivo sono esclusi da entrambe le copie.
L'anteprima indica i dati inclusi prima di confermare. Su desktop il gioco
mostra il percorso del file; nel browser richiede un download.

L'importazione è disponibile in **Impostazioni → Importa**. Lo stesso file
non crea nuove copie dei profili già presenti e l'anteprima mostra quanti
profili entrano nel limite. Le copie esportate non vengono cancellate dal gioco
quando elimini un profilo.

## Dove sono salvati i dati

| Piattaforma | Percorso tipico |
| --- | --- |
| macOS | `~/Library/Application Support/Godot/app_userdata/ElephantCoding/elephantcoding_profile.json` |
| Windows | `%APPDATA%\Godot\app_userdata\ElephantCoding\elephantcoding_profile.json` |
| Linux | `~/.local/share/godot/app_userdata/ElephantCoding/elephantcoding_profile.json` |
| Android | cartella dati privata dell'app |

Gli export finiscono nella sottocartella `exports/`.

## Scenari di lezione

Vedi le [tre schede stampabili e la dimostrazione per LIM](SCHEDE_STAMPABILI.md).

### Infanzia (4-6 anni) — Savana delle Impronte
Circle time con la lavagna. L'insegnante legge il pittogramma, un bambino lo
esegue fisicamente, poi lo si tocca sullo schermo. Obiettivo: associare simbolo
e azione, non la velocità.

### Primaria iniziale (6-8 anni) — Giardino e Officina
Coppie al tablet. Un bambino compone la sequenza, l'altro controlla il percorso
e dice «fermati» quando Nilo si allontana. Si usa `PASSO` per fermarsi a ogni
cella. Alla fine si confrontano due soluzioni diverse per la stessa meta.

### Primaria (8-10 anni) — Borgo e Isola
L'insegnante scrive alla lavagna il programma, la classe lo legge ad alta voce
e prevede il risultato prima di premere `ESEGUI`. Poi si prova la versione con
`RIPETI` e si misura la differenza in passi. Sull'Isola si collega la coppia
ordinata alla posizione reale.

### Secondaria (11-14 anni) — Cittadella, Arcipelago, Metropoli
Lavoro a gruppi su una missione. Ogni gruppo scrive la soluzione, la esegue e
confronta passi e variabili nella diagnostica. Si discute efficienza,
casi limite e generalizzazione. Le estensioni facoltative diventano la
consegna successiva.

## Suggerimenti didattici

- Far **prevedere** l'esito prima di `ESEGUI`: è il momento in cui si impara di
  più.
- Usare `PASSO` e la diagnostica per rendere visibile lo stato delle variabili.
- Non correggere subito: chiedere *dove* la traccia si allontana dalla meta.
- Usare gli aiuti in modo progressivo, non tutti insieme.
- Registrare alla lavagna due soluzioni equivalenti e chiedere quale è più
  chiara.
- Alternare la vista fissa (per leggere la griglia) e l'inseguimento (per
  vedere il percorso dal punto di vista di Nilo).

## Accessibilità

- **Sottotitoli** attivi per impostazione predefinita.
- **Voce di sistema** disattivata per impostazione predefinita. Il gioco può
  usare una registrazione locale se disponibile.
- **Campo testuale** descrive celle, obiettivo, direzione e ultima azione.
- **Leggi il codice** mostra l'equivalente testuale delle tessere in `INF-01`,
  `P1-01` e `P2-01`.
- **Contrasto rinforzato** con shader a schermo intero.
- **Riduci animazioni**: elimina le transizioni e le animazioni dei singoli
  movimenti mantenendo il ritmo degli eventi.
- **Controlli grandi** e layout scalabile.
- Nessun timer obbligatorio; il gioco non punisce l'attesa.
- Le missioni dichiarano note di accessibilità e usano obiettivi espliciti.

## Risoluzione dei problemi

| Sintomo | Soluzione |
| --- | --- |
| Nessuna voce | Verifica `Voce narrante`. Senza registrazione puoi abilitare `Voce di sistema` se è disponibile una voce italiana. |
| Testi troppo piccoli | Impostazioni → Controlli grandi. Su lavagna aumentare la risoluzione o usare lo schermo intero (`F11`). |
| La vista 3D è troppo vicina/lontana | Usare `+`/`-` o pizzicare; `CENTRA` nell'hub ripristina l'inquadratura. |
| Un mondo risulta bloccato | Area insegnante → Mondi sempre accessibili, oppure completare il mondo precedente. |
| PIN dimenticato | Chiudere il gioco e rimuovere (o rinominare) `elephantcoding_profile.json`; si perdono progressi e impostazioni. |
| Progressi spariti | Verificare di aver selezionato il profilo giusto; ripristinare da un export con Importa progressi. |

## Licenze da comunicare

Il gioco è distribuito con licenza **CC BY 4.0**. Se si mostra, si registra o
si modifica il materiale, l'attribuzione da citare è in
[`ATTRIBUTION.md`](ATTRIBUTION.md). Il motore Godot è MIT e non è coperto dalla
licenza dei contenuti.
