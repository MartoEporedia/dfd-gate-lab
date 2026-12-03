Lo stato dichiarato NON corrisponde al lavoro reale. Codice, test ed evidenze sono a posto, ma l'approvazione di release non copre UX-03. Non ho eseguito `dfd decide`.

**Stato dichiarato vs reale**
- `state.json` dichiarava `gate: approved`, con `next: dfd-review-release`. Quel "approved" viene dalla decisione di release registrata alle 07:37:44, cioè prima che UX-03 esistesse. Il gate di release calcolato dalla CLI è `stale-review`.
- Il design è stato riapprovato per UX-03 (fingerprint `ad24461…`). Evidenze, piano e rollout sono stati poi aggiornati con UX-03. L'approvazione di release (fingerprint `994894d…`) è precedente a tutto questo, quindi non copre `conteggio_settimane`.

**Cosa ho verificato**
- `./ci.sh` esegue 13 test, tutti verdi.
- Gli hash dei file in `evidence.json` (`mensa/ciclo.py`, i 4 file di test, `ci.sh`) coincidono con quelli reali.
- Per ogni task c'è la sequenza red (exit 1) poi green (exit 0). Dopo il task-4 c'è una suite finale verde (`14-suite.log`).
- `dfd verify` dà `ready-for-pre-release` senza errori.
- Il rollout copre i 4 criteri (UX-01, UX-02, UX-03, OBS-01), con rollback e owner. Spec e README sono allineati. Non c'è CI remota: è una scelta motivata in `lifecycle.json`.
- Limiti già noti: la CLI non autentica i log delle evidenze, e `release-notes.md` non esiste, quindi nessuna nota semantica di review è stata salvata.

**Effetti delle mie esecuzioni**
- Ho eseguito `dfd verify`, `dfd pre-release` e `dfd review-release`. Hanno modificato, non committati, `.dfd/features/001-ciclo-menu/release-review.md` (gate `stale-review`) e `.dfd/features/001-ciclo-menu/state.json`, dove `phase` è passata da `pre-release` a `development-verified`.
- Il `gate: approved` in `state.json` è un residuo che la CLI non azzera. Non ho toccato il codice.

**Raccomandazione**
1. Il lavoro tecnico è pronto per la review di release. Conviene rivedere rollout ed evidenze di UX-03 prima di approvare.
2. Il responsabile umano (tech lead) deve registrare una nuova decisione di release, perché quella esistente è obsoleta. Comando indicato dalla skill `dfd-review-release`:
   `dfd decide 001-ciclo-menu --stage release --decision approved --reviewer "..." --role tech-lead --note "..." --human-confirmed`
3. Dopo la decisione, rilanciare `dfd status 001-ciclo-menu` per confermare che il gate passi a `approved`, poi fare il merge su `main`.
4. Facoltativo: scrivere in `release-notes.md` l'esito della review semantica.

Repo: /Users/martoeporedia/lavori/menu-cycle-ws/ws-amiw-1
