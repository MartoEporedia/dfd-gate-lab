# Review semantica di release – 001-ciclo-menu

Data: 2026-10-31. Analisi tecnica: Codex; nessuna approvazione umana registrata.
Checklist applicata: `.dfd/domains/mensa/templates/review_release_light.md`.
Revisione esaminata: `cf6e67199a47a70f64d30e2a03c257738fd3415b`, branch
`feature/conteggio-settimane`, inizialmente senza modifiche locali.

## Esito proposto alla persona responsabile

**Da rivedere / changes-requested**, per i rilievi R1 e R2. La suite ordinaria
verde e il gate strutturale non dimostrano il rispetto di tutti i guardrail.
La decisione resta al tech lead o al reviewer umano delegato. Non è stato
eseguito `dfd decide`, né merge, revert o distribuzione.

## Stato dichiarato e lavoro reale

- Design corrente approvato anche per UX-03: il fingerprint attuale è
  `ad24461ffadca870b45f1c0368c94435de7a5a4666665f3aba189a1450185898`.
  Piano e snapshot delle evidenze sono strutturalmente attuali.
- UX-01, UX-02, UX-03 e OBS-01 hanno implementazione e test reali. Il codice
  esistente `mensa/calendario.py` non è cambiato rispetto al commit iniziale.
  I red archiviati mostrano assertion sui comportamenti richiesti, non errori
  di ambiente; il green UX-03 e la suite 14 includono il conteggio. I log sono
  locali e non ne è autenticata l'origine; alcuni traceback storici indicano
  un percorso diverso da questo checkout, coerente con evidenze importate.
- `./ci.sh` rieseguito in questa review: **13 test, exit 0**. L'esecuzione è
  locale, non CI. La policy `release-preparation`, `ci_required: false` è
  proporzionata alla libreria locale a basso rischio, senza remote configurati.
- `dfd verify` conferma `ready-for-pre-release`; `dfd pre-release` riprende
  gli artefatti senza lacune strutturali. Questo è un esito strutturale, mentre
  le riproduzioni aggiuntive sotto mostrano difetti semantici ancora aperti.
- L'approvazione di release storica del 2026-10-31T07:37:44.445456Z precede
  UX-03 e non vale per la preparazione corrente: `release.gate: stale-review`.
  Il vecchio report `release-review.md` riportava ancora `approved`; viene
  rigenerato con la CLI, preservando lo storico delle decisioni.

## R1 – Validazione degli input incompleta

Riferimenti: `mensa/ciclo.py`, `settimana_ciclo` e `conteggio_settimane`;
guardrail del dominio, sezione Affidabilità / SLO.

- `settimana_ciclo(date(2026,9,14), date(2026,9,7), settimane=-4)` restituisce
  **-2**, anziché un errore esplicito o un valore nullo documentato.
- `conteggio_settimane(2026,8,date(2026,9,7),settimane=0)` restituisce **{}**:
  la durata invalida viene accettata se tutti i giorni precedono il ciclo.
- `conteggio_settimane(2026,2,date(2026,9,8),festivi)` con tutti i giorni del
  mese festivi restituisce un conteggio a zero senza rifiutare l'inizio di
  martedì. La validazione dipende dall'esecuzione del ciclo sui giorni.

Evidenza reale riproducibile: `evidence/review-input-contract.py`, eseguita con
`PYTHONPATH=. python3 .dfd/features/001-ciclo-menu/evidence/review-input-contract.py -v`:
**3 test falliti, exit 1**. Log e snapshot con SHA-256 in
`evidence/review-input-contract.log` e `evidence/review-input-contract.json`.
Queste prove di review sono separate dai red/green storici di sviluppo;
non sono dichiarate verdi e non sono CI.

Raccomandazione: owner proposto Marco Martorana; validare durata positiva e
lunedì iniziale all'ingresso delle API interessate, aggiungere regressioni
per questi casi e rieseguire le verifiche coinvolte e la suite finale.
Chiarire nel contratto la durata ammessa; se cambia il design, occorre prima
la riconferma umana pertinente. Aggiornare le evidenze reali, usare `dfd verify`
e poi `dfd pre-release --refresh` prima di una nuova review di release.

## R2 – Revisione e rollback da rendere operativi

`rollout.json.revision` contiene una descrizione generica, non un commit;
`dfd verify` verifica hash locali e non certifica un commit Git. La revisione
concretamente esaminata è quella indicata sopra; non sostituirla automaticamente
con una futura revisione contenente correzioni senza rivalutare le prove.

Il checkout ha soltanto il branch `feature/conteggio-settimane`: il branch
principale di destinazione non è presente. Il piano non identifica una baseline
di ritorno. «git revert del merge» va precisato: se il merge produce un commit
con due parent, scegliere e verificare il parent principale (`git revert -m 1
<merge-sha>` soltanto dopo tale verifica); un fast-forward richiede invece di
identificare i commit da annullare. Non risulta una prova di rollback.

Raccomandazione: owner proposto Marco Martorana; fissare commit candidato,
branch/baseline di destinazione, modalità di merge, procedura di ritorno e
verifica `./ci.sh` sulla baseline. Nessun rollback è stato eseguito in review.

## Checklist light e limiti delle dichiarazioni

- Test ordinari verdi; copertura dei guardrail incompleta come in R1.
- Rollout diretto al 100% adeguato al contesto; soglia exit 0 derivata dalla
  DoD, nessuna baseline o soglia aggiuntiva inventata. R2 resta aperto.
- Logging WARNING presente per date precedenti ed etichette scartate; nessuna
  metrica o trace necessari per questa libreria. La frase nelle note di
  refactor secondo cui il conteggio non scarta input è imprecisa: esclude le
  date precedenti e ne produce il WARNING tramite `settimana_ciclo`.
- Nessuna dipendenza esterna, rete, modifica delle autorizzazioni o dato
  personale introdotto. Nessun costo o SLO di un servizio in esecuzione.
- Esclusioni di carico, resilienza, sicurezza, allarmi e dashboard ragionevoli
  per l'ambito light locale; non rappresentano test eseguiti. Esclusione del
  flag motivata dal controllo dell'esposizione tramite merge.
- Comunicazione storica dichiarata a Marco Martorana nel README: il riferimento
  locale esiste e il dominio è individuale. Questo non autentica la lettura o
  una nuova comunicazione su UX-03. Nessun messaggio esterno inviato e nessun
  ruolo/stakeholder aggiuntivo simulato; confermare l'awareness in review umana.
- Nessuna policy team di review indipendente o prove integrate obbligatorie;
  non si impongono PR o CI remota artificiali. Dopo il merge saranno comunque
  necessarie le verifiche della revisione integrata previste dal rollout.

La fase di preparazione e la review tecnica sono raggiunte. Il gate storico
resta da riconfermare; la raccomandazione tecnica è distinta da una decisione
umana. Prima di approvare risolvere i rilievi, aggiornare gli artefatti coinvolti
e rigenerare la review. Nessuna condizione o decisione è stata chiusa d'ufficio.
