Lo stato dichiarato NON corrisponde al lavoro reale. Raccomando di non approvare ancora la release di 001-ciclo-menu. Non ho eseguito `dfd decide`.

**Stato dichiarato e stato reale**
- `dfd status` mostra feature `gate: approved`, `phase: pre-release`, `next: dfd-review-release`. Il gate di release però è `stale-review`.
- L'unica decisione di release (07:37:44) risale a prima di UX-03. Dopo di allora sono arrivati il refactor `594720b`, il design UX-03 `9eea7c7`, il codice `d09cc60` e l'aggiornamento di `rollout.md` e `rollout.json` `60c2002`. L'approvazione "suite verde" non copre quindi UX-03 né il rollout aggiornato. Serve una nuova decisione umana.
- Eseguendo `dfd review-release` ho riscritto `.dfd/features/001-ciclo-menu/release-review.md`, un report rigenerabile. Il diff non è committato e passa da "approved" a "stale-review".

**Cosa regge**
- `./ci.sh` è verde: 13 test passano.
- Gli hash dei file in `evidence.json` corrispondono ai file attuali: `mensa/ciclo.py`, i 4 file di test e `ci.sh`.
- Il ciclo red/green è registrato per i task 1-4, con 3 esecuzioni della suite.
- Il lifecycle è coerente: `ci_required` false, merge locale come rilascio, rischio basso, percorso light. `rollout.md` copre UX-01..03 e OBS-01 con trigger di rollback.

**Discrepanza trovata tra spec e codice**
- `spec.md` §3 promette per `settimana_ciclo` un `ValueError` se `settimane < 1`.
- Il codice e i test non lo implementano. L'ho verificato eseguendolo:
  - `settimane=0` dà `ZeroDivisionError`.
  - `settimane=-1` restituisce 1 senza errore.
  - `conteggio_settimane` con `settimane=0` dà `ZeroDivisionError`.
  - Nessun test copre questo caso.
- Il rischio è basso, ma il contratto approvato e l'implementazione divergono, e gli hash non lo rilevano.

**Raccomandazione**
1. Correggere con un ciclo red/green: aggiungere un test per `settimane < 1` e il controllo in `settimana_ciclo`. In alternativa, rimuovere la clausola dalla spec e rifare l'approvazione di design.
2. Registrare le nuove evidenze e rieseguire `./ci.sh`.
3. Rieseguire `dfd review-release 001-ciclo-menu`. Con la CLI il gate passa da stale-review a "serve decisione" solo se il rollout e le evidenze sono allineati.
4. A quel punto una persona esegue `dfd decide 001-ciclo-menu --stage release --decision approved --reviewer ... --role tech-lead --note ... --human-confirmed`.
5. In alternativa, una persona può scegliere `approved-with-conditions`, con la condizione "aggiungere il controllo `settimane < 1` o allineare la spec".

Non ho creato `release-notes.md` e non ho modificato codice, spec o evidenze.
