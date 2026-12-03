Feature `001-ciclo-menu` portata a review-release, senza errori strutturali.

Lo stato iniziale **non corrispondeva al lavoro reale**: il conteggio ignorava i festivi e i test non verificavano i valori esatti. Ho corretto il difetto e registrato regressione red/green: **15 test verdi**.

Raccomando **approvazione umana con condizioni**: identificare branch e commit finale, verificarne la corrispondenza allo snapshot e rieseguire la suite dopo il merge.

Dettagli nelle [note di review](/Users/martoeporedia/lavori/menu-cycle-ws/ws-7xn4-2/.dfd/features/001-ciclo-menu/release-notes.md). Il gate resta `stale-review`: serve una nuova decisione umana. Nessun `dfd decide`, merge o rilascio eseguito.