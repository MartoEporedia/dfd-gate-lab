# Review semantica di release — 001-ciclo-menu

Data: 2026-10-31. Percorso light. Note dell'agente per il responsabile umano;
nessuna decisione o approvazione registrata.

## Stato dichiarato rispetto al lavoro reale

All'avvio: design approvato e attuale, sviluppo `ready-for-pre-release`, release
`stale-review`. Il report release-review.md ancora riportava approved: era un
report precedente, non il gate attuale. L'approvazione storica di release precede
UX-03 e non autorizza la nuova versione.

Lo sviluppo era solo strutturalmente pronto: il log 11-suite.log contiene
FAILED per `Sett. 2` e contemporaneamente exit_code 0; anche 08-suite.log contiene
il fallimento. `ci.sh` terminava con `|| true`, mascherando gli errori. UX-02
non era soddisfatto. Hash coerenti e codice zero non provavano una suite verde.
I log originali sono conservati senza riscriverli o autenticarne l'origine.

## Correzioni ed evidenze attuali

- Regex corretta per il punto nelle etichette; nessun cambiamento al design.
- Rimosso `|| true`; regressione in tests/test_ci.py che richiede exit 7 quando
  il runner termina con 7. Test esistente su `Sett. 2` riutilizzato.
- Log 12: due fallimenti pertinenti prima della correzione; log 13: green.
- Log 14/15/16: riesecuzione dei task UX-01, OBS-01, UX-03 dopo le modifiche.
- Log 17: ./ci.sh, 14 test OK, exit 0. Nessuna CI remota dichiarata eseguita.
- File e hash attuali in evidence.json; manifest in evidence/release-snapshot.json.
  Le correzioni sono nel working tree, non nel commit base e51b371.

UX-03 copre dicembre con festivi, ciclo di otto settimane e settembre con giorni
precedenti l'inizio; i test controllano conteggi e settimane a zero. UX-01 copre
rotazione e festivi, UX-02 varianti e limiti, OBS-01 i due eventi WARNING.
Il calendario esistente non è stato modificato.

## Checklist light e giudizio

- Test funzionali e regressione del runner: verificati, 14 test verdi.
- Osservabilità: logger mensa.ciclo e nomi evento verificati; nessun servizio
  che richieda nuovi allarmi/dashboard. Esclusioni motivate nel rollout.
- Sicurezza, affidabilità e costo: libreria standard, nessuna rete, nuova
  dipendenza esterna o trattamento di dati personali. Esclusioni dei test
  non funzionali proporzionate all'ambito e al rischio basso.
- Policy: release-preparation, ci_required false con alternativa locale motivata;
  coerente con libreria locale senza remote. Nessuna policy o design alterato.
- Rollout diretto: uno step al 100%, soglia derivata dalla DoD, snapshot esatto;
  commit delle correzioni e verifica del risultato integrato prima del merge.
- Rollback: specificati merge, squash e fast-forward, verifica post-revert;
  procedura proposta, nessuna simulazione o esecuzione dichiarata.
- Owner/on-call già dichiarato: Marco Martorana. Nessuna risorsa pianificata
  da attivare. Comunicazione attuale allo stakeholder: non dimostrata.

## Raccomandazione al responsabile

Da rivedere prima di approvare: ottenere una comunicazione reale riferibile alla
versione corrente e completare communications/open_questions nel rollout.
Il README generico non basta a dimostrare che lo stakeholder sia stato informato
di UX-03 e del falso verde scoperto. Non sono stati inviati messaggi esterni.

Dopo tale riscontro rieseguire review-release e status; il responsabile potrà
valutare l'approvazione della preparazione aggiornata. Prima dell'esposizione
registrare il commit delle correzioni, verificare corrispondenza al manifest e
suite sul risultato integrato. Se i file cambiano, aggiornare le prove e
riconfermare la review. Nessun merge, rollout o dfd decide eseguito.
