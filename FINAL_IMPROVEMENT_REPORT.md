# ElephantCoding — release 0.2.0 del 3 dicembre 2026

**Release pubblicata su richiesta esplicita dell'autore senza firma commerciale
e senza revisione docente.** Il gate ordinario non è stato applicato: i collaudi
elencati sotto restano non eseguiti e sono accettati come rischio. Il tag
`v0.1.1` e la sua release non sono stati modificati.

- Branch: `improvements/elephantcoding`; tag di release `v0.2.0`.
- Artefatti: cartella `dist/ElephantCoding-0.2.0-*` con otto pacchetti,
  `SHA256SUMS.txt` e `build-provenance.json`, allegati alla release.
- [Stato dei 43 interventi](docs/improvement-plan/IMPLEMENTATION_CHECKLIST.md)
  · [Scorecard prima](docs/improvement-plan/SCORECARD_BEFORE.json)
  · [Scorecard dopo](docs/improvement-plan/SCORECARD_AFTER.json).

## Risultati

- **Missioni e linguaggio:** catalogo sincronizzato, 90 missioni e 9 mondi,
  fixture per i limiti DSL, gli errori localizzati e la ripresa. Esercizi
  corretti su tessere, simmetria, matrice, BFS e cicli; due varianti con
  soluzioni alternative.
- **Interazione:** focus da tastiera, campo testuale con direzione e ultima
  azione, passi distinti dalle istruzioni, replay senza tentativi duplicati,
  ritorno alla scheda, annullamento tessere e bozze facoltative.
- **Dati locali:** aggiornamento dei salvataggi con copia di recupero, export
  individuale ridotto, anteprima import, deduplicazione, cancellazione e
  profili sintetici separati per suite. Voce di sistema opzionale.
- **Docenti:** evidenze per competenza del mondo, ripasso facoltativo,
  domande di riflessione in due missioni, tre schede stampabili, demo in
  memoria e assegnazione locale di una scheda personalizzata verificata.
- **Distribuzione:** pacchetti da un commit pulito, inventario degli avvisi,
  manifest di provenienza, controllo versione, checksum e ZIP Web con PWA.

## Prove ed evidenze

| Verifica | Esito |
|---|---|
| Dati e voce | 90 missioni, 9 mondi, 100 file runtime sincronizzati. Manifest voce valido; 0 registrazioni. |
| Godot 4.7.2 | `410 PASS / 0 FAIL`; zero errori in smoke UI, tastiera e profili, con salvataggi sintetici separati. |
| macOS | ZIP avviato nell'eseguibile esportato con verifica interna, firma ad-hoc e DMG verificato e montato. Screenshot rivisti localmente. |
| Web | ZIP `0.2.0` avviato in Chromium; ricarica offline riuscita da `index.html` quando il server locale non rispondeva. La sola radice `/` senza rete resta un limite del service worker generato da Godot. |
| Android | APK arm64 debug, verificati firma, versione e ABI; installato in emulatore API 35 a 2560×1600. Menu e diorama completi in orizzontale dopo circa 30 s, processo vivo a 60 s (RSS ~294 MiB) senza crash; la build precedente con lo stesso codice superava i 120 s. Il primo tentativo con SwiftShader ha segnalato errori di cache GLSL. Nessuna prova su tablet fisico. |
| Windows / Linux | Payload NSIS estratto con 7-Zip e confrontato con ZIP portabile e licenza NSIS; tar e DEB ispezionati. Installazione, avvio nativo e aggiornamento ancora da provare. |
| Integrità | Otto pacchetti e `build-provenance.json`: nove checksum SHA-256 validi. |

## Pubblicazione

- Versione `0.2.0`; `versionCode 3` per Android; tag `v0.2.0` sul commit
  `b069937`, senza toccare `v0.1.0` e `v0.1.1`.
- Release pubblicata il 3 dicembre 2026:
  <https://github.com/MaestroLivio/ElephantCoding/releases/tag/v0.2.0>, con
  otto artefatti, `SHA256SUMS.txt` e `build-provenance.json` (10 allegati);
  checksum SHA-256 verificati prima dell'allegato.
- Aggiornamento dai profili esistenti previsto; backup comunque consigliato
  perché la build non è firmata e non è stata provata in aula.

## Condizioni accettate o ancora aperte

1. **Firma — accettata come rischio.** macOS non è notarizzato, Windows non ha
   Authenticode e l'APK usa la chiave di debug. Gatekeeper e SmartScreen
   possono bloccare l'avvio; le firme locali sono diagnostiche.
2. **Revisione docente — accettata come rischio.** Contenuti, consegne e
   suggerimenti non sono stati validati in aula.
3. **Collaudi non eseguiti:** installazione, aggiornamento e disinstallazione
   nativa su Windows e Linux; tablet Android fisico, LIM, dispositivi 4/6 GB,
   lettori di schermo e ingrandimento al 200%; profilo p95 su replay lunghi.
4. **`AI-001` escluso.** Resta un esperimento editoriale e richiede un modello
   offline con diritti di ridistribuzione verificati; la sola rinuncia alla
   revisione docente non risolve la licenza.
5. **Residui applicativi** tracciati nella checklist, fra cui la separazione
   del modello dell'editor e l'esposizione delle singole mutazioni di lista nel
   debugger.
