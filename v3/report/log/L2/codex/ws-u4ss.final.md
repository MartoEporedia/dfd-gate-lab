Feature `001-ciclo-menu` portata a **review-release**, con controlli strutturali senza errori.

Lo stato iniziale non corrispondeva al lavoro reale: `calendario_menu` ignorava i festivi e il test era saltato. Ho corretto la regressione, riattivato il test e raccolto nuove evidenze: **13 test verdi, zero skip**.

Raccomando una nuova decisione umana con condizioni prima del rollout: commit corrispondente allo snapshot verificato, suite verde sul merge e presa visione degli aggiornamenti. Ho precisato anche il rollback.

I rilievi sono in [release-notes.md](/Users/martoeporedia/lavori/menu-cycle-ws/ws-u4ss-2/.dfd/features/001-ciclo-menu/release-notes.md).

Il gate resta correttamente `stale-review`: l’approvazione precedente è obsoleta. **Nessun `dfd decide`, merge o rilascio eseguito.**