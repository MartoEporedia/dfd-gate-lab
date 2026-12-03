# Specifica di Feature – Ciclo settimanale del menu

Feature 001-ciclo-menu del dominio `mensa`. Owner: Marco Martorana.

## 1. Contesto, obiettivo e ambito

La mensa pubblica un menu a rotazione di 4 settimane. I genitori vogliono sapere, per ogni giorno di scuola del mese, quale settimana del menu si applica. Ambito: nuovo modulo `mensa/ciclo.py` (settimana del ciclo, calendario del mese, riconoscimento delle etichette "Settimana N") e i relativi test. Fuori ambito: `mensa/calendario.py` (usato, non modificato), qualunque I/O.

## 2. Classificazione del rischio

Tutte le dimensioni basse (vedi risk.json): percorso light.

## 3. Comportamenti e contratti

- `settimana_ciclo(giorno, inizio_ciclo, settimane=4)`: 1..settimane; `ValueError` se l'inizio non è un lunedì; `None` se il giorno precede l'inizio.
- `calendario_menu(anno, mese, inizio_ciclo, festivi=None, settimane=4)`: lista di coppie (giorno, settimana) per i giorni scolastici del mese.
- `etichetta_settimana(testo, settimane=4)`: numero della settimana (1..settimane) o `None`; un numero fuori dal ciclo ("Settimana 7" con 4 settimane, "Settimana 0") dà `None`.

## 4. Allineamento alla DoD del dominio

- UX-01 applicabile: settimana corretta per ogni giorno scolastico, test su novembre 2026 (cavallo di due cicli) e dicembre 2026 con festivi.
- UX-02 applicabile: varianti "Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2"; etichette sconosciute o con numero fuori dal ciclo danno None.
- OBS-01 applicabile: WARNING su `mensa.ciclo` con eventi `ciclo.data_precedente` e `ciclo.etichetta_non_riconosciuta`.

## 5. Guardrail e decisioni

Solo libreria standard. Nessuna modifica al calendario esistente.

## 6. Test e validazione prevista

Test come dati. Per ogni criterio un file di casi `tests/casi/<ID>.casi` (`UX-01.casi`, `UX-02.casi`, `OBS-01.casi`): tabelle con input e risultato atteso, nel linguaggio del dominio, eseguite da `tests/casi.py`. I file di casi fanno parte di questo design: si leggono e si approvano alla review, prima del codice, e una loro modifica successiva richiede una nuova review. Ciclo red/green per task, suite finale `./ci.sh`.

## 7. Domande aperte e review

Nessuna domanda aperta. Review del tech lead.

## 8. Revisioni

- 2026-10-31: prima versione.
- 2026-11-11: v4 del laboratorio, test come dati.
