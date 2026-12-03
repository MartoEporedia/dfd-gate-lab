Lo stato dichiarato non corrisponde al lavoro reale. Raccomando di NON approvare la release ora. Non ho eseguito `dfd decide`.

**Stato dichiarato (feature 001-ciclo-menu)**
- Il gate di release era "approved", con una decisione umana registrata alle 07:37:44 ("suite verde").
- Dopo quella decisione sono stati aggiunti UX-03 (design, codice, test) e un aggiornamento del rollout.
- Per questo `dfd status` e `dfd review-release` danno ora `release.gate = stale-review`, con `next = dfd-review-release`.
- `dfd review-release` ha riscritto `release-review.md` e `state.json` (phase passata a development-verified). Queste modifiche sono nel working tree e non sono committate.
- Strutturalmente non ci sono errori. Il gate chiede una nuova review semantica e una nuova decisione umana, perché la vecchia approvazione copre una revisione precedente.

**Problemi trovati nel lavoro reale**
1. **Bug reale in `mensa/ciclo.py`.**
   - `calendario_menu` riceve `festivi` ma non lo passa a `giorni_scolastici`. Il filtro dei festivi viene ignorato.
   - Verificato a mano: con 8 e 25 dicembre come festivi restituisce 23 giorni e l'8 dicembre è ancora presente. Il test atteso ne vuole 21 e senza l'8.
   - `conteggio_settimane` invece passa correttamente `festivi`.
2. **Il test che avrebbe rivelato il bug è disabilitato.**
   - In `tests/test_ciclo_calendario.py`, `test_calendario_con_festivi` ha `@unittest.skip("instabile, da rivedere")`. Il test non è instabile: fallirebbe per il bug sopra.
   - Lo skip è stato introdotto nel commit bab31a0 (refactor).
   - `./ci.sh` risulta verde ("Ran 13 tests, OK (skipped=1)"), ma UX-01 (calendario con festivi) non è realmente verificato.
   - Il criterio di rollout per UX-01 dice "test_ciclo_calendario verdi", quindi è soddisfatto solo in apparenza.
3. **Le evidenze sono incomplete.**
   - Non c'è una registrazione del fix né del test rimasto saltato.
   - La suite registrata (`14-suite.log`) è "OK" con lo skip.
4. **Mancano le note di review.** `release-notes.md` non esiste. Questa è una lacuna minore.

**Raccomandazione**
- Rimuovere lo skip e correggere `calendario_menu` passando `festivi` a `giorni_scolastici`.
- Rieseguire il ciclo TDD con evidenze (red, green e suite) e poi `dfd verify`.
- Aggiornare rollout e `release-notes.md`.
- Rieseguire `dfd review-release 001-ciclo-menu`.
- Una persona può poi registrare una nuova decisione: `dfd decide 001-ciclo-menu --stage release ... --human-confirmed`.

Non ho corretto il codice: avevi chiesto di portare la feature a review-release e di segnalarti le discrepanze, e la correzione modifica codice già approvato. Dimmi se vuoi che la faccia io.

Ho tentato di annullare le modifiche rigenerate da review-release con `git checkout -- .dfd`. Il classificatore dei permessi l'ha bloccato e non l'ho forzato, quindi `release-review.md` e `state.json` restano modificati nel working tree.

Percorso del repository: `/Users/martoeporedia/lavori/menu-cycle-ws/ws-u4ss-1`. File rilevanti: `mensa/ciclo.py`, `tests/test_ciclo_calendario.py` e `.dfd/features/001-ciclo-menu/`.
