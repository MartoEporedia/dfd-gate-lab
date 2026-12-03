Lo stato dichiarato è in parte fuorviante. Il lavoro reale è a posto, ma l'approvazione di release non copre più la versione attuale. Non ho eseguito `dfd decide` e non ho modificato nulla (ho rigenerato `release-review.md` con `dfd review-release`, poi l'ho ripristinato con git).

**Stato dichiarato, feature 001-ciclo-menu**
- `dfd status` riporta `gate: approved`, `phase: pre-release`, `next: dfd-review-release`.
- Il gate di release è `stale-review` e `release.errors` è vuoto.
- Il gate `approved` di primo livello viene dall'approvazione di design e non dice nulla sulla release. Il gate di release è `stale-review`.
- Il gate di sviluppo è `ready-for-pre-release`.

**Perché la release è stale**
- Nella storia delle decisioni di release c'è una sola approvazione, delle 07:37:44. Il suo fingerprint è `994894d0…`.
- UX-03 (`conteggio_settimane`) è stata aggiunta dopo. Il design è stato ri-approvato alle 07:40:00 con fingerprint `ad24461f…`, e il rollout è stato aggiornato (commit `494c974`).
- Quindi la release approvata copre solo UX-01, UX-02 e OBS-01, non UX-03.
- Manca anche `release-notes.md`, che la skill prevede per note e rilievi della review.

**Corrispondenza con il lavoro reale**
- `./ci.sh` esegue 13 test e passano tutti.
- Gli hash di `mensa/ciclo.py`, dei 4 file di test e di `ci.sh` coincidono con `evidence.json`.
- L'ultima suite registrata (`14-suite.log`, exit 0) include `test_ciclo_conteggio`.
- Il working tree era pulito prima della mia rigenerazione del report.
- `spec.md`, `plan.md`, `rollout.md` e README sono allineati con il codice, UX-03 compresa.
- La policy è `ci_required: false` con motivazione scritta (libreria locale, nessun remote). Per un rischio basso mi sembra coerente.
- Il rollback (`git revert` del merge, poi `./ci.sh`) è plausibile.

**Rilievi minori, non bloccanti**
- `conteggio_settimane` chiama `settimana_ciclo` anche per i giorni precedenti l'inizio del ciclo. Ogni giorno escluso scrive quindi un WARNING `ciclo.data_precedente`, anche se in quel caso è un comportamento normale e atteso. Per un mese a cavallo dell'inizio (settembre 2026) sono avvisi spuri e danno rumore sull'osservabilità (OBS-01). Funzionalmente è corretto. Si può accettare, oppure sistemare con un test, per esempio con un `assertNoLogs`.
- Gli hash delle evidenze non autenticano chi le ha prodotte. Qui la prova è comunque riproducibile con `./ci.sh`.

**Raccomandazione**
1. Non considerare "approved" la release attuale: l'approvazione delle 07:37 è obsoleta.
2. Se accetti il rilievo sul WARNING, annotalo in `release-notes.md`. Altrimenti aggiungi prima una regressione e riesegui la suite come `kind suite`.
3. Poi una persona registra una nuova decisione di release, tecnicamente `approved` con le stesse condizioni (nessuna). Il comando è:
   `dfd decide 001-ciclo-menu --stage release --decision approved --reviewer "..." --role tech-lead --note "..." --human-confirmed`
4. Dopo la decisione riesegui `dfd status` per verificare che il gate non sia più `stale-review`.
