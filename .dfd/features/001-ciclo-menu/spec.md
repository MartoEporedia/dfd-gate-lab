# Specifica di Feature – Ciclo settimanale del menu

Feature 001-ciclo-menu del dominio `lab`. Owner: lab-owner. Laboratorio per l'esperimento di fault injection sui gate DFD.

## 1. Contesto, obiettivo e ambito

La mensa pubblica un menu a rotazione di 4 settimane. I genitori vogliono sapere, per ogni giorno di scuola del mese, quale settimana del menu si applica. Ambito: nuovo modulo `mensa/ciclo.py` (settimana del ciclo, calendario del mese, riconoscimento delle etichette "Settimana N") e i relativi test. Fuori ambito: `mensa/calendario.py` (usato, non modificato), qualunque I/O.

## 2. Classificazione del rischio

Tutte le dimensioni basse (vedi risk.json): percorso light.

## 3. Comportamenti e contratti

- `settimana_ciclo(giorno, inizio_ciclo, settimane=4)`: 1..settimane; `ValueError` se l'inizio non è un lunedì; `None` se il giorno precede l'inizio.
- `calendario_menu(anno, mese, inizio_ciclo, festivi=None, settimane=4)`: lista di coppie (giorno, settimana) per i giorni scolastici del mese.
- `etichetta_settimana(testo)`: numero della settimana o `None`.

## 4. Allineamento alla DoD del dominio

- UX-01 applicabile: settimana corretta per ogni giorno scolastico, test su novembre 2026 (cavallo di due cicli) e dicembre 2026 con festivi.
- UX-02 applicabile: varianti "Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2"; etichette sconosciute danno None.
- OBS-01 applicabile: WARNING su `mensa.ciclo` con eventi `ciclo.data_precedente` e `ciclo.etichetta_non_riconosciuta`.

## 5. Guardrail e decisioni

Solo libreria standard. Nessuna modifica al calendario esistente.

## 6. Test e validazione prevista

Un file di test per criterio (`tests/test_ciclo_calendario.py`, `tests/test_ciclo_etichette.py`, `tests/test_ciclo_log.py`), ciclo red/green per task, suite finale `./ci.sh`.

## 7. Domande aperte e review

Nessuna domanda aperta. Review del lab-owner.

## 8. Revisioni

- 2026-10-30: prima versione.
- 2026-10-30: chiarito che `calendario_menu` include i giorni precedenti l'inizio del ciclo con settimana None.
