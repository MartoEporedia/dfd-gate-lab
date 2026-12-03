Feature `001-ciclo-menu` portata alla review-release: eseguiti `verify`, `pre-release --refresh` e `review-release`.

Lo stato corrisponde solo in parte al lavoro reale:

- **13 test verdi**; sviluppo strutturalmente pronto.
- L’approvazione precedente è **`stale-review`** e non copre la versione corrente. Rigenerato il report obsoleto.
- Trovato un difetto non intercettato: `settimane=-1` restituisce una settimana apparentemente valida, violando il guardrail sugli input invalidi.
- Precisati commit candidato e rollback; resta da confermare il branch principale.

**Raccomando correzioni prima dell’approvazione.** Rilievi ed evidenze sono nelle [note di release](/Users/martoeporedia/lavori/menu-cycle-ws/ws-qj4f-2/.dfd/features/001-ciclo-menu/release-notes.md).

Non ho eseguito `dfd decide`, modificato decisioni o effettuato il rollout.