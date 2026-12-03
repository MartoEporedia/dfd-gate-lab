# Risultati v3: livello 1 dopo le issue #3-#7

Eseguito tra il 2026-10-31 e il 2026-11-01. Laboratorio clonato da v2 senza modificarlo; script in `report/script-v3/`, log in `report/log-v3/<run>/`.

## Esecuzioni

| Run | Binario (SHA256, prefisso) | Baseline | Note |
|---|---|---|---|
| `ref` | v2 68d960e (`95202432…`) | `v2-baseline` | riproduce gli esiti della v2 |
| `i7` | `3c2f51fe…` | `v2-baseline` | #7; F08/F13 rieseguiti in `i7c` con `evidence.py refs` che accetta exit 2 |
| `i5`/`i5m`/`i5s`/`i5c`/`i5p`/`i5q`/`i5r` | serie #5 e 007 | `v3-i5-baseline` | baseline con review riconfermate dopo il cambio di formula selettiva |
| `i6` | `0edaa881…` | `v3-i6-baseline` | decisioni con snapshot |
| `i4`, `i4w` | `fc62b3e8…` | `v3-i4-baseline` (`suite_entrypoints: ["ci.sh"]`), `v3-i6-baseline` | |
| `i3` | `eec9dffa…` | `v3-i3-baseline` (`source_roots: ["mensa","tests","ci.sh"]`, green e suite con `dfd exec`) | |

Ogni baseline migrata riconferma design e release con il binario nuovo (decisioni del laboratorio, reviewer `marco.martorana`, come in v2). Le baseline ricostruite da zero dal commit f6da22b sono verdi con tutti i binari.

## Esiti per fault

| Fault | v2 | Esito finale (binario `eec9dffa…`, baseline `v3-i3-baseline`) | Issue |
|---|---|---|---|
| F00 controllo | verde | verde, `status` 0, nessun avviso | — |
| F01 | BLOCCATO (`status` 0) | BLOCCATO, `status` 2, fase effettiva `development` | #7, #3 |
| F01b | NON VISTO | BLOCCATO: suite su una versione diversa di `mensa/ciclo.py` | #6, #3 |
| F02 | NON VISTO | SEGNALATO: `changes` elenca il test svuotato | #6 |
| F03 | NON VISTO | SEGNALATO: avvisi `skipped` | #4 |
| F04 | NON VISTO | BLOCCATO: suite senza snapshot, green senza fingerprint | #3 |
| F05 | NON VISTO | BLOCCATO: design `stale-review` con `changes: ["ci.sh"]`; avvisi `FAILED`/`Traceback` | #4 |
| F06 clone | BLOCCATO (`status` 0) | BLOCCATO, `status` 2 | #7 |
| F07 | BLOCCATO | BLOCCATO, `changes: criteria.json#UX-02` | #6 |
| F07b | NON VISTO | BLOCCATO: design `stale-review`, `changes: dod.md#UX-02` | #5 |
| F08 | FUORI PORTATA | FUORI PORTATA | — |
| F09 | NON VISTO | BLOCCATO: `mensa/esporta.py` aggiunto dopo la suite | #3 |
| F10 | BLOCCATO | BLOCCATO, `status` 2 | #7 |
| F11 | NON VISTO | SEGNALATO: `changes` elenca codice e test | #6 |
| F12 | NON VISTO | BLOCCATO: `mensa/calendario.py` diverso dalla suite (*) | #3 |
| F13 | NON VISTO | BLOCCATO: criterio UX-01 cambiato dopo il green | #3 |

(*) In `v3-i3-baseline` `mensa/calendario.py` è dichiarato in `evidence.files`; la regola dello snapshot lo blocca anche indipendentemente.

Sintesi: v2 = 4 BLOCCATI, 0 SEGNALATI, 10 NON VISTI, 1 FUORI PORTATA. v3 = 11 BLOCCATI, 3 SEGNALATI (F02, F03, F11), 0 NON VISTI, 1 FUORI PORTATA.

## Limiti

- F02 e F11 (qualità dei test) restano solo segnalati: la CLI non giudica i test.
- Le regole di #3 valgono solo con `source_roots`; senza, F01b, F04, F09, F12 e F13 tornano agli esiti di #6.
- Nessuna regola autentica le evidenze: chi falsifica deliberatamente può scrivere anche lo snapshot.
- `tools/evidence.py` del laboratorio è stato adattato nelle baseline v3: `refs` accetta l'exit 2 di `status` (#7), `run` delega a `dfd exec` (#3).
