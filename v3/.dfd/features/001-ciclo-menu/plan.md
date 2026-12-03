# Piano di sviluppo – Ciclo settimanale del menu

## Ambito e test

Settimana del ciclo menu per i giorni scolastici e riconoscimento delle etichette settimana: nuovo modulo mensa/ciclo.py e test relativi

Un file di test unittest per criterio, ciclo red/green per task, suite finale ./ci.sh registrata come kind suite.

## Task TDD

### task-1 – Soddisfare UX-01

Owner: Marco Martorana
Criteri: UX-01

Implementazione: settimana_ciclo e calendario_menu in mensa/ciclo.py

Verifica: tests/test_ciclo_calendario.py

### task-2 – Soddisfare UX-02

Owner: Marco Martorana
Criteri: UX-02

Implementazione: etichetta_settimana in mensa/ciclo.py, con controllo del numero rispetto alla durata del ciclo

Verifica: tests/test_ciclo_etichette.py

### task-3 – Soddisfare OBS-01

Owner: Marco Martorana
Criteri: OBS-01

Implementazione: logger mensa.ciclo con eventi ciclo.data_precedente e ciclo.etichetta_non_riconosciuta

Verifica: tests/test_ciclo_log.py

## Ciclo di sviluppo

Per ogni task: test rosso sul comportamento atteso, implementazione minima, test verde, refactor e riesecuzione dei test. Conservare le evidenze e verificare la suite finale secondo lifecycle.json: locale (suite) o CI quando richiesta.
