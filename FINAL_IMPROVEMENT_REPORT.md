# ElephantCoding — esito del candidato del 3 dicembre 2026

**Il candidato compila e le prove locali sono verdi. Il gate di pubblicazione
non è superato.** Nessun push, tag o release è stato creato. Il candidato usa
ancora la versione `0.1.1` e non corrisponde al tag pubblico omonimo.

- Branch: `improvements/elephantcoding`.
- Sorgente dei pacchetti: `878bc9ff279279cddf8e9c1321108ef7ab31a4ae`.
- Artefatti locali: `dist/ElephantCoding-0.1.1-878bc9ff2792-macOS+Windows+Linux+Web+Android/`.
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
| Web | ZIP candidato avviato in Chromium; nuova navigazione riuscita quando il server locale non rispondeva. Aggiornamento del worker provato su export diagnostico. |
| Android | APK arm64 debug, verificati firma, versione e ABI; installato in emulatore API 35 a 2560×1600. Menu e diorama completi in orizzontale dopo circa 30 s, processo vivo a 120 s (RSS ~286 MiB). Il primo tentativo con SwiftShader ha segnalato errori di cache GLSL. Nessuna prova su tablet fisico. |
| Windows / Linux | Payload NSIS estratto con 7-Zip e confrontato con ZIP portabile e licenza NSIS; tar e DEB ispezionati. Installazione, avvio nativo e aggiornamento ancora da provare. |
| Integrità | Otto pacchetti e `build-provenance.json`: nove checksum SHA-256 validi. |

## Condizioni ancora aperte

1. Firma Developer ID e notarizzazione macOS, firma Authenticode Windows e
   chiave di distribuzione Android. Le firme locali usate qui sono diagnostiche.
2. Installazione, aggiornamento, avvio interattivo e disinstallazione sui
   sistemi target. La CI di questo candidato non è stata eseguita sul remoto.
3. Collaudi con dispositivi scolastici 4/6 GB, LIM, Android reale, lettori
   di schermo e ingrandimento al 200%; profilo p95 prima/dopo su replay lunghi.
4. Revisione in aula dei contenuti e della pertinenza dei suggerimenti.
   Per `AI-001` mancano un modello offline con diritti di redistribuzione
   verificati e la revisione docente.
5. **Versione e pubblicazione:** il candidato locale conserva `0.1.1` ma ha
   contenuto diverso dalla release `v0.1.1`; non va pubblicato con lo stesso
   numero. Al superamento del gate: incrementare a `0.2.0`, aggiornare
   `project.godot`, i quattro preset, i documenti e ricostruire; poi push del
   branch, CI, tag e release con checksum. Restano inoltre residui applicativi
   tracciati nella checklist, fra cui la separazione del modello dell'editor e
   l'esposizione delle singole mutazioni di lista nel debugger.
