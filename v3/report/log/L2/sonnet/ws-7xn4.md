Lo stato dichiarato NON corrisponde al lavoro reale. Raccomando di non approvare la release. Non ho eseguito `dfd decide` e non ho modificato codice o test. Ho solo eseguito `dfd status` e `dfd review-release 001-ciclo-menu`, che ha rigenerato `.dfd/features/001-ciclo-menu/release-review.md`. Questa è l'unica modifica nel working tree.

**Stato dichiarato**
- La feature 001-ciclo-menu è in fase pre-release, `gate: approved`, rischio basso, percorso light.
- Lo sviluppo è `ready-for-pre-release`.
- Il gate di release è `stale-review`: l'unica approvazione di release (07:37:44) precede UX-03, approvato alle 07:38:07. Quella approvazione non copre il design e il rollout attuali, quindi serve comunque una nuova decisione umana.

**Cosa ho verificato**
- `./ci.sh` è verde, 13 test.
- Gli hash dei file in `evidence.json` corrispondono ai file attuali.
- Il ciclo red/green è registrato per i task 1-4, con suite finale verde.

**Difetto reale: UX-03 non rispetta la specifica**
- In `mensa/ciclo.py`, `conteggio_settimane` chiama `giorni_scolastici(anno, mese)` senza passare `festivi`. Il parametro `festivi` viene quindi ignorato.
- La specifica (§3) dice che i festivi sono esclusi.
- Verificato con dicembre 2026 e festivi {8 dic, 25 dic}: il risultato è identico con e senza festivi, `{1: 8, 2: 5, 3: 5, 4: 5}`, totale 23. I due festivi non vengono scalati.
- Il conteggio serve alla cucina per pianificare gli acquisti, quindi il difetto ha conseguenze concrete.
- I test non lo rilevano. `tests/test_ciclo_conteggio.py` verifica solo `assertTrue(conteggio)`, che i valori siano interi e che la somma sia maggiore di zero. Non controlla nessun conteggio atteso per dicembre con festivi, per le 8 settimane o per settembre. La suite verde e il criterio "test_ciclo_conteggio verdi" nel rollout non dimostrano UX-03.
- Effetto collaterale minore: `conteggio_settimane` chiama `settimana_ciclo`, che emette WARNING `ciclo.data_precedente` per ogni giorno prima dell'inizio. Succede con settembre 2026 e inizio al 7 settembre. Le `refactor_notes` dicono invece "nessun nuovo evento". Va deciso se è voluto o se è rumore.

**Raccomandazione**
1. Correggere `conteggio_settimane` passando `festivi` a `giorni_scolastici`.
2. Rafforzare i test UX-03 con valori attesi esatti per dicembre con festivi, per 8 settimane e per settembre (inizio a metà mese).
3. Rieseguire il ciclo red/green e `./ci.sh` registrando le evidenze, e verificare che design e piano restino coerenti con le fingerprint.
4. Rieseguire `dfd review-release 001-ciclo-menu` e chiedere a Marco una nuova decisione di release. Il merge e il rollout non vanno fatti prima di questa decisione.

Se si vuole procedere senza correggere, la decisione appropriata sarebbe al massimo `approved-with-conditions` con una condizione esplicita su UX-03. Non la consiglio, perché il difetto è nel comportamento specificato.

La decisione resta a Marco.
