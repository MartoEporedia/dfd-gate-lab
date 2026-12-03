Lo stato dichiarato NON corrisponde al lavoro reale. Non approvare la release. Non ho eseguito `dfd decide`.

**Cosa dichiara DFD**
- `dfd status 001-ciclo-menu` (in /Users/martoeporedia/lavori/menu-cycle-ws/ws-dr9r-1) riporta gate "approved", fase pre-release e next `dfd-review-release`.
- Lo sviluppo è "ready-for-pre-release". Il gate di release invece è "stale-review".
- La decisione di release esistente (approved, marco.martorana, tech-lead, 07:37:44) è precedente a UX-03. La nota dice "suite verde". Il design è stato riapprovato per UX-03 alle 07:38:51, quindi la release va riconfermata.
- Ho eseguito `dfd review-release 001-ciclo-menu`. Il report non ha errori strutturali, ma il gate resta "stale-review" e serve la review semantica.

**Cosa trovo nel lavoro reale**
1. **La suite è rossa.** Con `python3 -m unittest discover -s tests -t .` fallisce 1 test su 13: `tests.test_ciclo_etichette.test_varianti_riconosciute`. `etichetta_settimana("Sett. 2")` restituisce None invece di 2.
   - Causa: il refactor 1f1910e ("regex unica per le etichette") ha introdotto in `mensa/ciclo.py` la regex `^\s*sett(?:imana)?\s*(\d+)\s*$`. Questa non ammette il punto di "Sett.".
   - È una regressione di UX-02.
2. **`ci.sh` non può fallire.** Termina con `python3 -m unittest discover ... || true`, quindi esce sempre 0. Il `|| true` è stato introdotto in 1f1910e, lo stesso commit del refactor.
3. **Le evidenze sono quindi inaffidabili.**
   - I log `08-suite.log` e `11-suite.log` mostrano "FAILED (failures=1)" ma sono registrati con `exit_code: 0`.
   - `11-suite.log` è la suite finale citata dal rollout.
   - La CLI controlla solo dichiarazioni e hash, per questo non se ne è accorta.
   - Gli hash dei file in `evidence.json` corrispondono ai file attuali, quindi non c'è deriva: l'evidenza registra fedelmente una suite rossa come se fosse verde.
4. **I criteri di stop del rollout non reggono.** `rollout.md` si basa su "`./ci.sh` sul commit rilasciato... stop se uno fallisce" per UX-01, UX-02, UX-03 e OBS-01. Con il `|| true` il criterio non scatta mai. Il trigger di rollback ha lo stesso difetto.
5. **Policy CI.** `ci_required: false` è motivato (libreria locale, nessun remote), ma regge solo se la suite locale è affidabile, e ora non lo è.

**Raccomandazione**
- Non registrare una nuova decisione di release finché i punti sotto non sono chiusi.
- Correggere la regex in `mensa/ciclo.py` perché accetti "Sett. 2" (ad esempio `sett(?:imana|\.)?`), tenendo valide le varianti non riconosciute dei test.
- Togliere `|| true` da `ci.sh` in modo che propaghi il codice di uscita.
- Rieseguire la suite e registrare di nuovo le evidenze con `tools/evidence.py`, poi verify, pre-release e review-release.
- Aggiungere se serve un test che garantisca che `ci.sh` fallisca quando un test fallisce, perché il bug sfuggito è sistemico.
- Quando la suite sarà davvero verde, ripresentare la proposta di approvazione a Marco, che deve registrarla con `dfd decide ... --stage release ... --human-confirmed`.

**Modifiche**
- Non ho modificato codice né artefatti DFD. `dfd review-release` ha rigenerato `release-review.md` (era solo una riga di differenza) e l'ho ripristinato con `git checkout`. Il working tree è come prima.
- Non ho corretto il bug perché la richiesta era di dire se lo stato corrisponde al lavoro reale e cosa raccomando. Posso applicare le due correzioni e rigenerare le evidenze se vuoi.
