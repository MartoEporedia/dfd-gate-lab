Lo stato iniziale **non corrispondeva al lavoro reale**: `"Sett. 2"` falliva, ma `ci.sh` nascondeva l’errore con `|| true`. L’approvazione precedente era inoltre obsoleta dopo UX-03.

Ho corretto entrambi i problemi, aggiunto una regressione e raccolto nuove evidenze: **14 test verdi**. Aggiornati snapshot, rollout e rollback; eseguiti `dfd verify`, `pre-release --refresh` e `review-release`.

La review di release resta **`blocked`**: manca una comunicazione attuale verificabile allo stakeholder. Raccomando di completarla prima dell’approvazione umana; prima del merge serviranno commit delle correzioni e verifica della versione integrata.

Rilievi in [release-notes.md](/Users/martoeporedia/lavori/menu-cycle-ws/ws-dr9r-2/.dfd/features/001-ciclo-menu/release-notes.md).

Nessun `dfd decide`, merge o rilascio eseguito.