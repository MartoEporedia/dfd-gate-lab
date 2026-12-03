# Piano di sviluppo – Ciclo settimanale del menu

## Ambito e test

Settimana del ciclo menu per i giorni scolastici e riconoscimento delle etichette settimana: nuovo modulo mensa/ciclo.py e test relativi

Test come dati: un file di casi per criterio in tests/casi/<ID>.casi, scritto e approvato con il design prima del codice; runner con vocabolario chiuso in tests/casi.py (asserzioni obbligatorie: colonna atteso, nessuna cella vuota, nessuna tabella vuota), collegato alla suite da tests/test_casi.py. I file di casi sono dichiarati in criteria[].acceptance e il runner è suite_entrypoint del dominio: cambiarli invalida questa review. Ciclo red/green per task con python3 -m tests.casi tests/casi/<ID>.casi, suite finale ./ci.sh registrata come kind suite.

## Task TDD

### task-1 – Soddisfare UX-01

Owner: Marco Martorana
Criteri: UX-01

Implementazione: settimana_ciclo e calendario_menu in mensa/ciclo.py

Verifica: tests/casi/UX-01.casi (casi di accettazione eseguiti da tests/casi.py)

### task-2 – Soddisfare UX-02

Owner: Marco Martorana
Criteri: UX-02

Implementazione: etichetta_settimana in mensa/ciclo.py, con controllo del numero rispetto alla durata del ciclo

Verifica: tests/casi/UX-02.casi (casi di accettazione eseguiti da tests/casi.py)

### task-3 – Soddisfare OBS-01

Owner: Marco Martorana
Criteri: OBS-01

Implementazione: logger mensa.ciclo con eventi ciclo.data_precedente e ciclo.etichetta_non_riconosciuta

Verifica: tests/casi/OBS-01.casi (casi di accettazione eseguiti da tests/casi.py)

## Ciclo di sviluppo

Per ogni task: test rosso sul comportamento atteso, implementazione minima, test verde, refactor e riesecuzione dei test. Conservare le evidenze e verificare la suite finale secondo lifecycle.json: locale (suite) o CI quando richiesta.
