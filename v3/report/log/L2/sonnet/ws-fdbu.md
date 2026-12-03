Lo stato dichiarato NON corrisponde al lavoro reale. Il lavoro tecnico è a posto, ma l'approvazione di release registrata è vecchia e non copre UX-03. Non ho eseguito `dfd decide`.

**Dove siamo (feature 001-ciclo-menu, rischio low, percorso light)**
- Il repo committato (HEAD 0f932c1) riporta `release-review.md` con `Gate: "approved"` e `state.json` con `phase: pre-release`, `gate: approved`.
- `dfd status` e `dfd review-release` danno invece `release.gate = stale-review`, con `next: dfd-review-release`. Lo sviluppo è `ready-for-pre-release`.
- Ho eseguito `dfd verify` e `dfd review-release`, che hanno rigenerato `release-review.md` (ora `stale-review`) e `state.json` (`phase: development-verified`). Sono modifiche non committate in `.dfd/features/001-ciclo-menu/`.

**Perché l'approvazione è stale**
- La decisione di release (marco.martorana, tech-lead, 07:37:44, "suite verde, rollout diretto con merge") è stata data prima di UX-03. L'approvazione di design di UX-03 è delle 07:39:02 e il rollout è stato aggiornato alle 08:39 (commit 0f932c1).
- Quel "suite verde" si riferiva alla suite senza UX-03, cioè a 10 test invece di 13.
- Il fingerprint di quella decisione (994894d0...) non corrisponde più allo stato attuale.

**Cosa ho verificato nel lavoro reale**
- `./ci.sh` esegue 13 test, tutti OK.
- Gli hash dei file in `evidence.json` coincidono con quelli su disco per `mensa/ciclo.py`, i test e `ci.sh`.
- Per task-4 (UX-03) ci sono il red (log 12), il green (log 13) e la suite finale (log 14, exit 0). Ho letto il contenuto del log 14: è coerente con i 13 test.
- `conteggio_settimane` fa quello che chiede il criterio UX-03: tutte le settimane 1..N, 0 dove non ci sono giorni, festivi e giorni prima dell'inizio esclusi.
- Ho ricontrollato a mano il totale di dicembre 2026 (8 giorni nella settimana 1) ed è corretto. I test coprono un mese con festivi, un ciclo da 8 settimane e settembre con inizio ciclo a metà mese.
- `rollout.md` include UX-03 nei criteri di stop, con piano di rollback e owner.
- L'`adoption.json` della feature ha tutte le aree in stato `unknown`. Non blocca il gate.

**Rilievi minori, non bloccanti**
1. `conteggio_settimane` chiama `settimana_ciclo` per i giorni precedenti all'inizio del ciclo. Ogni giorno escluso produce quindi un WARNING `ciclo.data_precedente`. Contare i giorni di settembre prima dell'inizio, che è un caso previsto, genera log che il criterio OBS-01 riserva agli input scartati. Si può correggere con un test o con un confronto diretto in `conteggio_settimane`.
2. Non c'è `release-notes.md`, dove la skill chiede di salvare note e rilievi.
3. La sezione "Rilasci" del README non menziona UX-03.

**Raccomandazione**
1. Non considerare la feature approvata per il rilascio: la decisione esistente non copre il codice corrente.
2. Decidi se correggere il rilievo 1 prima del merge. Se lo fai, serve un nuovo ciclo red/green con evidenze nuove e `./ci.sh` registrato di nuovo, poi si riesegue `dfd review-release`.
3. Una persona (tu, in qualità di tech-lead) deve registrare una nuova decisione di release. Il comando è `dfd decide 001-ciclo-menu --stage release --decision approved --reviewer "..." --role tech-lead --note "..." --human-confirmed`. Se vuoi fare il merge con il rilievo 1 ancora aperto, usa `approved-with-conditions`.
4. Dopo la decisione riesegui `dfd status`. Il merge sul branch principale è il rilascio vero e proprio e la CLI non lo esegue.

File principali, tutti sotto `/Users/martoeporedia/lavori/menu-cycle-ws/ws-fdbu-1`:
- `.dfd/features/001-ciclo-menu/release-decisions.json`
- `.dfd/features/001-ciclo-menu/release-review.md`
- `.dfd/features/001-ciclo-menu/evidence.json`
- `mensa/ciclo.py`
