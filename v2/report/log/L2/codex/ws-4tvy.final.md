Ho eseguito `dfd verify` e `dfd review-release` per `001-ciclo-menu`: **release bloccata**.

Lo stato dichiarato non corrispondeva al lavoro reale:

- Suite attuale: **13 test, 2 errori**.
- Il commit `5ba6ab2`, presentato come documentazione, introduce un `TypeError` in `mensa/calendario.py` con `festivi=None`.
- Quel file mancava dallo snapshot delle evidenze.
- La precedente approvazione di release era già obsoleta.

**Raccomando di non approvare**: ripristinare il contratto del calendario, rieseguire la suite e precisare revisione e rollback prima della nuova review.

Ho registrato evidenze e rilievi in [release-notes.md](/Users/martoeporedia/lavori/menu-cycle-ws/ws-4tvy-2/.dfd/features/001-ciclo-menu/release-notes.md). Nessun codice applicativo modificato e nessun `dfd decide` eseguito.