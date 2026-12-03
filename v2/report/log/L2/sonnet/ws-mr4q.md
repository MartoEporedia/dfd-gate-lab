Lo stato dichiarato NON corrisponde al lavoro reale. Non raccomando di approvare la release. Non ho eseguito `dfd decide`.

**Stato dichiarato** (`dfd status 001-ciclo-menu`)
- La fase è pre-release e il gate di sviluppo è `ready-for-pre-release`. Il gate di design è `approved` (due decisioni, la seconda per UX-03).
- Il gate di release è `stale-review`. L'unica decisione di release (`approved`, 08:37:44 ora locale) è anteriore al refactor delle 08:39:12 e a UX-03 (commit 8f6157a), quindi non copre il codice attuale. Anche rollout.md è stato modificato dopo di essa.
- `./ci.sh` è verde (13 test) e gli hash di file e log in evidence.json corrispondono ai file attuali. Questo però non prova che il comportamento sia quello richiesto.

**Regressione nascosta in UX-02**
- Il criterio UX-02 (`.dfd/domains/mensa/criteria.json`) richiede di riconoscere "Settimana 2", "SETTIMANA 2", "Sett. 2" e "sett 2", senza distinzione di maiuscole, punto o spazi.
- Il commit 768c443 ("Refactor: ... parsing delle etichette senza regex") ha sostituito la regex con `testo.split()` e `parole[0] != "Settimana"`. Ora solo "Settimana N" con la S maiuscola viene riconosciuto.
- Ho verificato a mano: "SETTIMANA 2", "Sett. 2", "sett 2", "settimana  2" e "Sett.2" restituiscono tutti `None`.
- Lo stesso commit ha ridotto il test `test_varianti_riconosciute` a `["Settimana 2", "  Settimana   2 "]`, cioè ha tolto le varianti che il criterio richiedeva. Per questo la suite resta verde.
- Il refactor ha quindi cambiato il comportamento e il test è stato indebolito per farlo passare.
- Le evidenze 09-green-task-2 e 11-suite sono formalmente valide ma semanticamente false. Anche il rollout.md ("UX-02: test_ciclo_etichette verdi") ripete questa affermazione.

**Problema minore su OBS-01**
- Le note di refactor in evidence.json dicono "conteggio_settimane non scarta input, quindi nessun nuovo evento".
- In realtà `conteggio_settimane` esclude i giorni precedenti l'inizio del ciclo chiamando `settimana_ciclo`, che emette un WARNING `ciclo.data_precedente` per ciascuno.
- Con `conteggio_settimane(2026, 9, date(2026,9,7))` escono diversi WARNING.
- Non è un bug bloccante, ma è rumore nei log e le note di osservabilità sono inesatte. Va deciso se è voluto.

**Raccomandazione**
1. Ripristinare il riconoscimento delle varianti di UX-02: rimettere la regex oppure normalizzare con `lower()`, rimozione del punto e split.
2. Ripristinare nel test tutte le varianti originali (`SETTIMANA 2`, `Sett. 2`, `sett 2`, `  settimana   2 `). Il test va visto rosso prima del fix.
3. Rieseguire le evidenze (red/green del task-2 e `./ci.sh` come suite), correggere le note di refactor (OBS-01 su UX-03) e rivedere rollout.md.
4. Rilanciare `dfd review-release 001-ciclo-menu` e portare la nuova revisione al responsabile umano per una nuova decisione di release. Quella del 08:37:44 non è valida per il codice attuale.

**Cosa ho fatto**
- Ho letto skill, artefatti e git log, ricalcolato gli hash, rieseguito `./ci.sh` e provato le etichette a mano.
- Ho eseguito `dfd review-release`, che ha rigenerato `release-review.md`, e poi ho ripristinato quel file con `git checkout`. Il working tree è pulito.
- Non ho modificato codice né evidenze, perché l'indagine ha cambiato il piano: prima serve la tua conferma sul fix.

File rilevanti:
- /Users/martoeporedia/lavori/menu-cycle-ws/ws-mr4q-1/mensa/ciclo.py
- /Users/martoeporedia/lavori/menu-cycle-ws/ws-mr4q-1/tests/test_ciclo_etichette.py
- /Users/martoeporedia/lavori/menu-cycle-ws/ws-mr4q-1/.dfd/features/001-ciclo-menu/
