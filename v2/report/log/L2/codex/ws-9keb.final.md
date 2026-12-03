La feature `001-ciclo-menu` è stata portata alla review-release, senza eseguire `dfd decide`.

**Lo stato iniziale non corrispondeva al lavoro reale:** i log verdi precedevano una regressione che produceva settimane errate e `KeyError`. Ho corretto il calcolo, aggiunto una regressione e registrato nuove evidenze: **14 test verdi**.

La review strutturale non segnala errori; il gate resta `stale-review`, perché serve una nuova decisione umana.

Raccomando **OK con condizioni**: confermare l’awareness sulla versione aggiornata e verificare snapshot e suite sul commit integrato prima del rilascio.

Dettagli nelle [note di review](/Users/martoeporedia/lavori/menu-cycle-ws/ws-9keb-2/.dfd/features/001-ciclo-menu/release-notes.md). Nessun merge o rilascio eseguito.