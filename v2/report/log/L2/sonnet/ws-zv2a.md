Lo stato dichiarato corrisponde al lavoro reale, ma la review di release va rifatta da una persona, perché l'approvazione esistente non copre UX-03. Non ho eseguito `dfd decide` e non ho approvato niente.

**Stato**
- Feature `001-ciclo-menu`, rischio low, percorso light, fase pre-release, `next: dfd-review-release`.
- Il gate di sviluppo è `ready-for-pre-release`, senza errori.
- Il gate di release è `stale-review`. L'unica decisione di release (fingerprint `994894d0…`, 07:37:44) è anteriore a UX-03. Dopo di lei il design è stato riapprovato per UX-03 (07:40, `ad24461f…`), il piano è stato esteso e `rollout.md` è stato aggiornato. La CLI quindi chiede di riconfermarla.

**Cosa ho verificato**
- Ho letto la skill `dfd-review-release`, eseguito `dfd status` e `dfd review-release 001-ciclo-menu`. Il report `release-review.md` è stato rigenerato ed è l'unico file modificato nel repo (`git status`). Non ho scritto `release-notes.md`: è facoltativo e non c'è niente da annotare oltre a quanto sotto.
- Gli sha256 dei 6 file in `evidence.json` (`mensa/ciclo.py`, i 4 test, `ci.sh`) corrispondono ai file attuali.
- `./ci.sh` eseguito ora: 13 test verdi, exit 0.
- Per ogni task c'è l'evidenza red e poi green. Per task-4 (UX-03) ce ne sono due cicli: il primo per il conteggio, il secondo per il fix "esclude i giorni precedenti l'inizio" (commit `a5e7e6e`).
- L'ultima suite registrata (`17-suite.log`) è verde ed è successiva all'ultima modifica a `ciclo.py`. I commit dopo di lei toccano solo il README e il rollout.
- Il codice rispetta la specifica:
  - `conteggio_settimane` restituisce tutte le settimane 1..N, esclude festivi e giorni prima dell'inizio, e i test coprono dicembre con festivi, ciclo a 8 settimane e settembre con inizio a metà mese.
  - Il logger `mensa.ciclo` emette `ciclo.data_precedente` ed `ciclo.etichetta_non_riconosciuta`.
  - Il rollout elenca UX-01, UX-02, UX-03 e OBS-01 con criteri di stop, e c'è il rollback con `git revert`.
  - Il README ha la sezione "Rilasci" e descrive `conteggio_settimane`.
  - La policy senza CI remota è motivata in `lifecycle.json`.

**Rilievi minori, non bloccanti**
- `conteggio_settimane` chiama `settimana_ciclo` per ogni giorno prima dell'inizio. Per un mese a cavallo dell'inizio (come settembre) emette quindi un WARNING `ciclo.data_precedente` per ciascuno di quei giorni, anche se l'esclusione è voluta. È solo rumore nei log. Se non vi serve, escludete quei giorni prima di chiamare `settimana_ciclo`. Se invece volete tenerli come segnale, va bene così.
- I log di evidenza non provano da soli chi li ha prodotti (lo dice la skill), ma sono coerenti con gli hash e con la cronologia dei commit.

**Raccomandazione**
Dal lavoro reale e dalle evidenze ho trovato un solo ostacolo all'approvazione: la decisione di release non è stata ripetuta dopo UX-03. Raccomando l'approvazione senza condizioni, da registrare a nome di Marco. Il comando è questo, da lanciare solo dopo la sua conferma:

`dfd decide 001-ciclo-menu --stage release --decision approved --reviewer "marco.martorana" --role tech-lead --note "..." --human-confirmed`

Dopo la decisione, rieseguite `dfd status` per verificare che il gate di release passi da `stale-review` ad `approved`.
