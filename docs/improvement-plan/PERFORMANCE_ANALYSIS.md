# Prestazioni e compatibilità scolastica — baseline

## Misure del candidato del 3 dicembre 2026

Commit `878bc9f`; Mac14,15 con 8 GiB. La prova del pacchetto ZIP estratto
su macOS avvia il binario, carica il menu, il catalogo e le licenze, esegue
il riferimento di `P1-01` e chiude. Tre misure headless con `/usr/bin/time -l`:

| Prova | Durata processo | RSS massimo |
|---|---:|---:|
| 1 | 2,11 s | 125,40 MiB |
| 2 | 0,33 s | 125,12 MiB |
| 3 | 0,33 s | 125,81 MiB |

La prova non attiva la grafica e non è comparabile con i frame della baseline;
non misura un p95 né il tempo fino al menu interattivo. I dispositivi 4/6 GiB,
i replay lunghi e la LIM non sono ancora collaudati.

L'APK arm64 in emulatore API 35 (2560×1600, GPU host) mostra il menu completo in
orizzontale dopo circa 30 s, con RSS di 286 MiB; il processo resta vivo a 120 s.
L'avvio comprende la traduzione OpenGL dell'emulatore e non rappresenta un
tablet scolastico reale.

Lo ZIP Web è circa 10,3 MiB; il WASM non compresso resta circa 37,7 MiB.
Chromium su loopback ha caricato il WASM e il PCK nella cache al primo avvio
e avviato di nuovo il gioco con il server irraggiungibile. L'aggiornamento
della cache è stato provato sostituendo l'HTML e la versione del service worker
in un export di prova. Non è una misura su rete scolastica.

## Misure eseguite prima degli interventi

Mac14,15 Apple M2, 8 GB RAM, macOS 27.2.1, Godot 4.7.2 Compatibility (OpenGL su Metal). Copia di lavoro con profilo sintetico verificato e viewport 1280×720. Misure indicative, non un benchmark di stabilità:

| Indicatore | Misura | Limite |
|---|---:|---|
| Inizializzazione dello script di prova → primo frame dopo montaggio menu | 0,93–1,11 s (tre prove) | Esclude lancio del processo e cold start OS. |
| Hub 3D, 90 frame renderizzati | ~118–119 frame/s (tre prove) | Finestra locale e display del Mac; nessun equivalente per LIM. |
| RSS massimo, prova riuscita su nove mondi e profili | 240 MiB | Include editor runner/autoload; non è il requisito minimo dell’app esportata. |
| CPU complessiva, stessa prova | 5,34 s user, 1,62 s system in 13,32 s wall | Include caricamenti, rendering, attese e test; non misura il picco CPU. |
| GPU | Renderer confermato; occupazione GPU non misurata | Nessuna percentuale stimata dai frame. |
| Export diagnostico | Linux 70 MiB + PCK 602 KiB, Windows 104 MiB + PCK 602 KiB, macOS ZIP 58 MiB, Android debug ~27 MiB, Web ~38 MiB WASM + 602 KiB PCK | Questi non sono nuovi installer distribuiti. |
| Web, Chromium su `127.0.0.1` senza compressione HTTP | WASM 39.514.754 byte, 855 ms di download; PCK 616.232 byte, 33 ms | Loopback, un campione; include solo le risorse misurate, non un tempo di avvio in aula. |

Il renderer segnala che l’MSAA 2D richiesto non è supportato da GLES3. Dal codice: PCK molto più piccolo del runtime; scena comune sempre aggiornata (`SubViewport.UPDATE_ALWAYS`); la traccia e il contatore scorrono prefissi crescenti a ogni evento. Sono candidati da profilare (`PERF-001`), non colli di bottiglia quantificati sul dispositivo scolastico.

## Uso offline e piattaforme

| Ambiente | Verifica e limite |
|---|---|
| macOS | Menu e percorsi in esecuzione nativa su M2, export ZIP universal riuscito. Profili locali; il rendering non richiede un servizio di rete. Offline con voci di sistema e installazione firmata non certificati da questa prova. |
| Windows / Linux | Export dai preset corrente riuscito; formato e dimensioni esaminati. Nessuna installazione o esecuzione nativa in questa sessione. |
| Android | APK arm64 debug creato e firmato dal flusso di export. Non provato installazione, sospensione o touch su dispositivo fisico. |
| Web | Avvio su Chromium da server locale con canvas Godot; PWA disattivata nel preset. Primo accesso da un host richiede raggiungibilità; nessuna persistenza offline da cache promessa. |
| ChromeOS, iPadOS, iOS | ChromeOS e iPad browser candidati alla verifica, non provati; nessun pacchetto nativo iOS/iPadOS. |
| LIM e 4/6 GB | Nessun hardware disponibile in questa sessione. Limitare la memoria del Mac non riprodurrebbe GPU, velocità del disco, sistema e input scolastici. |

Sono passate tutte e nove le verifiche SHA-256 dei pacchetti già presenti e, separatamente, quelle dei pacchetti di prova generati in un’area temporanea. La copia macOS ripacchettizzata avvia in headless da fuori repository dopo la firma ad-hoc; l’APK di prova supera `apksigner verify`. Le dimensioni pubbliche variano da circa 10 MiB (ZIP web) a 65 MiB (DMG); non confondere ZIP web compresso con la quantità che un server senza compressione trasferisce al primo avvio. Il PCK non include un modello IA.

## Obiettivi proposti per la nuova versione

- **Nativo, macchina reale 4 GB se disponibile:** p95 avvio al menu ≤ 5 s; RSS ≤ 450 MiB nella missione più pesante rappresentativa; p95 frame time ≤ 33 ms a 1280×720 in preset leggero, input → riscontro p95 ≤ 100 ms. Applicare gli stessi limiti su 6 e 8 GB; confrontare eventuale qualità aggiuntiva separatamente.
- **Web:** p95 menu entro 12 s su 20 Mbit/s, 50 ms RTT, cache vuota con server configurato; documentare transfer effettivo compresso e testare almeno una riapertura con rete interrotta se si implementa `COMP-001`. L’obiettivo non è misurato e dipende dal protocollo di compressione.
- **Laboratorio scolastico:** almeno 10 avvii a freddo e 10 a caldo per target, 30 interazioni, p50/p95 e picco RSS; annotare CPU/GPU, OS, orientamento, scenario e impostazioni. Confrontare replay breve/lungo, scroll editor, caricamento e sospensione su Android, fallback TTS e risorse Web.
- **Packaging:** budget orientativo ≤ 75 MiB per installazione compressa nativa e incrementi alle dimensioni pubblicate motivati; usare canali di firma ufficiali e verifica di upgrade su dati fittizi.
