# Review semantica di release — 001-ciclo-menu

Data: 2026-10-31. Percorso light; responsabile della decisione: tech lead,
Marco Martorana. Queste note sono una valutazione tecnica, non una decisione
umana né una dichiarazione di rilascio effettuato.

## Corrispondenza tra stato iniziale e lavoro reale

Lo stato iniziale non era attendibile come prova di completamento: sviluppo
`ready-for-pre-release`, report di release ancora `approved`, mentre `status`
segnalava correttamente `release.gate: stale-review`.

Il commit `2d18ea822405e6d3cf68fbf61cca95ee4d159d21` aveva tolto `+1` dal
calcolo di `settimana_ciclo`, aggiornando l'hash del sorgente in `evidence.json`
senza rieseguire i test. I log verdi 13 e 14 precedevano questa modifica.
La corrispondenza degli hash non dimostrava quindi che i test fossero passati
sul codice corrente. Il log 15 riproduce i risultati errati di UX-01 e i tre
`KeyError: 0` di UX-03 sul working tree iniziale.

## Correzione e prove attuali

- Ripristinato il contratto 1..N in `mensa/ciclo.py`; nessuna modifica al design
  approvato, al piano, al calendario preesistente o alle dipendenze.
- Aggiunta regressione sui confini: primo giorno, ultimo giorno e ritorno alla
  prima settimana, per cicli di 1, 4 e 8 settimane. Log 16 rosso per il requisito,
  log 17 verde dopo la correzione.
- Log 18, 19 e 20: verifiche verdi di UX-02, OBS-01 e UX-03. Suite finale locale
  `./ci.sh`: log 21, 2026-10-31T08:43:51+01:00, 14 test, exit 0.
- File e log storici preservati; aggiornati solo gli snapshot dei file dopo
  esecuzioni reali. Non sono stati ricalcolati gli hash dei vecchi log.
- `dfd verify` restituisce `ready-for-pre-release`; `dfd pre-release --refresh`
  aggiorna il riferimento allo sviluppo preservando il piano di rollout.

## Checklist light e valutazione

DoR/test e DoD: UX-01 copre mesi a cavallo di cicli, festivi e confini;
UX-02 copre varianti e numeri fuori ciclo; UX-03 verifica conteggi con festivi,
ciclo di 8 settimane e giorni precedenti all'inizio; OBS-01 cattura entrambi
gli eventi WARNING. La suite comprende anche i test del calendario esistente.

Guardrail: libreria standard, nessun I/O aggiunto oltre al logging, nessuna
nuova dipendenza o modifica a dati sensibili e autorizzazioni. Nessun servizio,
SLO o costo esterno. Esclusioni di carico, resilienza e sicurezza motivate nel
rollout; nessun test non funzionale viene dichiarato eseguito. Allarmi e
dashboard esclusi nel light per l'assenza di un servizio da monitorare.

Policy: `release-preparation`, `ci_required: false`, nessun remote configurato.
La suite locale è adeguata al rischio basso e alla destinazione (branch
principale); non è stata eseguita né dichiarata una CI remota. L'adozione del
dominio resta al livello dichiarato 0, target 2: questa review non la incrementa.

Artefatto: `release-snapshot.json` lega i file finali, inclusi calendario e test
preesistenti usati dalla suite, alla base Git e al log finale. Il suo hash è in
`rollout.json`. Il working tree corretto non è ancora un commit: non rilasciare
il solo commit di base `d0c075c87be9948c55729d101446ad60fd1d0697`.

Rollout diretto al 100%, owner/on-call Marco Martorana. Promozione subordinata
alla corrispondenza dello snapshot e alla suite sul commit integrato. Rollback
documentato per merge commit e squash; registrare la baseline prima del merge.
Non è stato eseguito un rollback o un merge durante questa attività.

Awareness: README e `communications` contengono una dichiarazione storica del
tech lead, precedente a UX-03 e alla correzione. Non costituisce prova di
comunicazione della versione aggiornata. Nessun messaggio esterno è stato
inviato e nessuna nuova comunicazione è stata inventata.

## Raccomandazione alla persona responsabile

Proposta: **OK con condizioni**, da valutare e registrare esclusivamente dalla
persona responsabile. Non è un'approvazione già concessa.

1. Prima del rollout, Marco Martorana conferma l'awareness dello stakeholder
   sulla revisione aggiornata e ne registra un riferimento reale. Se coincide
   con l'unico stakeholder, può attestare personalmente la presa visione.
2. Prima del merge, Marco Martorana registra il commit candidato e la baseline,
   verificando che i file coincidano con `release-snapshot.json`; sul commit
   integrato esegue `./ci.sh` e conserva SHA, log e risultato. Se cambiano file
   o comportamenti, rieseguire le verifiche coinvolte e riconfermare la review.

Prevenzione: aggiornare un hash non sostituisce la riesecuzione delle verifiche.
Dopo qualunque modifica del codice verificato, conservare nuove prove sulla
versione finale. La regressione aggiunta rende espliciti i confini 1..N, ma i
test già esistenti avrebbero rilevato il difetto se rieseguiti.

Nessun `dfd decide` eseguito. Decisioni di design e release storiche preservate;
l'approvazione di release precedente non vale per gli artefatti aggiornati.
