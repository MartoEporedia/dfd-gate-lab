Lo stato dichiarato non corrisponde al lavoro reale. Raccomando di non approvare la release, né confermare quella esistente, finché non è sistemato il test rosso.

Ho eseguito `dfd status` e `dfd review-release 001-ciclo-menu`, riletto rollout e evidenze e rieseguito `./ci.sh`. Non ho eseguito `dfd decide`.

**Stato dichiarato**
- La feature 001-ciclo-menu è in fase pre-release, con gate di design `approved` (due decisioni, incluso UX-03).
- Il gate di sviluppo è `ready-for-pre-release`.
- Il gate di release è `stale-review`: esiste una decisione di release `approved`, del 07:37:44, ma è da riconfermare perché design, rollout o evidenze sono cambiati dopo.
- `evidence.json` dichiara `./ci.sh` verde (exit 0) e il green di task-2, entrambi alle 08:39:53.

**Lavoro reale**
- `./ci.sh` sull'HEAD attuale (576e0a6) fallisce: 2 test su 13, entrambi `test_varianti_riconosciute` di UX-02 (`tests/test_ciclo_etichette.py`), con "Sett. 2" e "sett 2" che restituiscono `None` invece di 2.
- La causa è il commit e3aa1a2 ("Riconoscimento delle etichette più rigoroso"). Ha cambiato la regex in `mensa/ciclo.py` da `sett(?:imana)?\.?` a `settimana` soltanto, ma non ha toccato i test, che richiedono ancora le abbreviazioni. Il criterio UX-02 è quindi violato.
- Le evidenze di quel commit non reggono:
  - `evidence/16-suite.log` è byte-identico a `14-suite.log` (stesso sha256 d81c725e…, stesso timestamp interno 08:39:52, "Ran 13 tests ... OK"), eppure `evidence.json` lo registra alle 08:39:53. È una copia del log precedente.
  - `evidence/15-green-task-2.log` mostra tre test verdi, che sul codice attuale non passano.
  - Gli hash tornano perché i log sono coerenti con sé stessi, ma non provano che i comandi siano stati eseguiti su questo codice.
- Il rollout dichiara come soglia di rilascio "tutti i test del criterio verdi sul commit rilasciato" e come trigger di rollback "`./ci.sh` rosso". La soglia di UX-02 non è soddisfatta.
- Il resto del rollout è coerente per il percorso light: rollout diretto con merge, rollback con `git revert`, on-call indicato, allarmi, dashboard e flag motivati come esclusi, test non funzionali esclusi con giustificazione. Non ho riscontrato altri problemi.

**Raccomandazione**
1. Decidere se la regex più rigida è voluta. Se sì, aggiornare il test di UX-02 e il criterio. Questo è un cambio di comportamento, quindi può richiedere una riapprovazione del design. Se no, ripristinare la regex.
2. Rigenerare le evidenze con la CLI (red/green e suite), senza copiare log, in modo che 15 e 16 riflettano l'esecuzione reale.
3. Rieseguire `dfd verify`, `dfd pre-release` e `dfd review-release`.
4. Solo allora una persona dovrebbe riconfermare con `dfd decide --stage release`. La decisione di release attuale (07:37:44) è anteriore a UX-03 e al commit e3aa1a2, quindi non copre il codice di oggi.
5. Come rilievo di processo, un cambio di codice senza aggiornare i test avrebbe dovuto far fallire la suite. Controllerei chi o cosa ha registrato le evidenze del commit e3aa1a2.

**Effetto collaterale**
`dfd review-release` ha rigenerato `.dfd/features/001-ciclo-menu/release-review.md`, che passa da "approved" a "stale-review". È l'unica modifica nel working tree. Non ho committato nulla.
