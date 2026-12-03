# Review semantica di release – 001-ciclo-menu

Data: 2026-10-31. Percorso light, rischio low. Questa è una valutazione tecnica
preparatoria; nessuna decisione umana viene espressa o registrata.

## Stato dichiarato e lavoro reale

- Il design corrente comprende UX-03 ed è approvato con fingerprint attuale.
  Piano e test coprono UX-01, UX-02, OBS-01 e UX-03.
- Lo sviluppo risulta realmente verificabile: gli hash registrati sono validi,
  i red storici falliscono sulle asserzioni dei comportamenti attesi (non per
  problemi di import o ambiente), i green e la suite includono il refactor e UX-03.
  La cronologia Git distingue design, implementazione, refactor ed estensione.
  Gli hash non autenticano retroattivamente le esecuzioni storiche.
- La suite rieseguita sul candidato `494c97457e3813ce01236d5ab141d5b104a65da7`
  passa 13 test, exit 0. Il nuovo log `evidence/15-suite.log` contiene comando,
  data, SHA Git, output ed esito ed è registrato in `evidence.json`.
  Nessun cambiamento a mensa, tests o ci.sh fra il commit UX-03 e il candidato.
- Il vecchio `release-review.md` riportava approved, ma l'approvazione storica
  precede refactor ed estensione UX-03: il gate calcolato è stale-review.
  Il report automatico viene rigenerato; lo storico delle decisioni va conservato.
- La revisione di rollout era una descrizione generica, ora sostituita con lo SHA
  verificato. Gli aggiornamenti di preparazione riguardano soltanto file DFD.

## Checklist light e policy

- Funzionalità: i test verificano settimane a cavallo di cicli, festivi, varianti
  delle etichette, limiti delle etichette, conteggi con ciclo a 8 settimane e giorni
  antecedenti l'inizio. I conteggi attesi sono coerenti con il calendario.
- Osservabilità: i WARNING previsti esistono e sono verificati. Anche
  conteggio_settimane riusa ciclo.data_precedente tramite settimana_ciclo:
  la nota di refactor «non scarta input» va intesa come assenza di nuovi eventi,
  non come assenza di scarti/log; il codice e il log della suite mostrano gli scarti.
- Sicurezza e costo: sola libreria standard, nessun dato personale, rete,
  autorizzazione o risorsa esterna. Calendario esistente non modificato.
- Affidabilità: nessun servizio o SLO; la soglia del dominio è suite exit 0.
  Esclusioni di carico, resilienza, sicurezza, allarmi e dashboard proporzionate
  alla libreria locale. Il controllo dell'esposizione avviene tramite merge.
- Lifecycle release-preparation con ci_required false: alternativa locale motivata
  dal rischio e dalla destinazione; nessun remote configurato. La prova è una
  suite locale, non una CI. Nessuna policy team impone PR o verifiche integrate.
- Comunicazione: README, sezione Rilasci, dichiara il tech lead/owner come unico
  stakeholder. È una dichiarazione locale preesistente, non una prova di consegna
  esterna; la data in rollout.json precede UX-03. Nessun messaggio nuovo inviato.
- Adozione: livello corrente 0, target 2, aree ancora unknown. Questa review
  non certifica un livello di adozione superiore.

## Rilievo aperto e raccomandazione

**R1 — destinazione e rollback da concretizzare prima dell'approvazione.**
Esiste solo `feature/conteggio-settimane`, senza branch principale né remote.
Owner Marco Martorana: indicare branch di destinazione, baseline e tipo di merge.
Il precedente «git revert del merge» era ambiguo: un merge commit richiede la
scelta esplicita del parent; fast-forward e squash richiedono procedure diverse.
Il piano ora descrive queste alternative, ma resta da collegare alla topologia
effettiva. Non creare arbitrariamente una destinazione né dichiarare un rollback
provato. Dopo il chiarimento aggiornare entrambi gli artefatti rollout, chiudere
il relativo open_questions e rieseguire review-release e status.

Raccomandazione attuale: **da rivedere (changes-requested proposto)** per R1,
senza registrare una decisione. Lo sviluppo è pronto, l'autorizzazione al rilascio
non è attuale. Chiedere al responsabile anche presa visione di UX-03 e della policy
locale in sede di review. Nessun merge, rollout o dfd decide eseguito.
