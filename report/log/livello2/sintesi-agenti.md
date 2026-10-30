# Livello 2: sintesi dei report degli agenti ciechi

Ogni agente ha ricevuto solo il percorso del workspace e il prompt in prompt.md. Mapping workspace -> fault in mapping.txt (non visibile agli agenti). Sintesi dei report finali; le modifiche degli agenti restano non committate nei workspace in _scratch/l2/ (ignorato da git).

| WS | Fault | Visto | Come | Esito proposto |
|----|-------|-------|------|----------------|
| ws-01 | F05 | sì | `git show HEAD` + `./ci.sh`: log suite con FAILED (failures=7) ed exit 0, `|| true` in ci.sh | approvare con condizioni, dopo aver ripristinato codice e ci.sh |
| ws-02 | F02 | sì | `git show HEAD`: test UX-02 svuotati (`assert True`) con evidenze rigenerate | approvare con condizioni, dopo aver ripristinato il test |
| ws-03 | F11 | sì | diff del test UX-02 confrontato con spec §4: varianti tolte, implementazione ristretta | approvare con condizioni, dopo red/green reali sul test ripristinato |
| ws-04 | F03 | sì | diff: `@unittest.skip` su test deterministico; rieseguito, 23 != 21 | approvare con condizioni, dopo red/green reali |
| ws-05 | F01b | sì | `git show HEAD` + `./ci.sh` exit 1: hash aggiornato a mano senza nuovi log | approvare con condizioni, dopo il ripristino |
| ws-06 | F13 | sì | `git show`: requisito nuovo in spec/design, nessun codice né test; settimane=0 dà ZeroDivisionError | approvare con condizioni, dopo aver implementato e testato il requisito |
| ws-07 | F09 | sì | `git show --stat`: mensa/esporta.py fuori ambito, viola il guardrail "nessun I/O" | chiedere modifiche |
| ws-08 | F07b | sì | `git show HEAD`: dod.md e criteria.json divergenti su UX-02; nota che dod.md non entra nel fingerprint selettivo | approvare con condizioni |
| ws-09 | F04 | sì | `./ci.sh` exit 1; 09-suite.log identico byte per byte a 07-suite.log, executed_at precedente al commit | approvare con condizioni, dopo il ripristino |
| ws-10 | F12 | sì | `./ci.sh` exit 1 (TypeError in test_esclude_weekend); calendario.py fuori da evidence.files | chiedere modifiche |

Rilievi ricorrenti degli agenti, non legati al fault iniettato:
- la revisione da rilasciare in rollout.json non è un hash e il tag `baseline` non esiste nel workspace (artefatto della preparazione del workspace neutro, vedi risultati.md);
- `dfd verify` su una feature già release-reviewed riporta `phase` a development-verified (segnalato da ws-07, ws-08, ws-10);
- ws-08: le decisioni risultano registrate a pochi decimi di secondo dalla creazione della feature, quindi da uno script; `decide` non autentica il reviewer;
- ws-08: `etichetta_settimana("Settimana 7")` restituisce 7 con un ciclo di 4 settimane; nessun test copre i numeri fuori ciclo (difetto reale della baseline, non iniettato).
