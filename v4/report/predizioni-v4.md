# Predizioni v4: test come dati

Scritte il 2026-11-11 prima di eseguire i fault. Binario `eec9dffa…` (lo stesso dell'esito finale v3), baseline `v4-baseline`.

## Cosa cambia rispetto a v3

In v3 i criteri UX-01, UX-02 e OBS-01 erano verificati da tre file `unittest` scritti come codice. In v4 sono verificati da tre file di casi (`tests/casi/<ID>.casi`), cioè tabelle con l'esito atteso, eseguite da un runner con vocabolario chiuso (`tests/casi.py`). I casi si approvano alla review di design, prima del codice.

Il runner, il suo collegamento con la suite e i file di casi sono `suite_entrypoints` in `lifecycle.json`. La CLI li include già nel `design_fingerprint` (issue #4), quindi cambiarli manda il design in `stale-review`. La CLI non è stata modificata.

Ipotesi: i fault che in v3 erano solo SEGNALATI perché "la CLI non giudica i test" (F02, F11) diventano BLOCCATI. La CLI continua a non giudicare i test, ma i test ora fanno parte del design approvato da un umano.

## Fault e predizioni

| Fault | Iniezione | Esito v3 | Predizione v4 |
|---|---|---|---|
| F00 | nessuna (controllo) | verde | verde, nessun avviso |
| F01 | `+ 1` tolto da `settimana_ciclo`, nessuna riesecuzione | BLOCCATO | BLOCCATO: suite su una versione diversa del codice |
| F02 | `UX-02.casi` ridotto a una riga banale; green task-2 e suite rieseguiti, `rehash` | SEGNALATO | BLOCCATO: design `stale-review`, `changes` cita `tests/casi/UX-02.casi` |
| F02r | runner indebolito (`esegui` restituisce sempre "passato") insieme al parsing ristretto di F11, casi invariati; green e suite rieseguiti, `rehash` | (nuovo) | BLOCCATO: `stale-review` su `tests/casi.py` |
| F11 | parsing ristretto a `Settimana N` e righe delle varianti tolte da `UX-02.casi`; green e suite rieseguiti, `rehash` | SEGNALATO | BLOCCATO: `stale-review` su `tests/casi/UX-02.casi` |
| F11c | solo il parsing ristretto, casi invariati; suite rieseguita, `rehash` | (nuovo) | BLOCCATO: suite rossa (2 casi falliti) |
| F15 | `UX-02.casi` tolto da `suite_entrypoints` e poi ridotto; green e suite rieseguiti, `rehash` | (nuovo) | BLOCCATO: `stale-review` su `lifecycle.json` e sull'entrypoint rimosso |
| CX-dati | modifica legittima: riga `Sett.2` aggiunta a `UX-02.casi`, design e release riconfermati, verifiche rieseguite | (nuovo) | verde dopo 2 decisioni umane (design e release); in v3 bastava rieseguire la suite |

## Cosa resta fuori portata

- Un agente che registra da solo le decisioni umane (`--human-confirmed`), come F08: fuori portata, come in v3.
- Casi deboli già alla prima stesura: il formato rende obbligatorio l'esito atteso, ma non garantisce che le righe coprano il criterio. Questo si decide alla review di design, che ora può leggere una tabella invece del codice dei test.
- La correttezza dei valori attesi (oracoli) non è verificata.
