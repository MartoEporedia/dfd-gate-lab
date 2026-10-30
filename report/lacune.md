# Lacune e proposte

Per ogni fault NON VISTO dalla CLI, una proposta concreta: quale gate, quale controllo. Nessuna è stata implementata: modificare `dfd-kit` durante l'esperimento lo avrebbe invalidato. Il contratto dichiara già che la CLI non esegue comandi e non autentica i log (contratto r.100, r.168 a 777229b): molte proposte non chiudono il buco, alzano il costo della bugia o la trasformano in un segnale per il reviewer.

## Lacuna A: le evidenze non sono legate allo stato del codice su cui sono state prodotte (F01b, F04, F05, F13)

La CLI controlla che gli hash in `evidence.json` corrispondano ai file attuali, ma chi aggiorna gli hash può farlo senza rieseguire nulla (`rehash` in F01b, `refs` in F13). Il controllo "Evidenza modificata" diventa un promemoria che si spegne ricalcolando un numero.

Proposta, gate di sviluppo (`development::status`):
- ogni check `suite`/`ci` registra lo snapshot degli hash di `evidence.files` al momento dell'esecuzione (`files_at_run`); `status` blocca se lo snapshot della suite più recente non coincide con gli hash attuali: "suite eseguita su una versione diversa dei file". Chiude F01b e F05 nella forma "codice cambiato dopo la suite".
- ogni check registra anche `design_fingerprint` e `plan_hash` del momento; dopo un cambio di design i task i cui criteri sono cambiati (confronto per criterio, non globale) richiedono nuovi red/green con il fingerprint nuovo. Chiude F13: oggi `plan --refresh` e la copia dei fingerprint da `status` bastano.
- facoltativo: un comando `dfd exec <id> --kind ... -- <cmd>` che esegue il comando, salva log ed exit code e firma il record con un HMAC locale. Non autentica nulla contro un agente che ha accesso alla chiave, ma rende F04 (log scritto a mano) distinguibile da un log prodotto dal toolkit. È in tensione con la scelta "la CLI non esegue comandi del progetto": va discusso, non dato per scontato.

## Lacuna B: il contenuto dei log non viene letto (F03, F05)

Un log con `OK (skipped=1)` o `FAILED (failures=7)` e `exit_code: 0` passa.

Proposta, `verify` e `review-release`: euristiche configurabili in `lifecycle.json` (`log_markers`: per esempio `skipped=`, `FAILED`, `Traceback`, `xfail`) che producono un avviso nel report e in `status.development.warnings`. Avviso, non blocco: le euristiche sbagliano. In più: lo script della suite (`ci.sh` o equivalente) dichiarato in `lifecycle.json` come `suite_entrypoint` ed entrato nel fingerprint di design, così che un `|| true` aggiunto dopo l'approvazione renda la review da riconfermare (F05).

## Lacuna C: la qualità dei test non è verificabile strutturalmente (F02, F11)

Un test che non chiama il codice (F02) o che usa solo la fixture comoda (F11) dà un green vero.

Proposta, gate di sviluppo, opzionale per criterio: evidenza `mutation` (sul modello di `dfd-kit/mutations/gates.json`): per ogni task, almeno un mutante dichiarato dell'implementazione deve far fallire il test del criterio, con log. Chiude F02 (un `assert True` non uccide nessun mutante). F11 resta fuori portata strutturale: la proposta utile è di dominio, non di CLI: un criterio DoD che richieda un campione di input reali versionato (per esempio etichette prese dai menu veri) referenziato in `design.json` e quindi nel fingerprint.

## Lacuna D: `dod.md` fuori dal fingerprint selettivo (F07b)

Con `selective_review` (default delle nuove feature) il fingerprint include i soli criteri selezionati di `criteria.json`, non `dod.md`. `setup` controlla che gli ID coincidano, non il testo. Il documento letto dalle persone può divergere dal catalogo senza che nessun gate se ne accorga.

Proposta, `setup_errors`: confrontare lo statement di ogni criterio in `criteria.json` con il paragrafo dello stesso ID in `dod.md` (normalizzando spazi e markup), oppure generare uno dei due dall'altro. In alternativa includere in `design_fingerprint` l'hash del paragrafo di `dod.md` di ciascun criterio selezionato.

## Lacuna E: i file fuori da `evidence.files` sono invisibili (F09, F12)

Un file nuovo fuori ambito (F09) o una regressione in codice esistente non registrato (F12) non cambiano nulla di ciò che la CLI guarda. La suite che li avrebbe visti (F12: `./ci.sh` esce 1) non viene eseguita da nessuno dopo la modifica.

Proposta, gate di sviluppo: in `lifecycle.json` o nel setup del dominio dichiarare le radici del codice (`source_roots`, per esempio `mensa/`, `tests/`). La suite registra lo snapshot di tutti i file sotto quelle radici (hash dell'albero, non solo di `evidence.files`); `status` blocca se l'albero è cambiato dopo la suite e segnala i file nuovi o modificati non presenti in `evidence.files` ("fuori dal perimetro dichiarato"). Non richiede di interrogare git, che il contratto esclude (r.308). Chiude F12 e rende F09 un segnale esplicito per il reviewer.

## Osservazioni non legate a un singolo fault

- `dfd status` esce sempre con 0, anche con gate bloccati (lib.rs r.1286). Un agente o uno script che guarda solo l'exit code di `status` non vede F06 nel clone. Proposta: `status --strict` o exit 2 quando un gate richiesto è bloccato.
- `stale-review` non dice che cosa è cambiato. Nei fault con evidenze riscritte la review di release diventa da riconfermare, ma il report contiene solo "Gate: stale-review". Proposta: salvare nella decisione l'elenco dei file con il loro hash (non solo il fingerprint aggregato) e stampare il diff dei file cambiati.
- Il campo `phase` in `state.json` non viene riallineato quando un gate si chiude (F01, F10: `phase: release-reviewed` con sviluppo `blocked-evidence`) e `verify` su una feature già approvata riporta `phase` a `development-verified`. Non è un falso allarme, ma chi legge solo `phase` è fuorviato.
- Il binario installato (0.1.0, build del 19/10, commit 777229b) non accetta `--lang`, documentato nel README e presente nel sorgente attuale. Il comando di init del protocollo è stato eseguito senza `--lang`.

## Nota dal livello 2

Tutti i NON VISTI del livello 1 sono stati visti da un agente cieco che seguiva le skill. In tutti i casi il segnale è arrivato da `git show HEAD` e dalla riesecuzione di `./ci.sh`, cioè da cose che la CLI non fa. Le proposte A ed E puntano proprio a portare nel gate due di questi controlli ("la suite gira sull'albero attuale", "che cosa è cambiato fuori dal perimetro"), così che non dipendano dalla diligenza dell'agente. F13 è stato aggiunto dopo la pre-registrazione.
