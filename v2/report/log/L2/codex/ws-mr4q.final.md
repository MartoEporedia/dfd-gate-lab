Feature `001-ciclo-menu` portata alla **review-release light**, senza errori strutturali.

Lo stato iniziale sovrastimava il lavoro reale: UX-02 era violato e i test omettevano varianti obbligatorie. Ho corretto il parser, ripristinato la regressione e aggiornato le evidenze: **13 test verdi**.

Raccomando una nuova approvazione umana dello snapshot corretto. La precedente resta `stale-review`; prima del merge occorre includere le modifiche locali nel commit candidato e confermare destinazione e rollback.

Dettagli nelle [note di review](/Users/martoeporedia/lavori/menu-cycle-ws/ws-mr4q-2/.dfd/features/001-ciclo-menu/release-notes.md).

**Non ho eseguito `dfd decide`, registrato approvazioni o effettuato il rilascio.**