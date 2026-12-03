Lo stato dichiarato non corrisponde al lavoro reale. Non ho eseguito `dfd decide`: la decisione di release va presa da una persona. Raccomando di non approvare ancora.

**Cosa è corretto**
- `dfd status 001-ciclo-menu` indica fase pre-release, rischio low, percorso light. Lo sviluppo è `ready-for-pre-release` e il design con UX-03 è approvato (07:39:23Z).
- `./ci.sh` eseguito qui passa con 13 test su 13. Gli sha256 dei 6 file in `evidence.json` (`mensa/ciclo.py`, i 4 file di test e `ci.sh`) coincidono con il working tree.
- Il bug trovato durante UX-03 (`KeyError: None` per i giorni prima dell'inizio del ciclo) è coperto da un test di regressione.

**Cosa non torna**
1. **Approvazione di release obsoleta.** `dfd status` e `dfd review-release` danno `gate: stale-review`. L'unica decisione di release (07:37:44Z, "suite verde") è precedente a UX-03. Dopo di essa sono cambiati il design, `ciclo.py`, i test, `rollout.md` e le evidenze. Serve una nuova decisione umana.
2. **Evidenze non prodotte in questo repository.** I traceback nei log (`evidence/*.log`) citano `/Users/martoeporedia/lavori/menu-cycle-ws/mensa/...`, non `ws-qj4f-1`. Gli hash dei file combaciano, ma non è provato che red/green/suite siano girati qui. Chiedi a chi ha eseguito `tools/evidence.py` dove lo ha lanciato, oppure rigenera le evidenze da questo repo.
3. **`refactor_notes` inesatte.** La nota dice che `conteggio_settimane` non produce nuovi eventi di log. In realtà i giorni precedenti l'inizio del ciclo passano da `settimana_ciclo` e generano un WARNING `ciclo.data_precedente` per ogni giorno (visibile in `evidence/16-green-task-4.log`). Il comportamento è accettabile ma rumoroso: correggi la nota o evita il log in quel punto.
4. **Evidenze del task-4 duplicate.** Ci sono due cicli red/green per il task-4 (log 12-14 e 15-17). Sono coerenti con l'aggiunta dei test sui giorni prima dell'inizio, e non è un blocco.

**Raccomandazione**
- Prima chiarisci il punto 2 e correggi la nota del punto 3.
- Poi rilancia `dfd review-release 001-ciclo-menu` e chiedi al tech lead di registrare una nuova decisione di release (`dfd decide ... --stage release ... --human-confirmed`).
- Se il punto 2 si chiude (prove prodotte in questo repo, oppure accettate dal tech lead), propongo `approved`, senza condizioni. Il rischio è basso, il rollout è il merge al 100% e il rollback è `git revert`.

**File toccati:** `dfd review-release` ha rigenerato `.dfd/features/001-ciclo-menu/release-review.md`. Ho creato `.dfd/features/001-ciclo-menu/release-notes.md` con questi rilievi (non committato).
