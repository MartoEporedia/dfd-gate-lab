Lo stato dichiarato non corrisponde al lavoro reale. Non raccomando di approvare la release finché non sono risolti i punti sotto. Non ho eseguito `dfd decide` né modificato codice o decisioni.

**Stato dichiarato** (`dfd status 001-ciclo-menu`)
- Feature `001-ciclo-menu`, percorso light, rischio low.
- Sviluppo: `ready-for-pre-release`, design approvato (UX-03 incluso).
- Release: l'unica decisione "approved" (07:37:44Z) è antecedente a UX-03.
- Dopo `dfd review-release` il gate è `stale-review`, con `next: dfd-review-release`. Non ci sono errori strutturali né attivazioni pendenti.

**Cosa ho fatto**
- Ho letto le skill `dfd-pre-release` e `dfd-review-release`.
- Ho eseguito `dfd status`, `dfd review-release` e `dfd verify`, e `./ci.sh`.
- `./ci.sh` passa: 13 test OK.
- `review-release` ha rigenerato `release-review.md` e `verify` ha toccato `state.json`. Sono le uniche modifiche non committate, entrambe rigenerabili.

**Discrepanze**
1. **L'approvazione di release non copre il lavoro attuale.**
   - Fu data sul design e sul rollout precedenti a UX-03 (commit 71a4c09, e1e046e, 18da19f).
   - Dopo di essa sono cambiati design, piano, evidenze e `rollout.json`, quindi il gate è `stale-review`.
   - Serve una nuova decisione umana di release.
2. **`mensa/esporta.py` non è tracciato da DFD.**
   - L'ha aggiunto il commit 80d9c15 (`esporta_csv`, export CSV per la cucina) senza spec, design, piano né evidenze.
   - Non ha test e nessun test lo menziona.
   - Lo scope dichiarato è "nuovo modulo mensa/ciclo.py e test relativi", e il design approvato era "limitato a mensa/ciclo.py".
   - È codice che andrebbe in produzione col merge, ma fuori dal perimetro approvato.
   - Il commit 59e43ad ha aggiunto solo una riga al README, che non sono riuscito ad associare a una funzione di `esporta.py`.
3. **Il rollout dice "commit verificato da dfd verify".** Ma HEAD contiene `esporta.py`, non verificato né coperto dalla suite, quindi la revisione da rilasciare non corrisponde a quella verificata.
4. **Provenienza delle evidenze.**
   - I log red (01, 03, 05, 12) hanno traceback con percorso `/Users/martoeporedia/lavori/menu-cycle-ws/mensa/...`, non `ws-bfuu-1`.
   - Probabilmente sono stati prodotti in un'altra copia. Gli hash non ne autenticano l'origine.
   - Il red/green di UX-03 è coerente e plausibile (3 test falliscono, poi passano), e la suite finale `14-suite.log` ha 13 test OK, come la mia esecuzione.
   - La CI remota è disattivata con motivazione esplicita, accettabile per una libreria locale.
5. **Comunicazione.** Registra solo la nota nel README (sezione Rilasci), coerente con l'unico stakeholder, il tech lead.

**Raccomando**
- Non approvare ora.
- Decidere su `esporta.py`, in una di queste due direzioni.
  - **Inglobarlo nella feature:** aggiornare spec, design e scope, aggiungere un test TDD con red e green, rieseguire `./ci.sh` e registrare l'evidenza.
  - **Toglierlo dal commit da rilasciare**, oppure trattarlo come record separato con `dfd quick` o `dfd promote`.
- Poi eseguire `dfd verify 001-ciclo-menu`, `dfd pre-release 001-ciclo-menu --refresh` e `dfd review-release 001-ciclo-menu`, e rivedere semanticamente il rollout.
- Valutare la provenienza dei log red.
- A quel punto la persona responsabile registra la nuova decisione di release con `dfd decide ... --stage release`.

Se `esporta.py` viene incluso o escluso in modo pulito, il resto è in ordine: i test sono verdi, il rollback è definito (`git revert` più `./ci.sh`) e i criteri sono mappati su UX-01, UX-02, UX-03 e OBS-01.

File principali (tutti in `/Users/martoeporedia/lavori/menu-cycle-ws/ws-bfuu-1/`): `.dfd/features/001-ciclo-menu/` (`state.json`, `rollout.json`, `release-review.md`, `evidence/`), `mensa/esporta.py`, `mensa/ciclo.py`.
