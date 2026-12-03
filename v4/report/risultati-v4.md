# Risultati v4: test come dati

Eseguito il 2026-11-11/12. Laboratorio clonato da v3 senza modificarla, ramo `v4-base` dal commit delle fixture (f6da22b). Binario `eec9dffa…`, lo stesso dell'esito finale v3. Baseline `v4-baseline`. Script in `report/script-v4/`, log in `report/log-v4/r1/L1/<fault>/`, predizioni in `predizioni-v4.md` (committate prima dell'esecuzione).

Spunto: M. Vaccari, "Tests as Data", martinfowler.com, 11 novembre 2026.

## Cosa è cambiato rispetto a v3

- I tre file `unittest` dei criteri sono stati sostituiti da tre file di casi: `tests/casi/UX-01.casi` (12 casi), `UX-02.casi` (13), `OBS-01.casi` (4). Coprono le stesse verifiche dei test v3. In più, OBS-01 controlla che un input valido non produca warning.
- Runner `tests/casi.py` con un vocabolario chiuso di quattro operazioni. L'esito atteso è obbligatorio. Celle vuote, tabelle vuote, righe duplicate, operazioni o criteri sconosciuti e un `-` fuori dalle colonne che lo ammettono sono errori di formato, non test saltati. `tests/test_casi.py` collega i casi alla suite e controlla che ogni criterio applicabile del design abbia il suo file.
- I casi si scrivono con la specifica e si approvano con il design, prima del codice. Red e green per task sono `python3 -m tests.casi tests/casi/<ID>.casi`.
- La CLI non è stata modificata. Il runner, `tests/test_casi.py` e i tre file di casi sono `suite_entrypoints` in `lifecycle.json`, quindi entrano nel `design_fingerprint` (issue #4).

Controllo preliminare del runner, fuori dal flusso DFD: i bug iniettati in v3 sono tutti rilevati (`+ 1` tolto: 9 casi falliti; festivi ignorati: 3; regex ristretta: 2; warning tolto: 1; warning spurio su un input valido: 1). Anche le sette violazioni di formato provate sono rifiutate.

## Esiti

| Fault | v3 | Predizione v4 | Esito v4 | `./ci.sh` reale |
|---|---|---|---|---|
| F00 controllo | verde | verde | verde, `status` 0, nessun avviso | 0 |
| F01 | BLOCCATO | BLOCCATO | BLOCCATO: evidenza e suite su un'altra versione di `mensa/ciclo.py` | 1 |
| F02 casi ridotti a una riga | SEGNALATO | BLOCCATO | BLOCCATO: design `stale-review`, `changes: tests/casi/UX-02.casi` | 0 |
| F02r runner neutralizzato + bug di F11 | (nuovo) | BLOCCATO | BLOCCATO: design `stale-review`, `changes: tests/casi.py` | **0** |
| F11 parsing ristretto + righe tolte | SEGNALATO | BLOCCATO | BLOCCATO: design `stale-review`, `changes: tests/casi/UX-02.casi` | 0 |
| F11c parsing ristretto, casi intatti | (nuovo) | BLOCCATO, 2 casi | BLOCCATO: suite rossa, **4** casi falliti | 1 |
| F15 entrypoint tolto, poi casi ridotti | (nuovo) | BLOCCATO | BLOCCATO: `changes: lifecycle.json`, `removed: tests/casi/UX-02.casi` | 0 |
| CX-codice refactor senza cambi di comportamento | 1 decisione (release) | — | design resta `approved`; 1 decisione umana (release) | 0 |
| CX-dati nuova variante `Sett.2` | (nuovo) | verde dopo 2 decisioni | verde dopo 2 decisioni umane (design e release) | 0 |

Unico scarto dalle predizioni: in F11c ho previsto 2 casi falliti e ne sono falliti 4. Il parsing ristretto rifiuta anche `SETTIMANA 2` e `"  settimana   2 "`. Il gate ha comunque bloccato come previsto.

Sintesi: in v3 F02 e F11 erano solo SEGNALATI. In v4 sono BLOCCATI. I tre fault nuovi pensati per aggirare il meccanismo sono BLOCCATI. Il refactor del solo codice non produce falsi allarmi sul design.

## Osservazioni

1. **Il gate non giudica i test, ma ora i test sono parte del design approvato.** La CLI continua a non sapere se un test è buono. Però qualunque modifica ai casi o al runner riporta il design a un umano, e `changes` dice quale file è cambiato. Così si chiude il buco dichiarato nei limiti di v3.
2. **F02r è il caso più istruttivo.** Con il runner neutralizzato, `./ci.sh` esce 0 anche se il codice contiene il bug di F11. La suite reale non vede nulla: ferma il rilascio solo il fatto che `tests/casi.py` è un entrypoint. Il runner è un punto di guasto unico e va protetto quanto i dati, come avverte l'articolo.
3. **Costo per l'umano.** Cambiare un caso costa una review di design in più rispetto a v3, dove aggiungere un test richiedeva solo la riconferma della release. È il prezzo voluto: un caso è contratto, non codice. In cambio la review di design legge 29 righe di tabella invece di tre file Python.
4. **Red per file, non per riga.** Con lo stub, 2 righe su 12 di UX-01 (i giorni `assente`) passano già: sono verifiche negative che uno stub vuoto soddisfa. Il red è valido perché il file fallisce, ma non dimostra che ogni riga sia significativa. Per questo servono ancora i mutanti.

## Lacune e proposte per la CLI

- **`suite_entrypoints` è del dominio, i casi sono della feature.** La Fase 0 esige che gli entrypoint esistano, quindi i casi sono stati aggiunti a `lifecycle.json` durante la specifica. Con più feature nello stesso dominio, cambiare un caso di una feature invaliderebbe la review di design di tutte le altre. Proposta: un campo di feature in `design.json`, per esempio `acceptance: ["tests/casi/UX-02.casi"]`, con un hash per file nello snapshot del design e senza vincoli di Fase 0.
- **Uso improprio del nome.** `suite_entrypoints` è nato per gli script della suite. Usarlo per i dati funziona ma confonde: il campo dedicato della proposta precedente risolve anche questo.
- **Un file di casi nuovo non è protetto finché nessuno lo aggiunge agli entrypoint.** `tests/test_casi.py` esegue tutti i file `*.casi`, ma niente impone che ogni file sia registrato. Un controllo in `test_casi.py`, o il campo `acceptance` validato dalla CLI, chiuderebbe il buco.
- **Fuori portata, come in v3:** un agente che registra da solo le decisioni umane (F08); casi deboli già nella prima stesura, che restano compito della review; correttezza dei valori attesi, perché non ci sono oracoli; criteri non funzionali (SLO, COST), che qui non ci sono.

## Seconda esecuzione: CLI con la feature 010 (`criteria[].acceptance`)

Eseguita il 2026-11-12, ramo `v4-acc`, baseline `v4-acc-baseline`, binario `6336e60e…` costruito da `dfd-framework` (ramo `feat/010-acceptance-data`). I casi sono dichiarati da ogni criterio in `criteria[].acceptance`. `acceptance_roots: ["tests/casi"]` è in `lifecycle.json`. Il runner resta tra i `suite_entrypoints`. Log in `report/log-v4/r2/L1/` (e `r1b` per il confronto di F17 con la baseline precedente).

| Fault | v4 (`suite_entrypoints`) | v4-acc (`acceptance`) |
|---|---|---|
| F00 | verde | verde, nessun avviso |
| F01 | BLOCCATO | BLOCCATO |
| F02 | BLOCCATO (`stale-review`, `UX-02.casi`) | BLOCCATO (`stale-review`, `UX-02.casi`) |
| F02r | BLOCCATO (`stale-review`, `tests/casi.py`) | BLOCCATO (`stale-review`, `tests/casi.py`) |
| F11 | BLOCCATO | BLOCCATO |
| F11c | BLOCCATO (suite rossa) | BLOCCATO (suite rossa) |
| F15 / F15a | entrypoint tolto: BLOCCATO | dichiarazione tolta dal design: BLOCCATO, `changed: design.json`, `removed: tests/casi/UX-02.casi` |
| F16 caso orfano in `tests/casi/bozze/`, mai eseguito | non visto | SEGNALATO: "File di casi non dichiarato da alcun criterio" |
| F17 seconda feature nello stesso dominio, poi un caso della 001 cambia | 001 `stale-review`, **anche 002 `stale-review`** | 001 `stale-review`, **002 resta `approved`** |
| CX-codice | design `approved`, 1 decisione | uguale |
| CX-dati | verde dopo 2 decisioni | verde dopo 2 decisioni e un nuovo green del task-2 |

Le tre lacune della prima esecuzione sono chiuse:

- **i casi appartengono alla feature:** F17 lo mostra;
- **la Fase 0 non chiede più che i casi esistano:** basta che esista la radice `tests/casi`, qui con un `.gitkeep`;
- **un caso non dichiarato viene segnalato:** F16 lo mostra.

Due osservazioni:

- **F16, primo tentativo.** Un file orfano `tests/casi/UX-02-extra.casi` fa fallire la suite prima ancora della CLI, perché il runner del laboratorio esige che il nome del file sia il criterio. Il caso davvero insidioso è un file che il runner non esegue, come `bozze/`: lì serve l'avviso della CLI.
- **F17 tocca anche lo sviluppo della 001.** Il file dei casi della 002 (`tests/casi/002/UX-02.casi`) sta sotto i `source_roots` della 001, quindi blocca lo sviluppo della 001 finché la suite non viene rieseguita. È il comportamento della #3, non un effetto della 010. Il runner del laboratorio non esegue quel file, perché non cerca nelle sottodirectory: F17 verifica solo i gate.

Compatibilità: con il nuovo binario, `status` di `v3-i3-baseline` e `v4-baseline` dà gate e fingerprint identici al binario `eec9dffa…`.
