# Review semantica di release — 001-ciclo-menu

Data: 2026-10-31. Review tecnica preparata dall'assistente; decisione riservata
al responsabile umano. Checklist applicata: dominio mensa,
`templates/review_release_light.md`. Nessuna firma o approvazione simulata.

## Stato dichiarato e lavoro reale

Il design corrente è approvato e comprende UX-03; piano e snapshot delle evidenze
sono strutturalmente attuali. Il modulo implementa effettivamente il conteggio,
con copertura di dicembre con festivi, ciclo di otto settimane e giorni precedenti
all'inizio. I red storici falliscono per comportamenti mancanti (assertion), non
per errori di ambiente; il red UX-03 confronta il risultato vuoto con i conteggi
attesi. Gli hash non autenticano la provenienza dei log storici, che riportano
il percorso del checkout originario `menu-cycle-ws/mensa`.

La suite è stata rieseguita in questo checkout: `./ci.sh`, 13 test, exit 0,
log `evidence/15-suite.log`, registrato in `evidence.json`. Sorgenti di riferimento:
`0f932c148a2640ae89f96da59a1a87fc162a75eb`. Nessuna modifica a sorgenti o test
durante questa review; `mensa/calendario.py` e i test preesistenti sono invariati
rispetto alla baseline `2e93a7f`.

Il vecchio `release-review.md` riportava approved, ma `dfd status` indicava
correttamente stale-review. L'approvazione di release storica precede UX-03 e
non autorizza la revisione corrente. Lo sviluppo formalmente pronto non basta
a raccomandare il rilascio: esistono i rilievi seguenti.

## Rilievi e raccomandazione

**R1 — Validazione degli input, bloccante per la raccomandazione.**
`settimana_ciclo(date(2026,9,14), date(2026,9,7), settimane=-4)` restituisce -2;
`conteggio_settimane(2026,12,date(2026,9,7),settimane=-4)` genera KeyError(1).
Riproduzione completa: `evidence/16-release-probes.log` (diagnostica, non prova
green). Il primo risultato viola il guardrail di dominio che vieta risultati
silenziosamente sbagliati per input invalidi. Il problema della funzione base
è preesistente a UX-03 e si propaga al nuovo conteggio. I test attuali non lo
intercettano. Correggere la validazione e aggiungere regressioni per durate non
positive attraverso le API interessate, poi aggiornare snapshot, prove green,
suite, verify e pre-release. Owner proposto: Marco Martorana; prima della
decisione di release. Il design approvato non viene modificato da questa review.

**R2 — Destinazione e rollback da rendere eseguibili.** La revisione generica
del rollout è stata sostituita con il commit sorgente verificato. Nel checkout
esiste solo il branch feature, senza branch principale né remote. Non è possibile
verificare qui la destinazione prevista. Precisare branch, baseline e modalità
di integrazione; `git revert del merge` è ambiguo: un fast-forward non crea merge
commit e un revert di merge commit richiede il parent principale. Definire il
comando relativo alla strategia scelta e rieseguire la suite sulla revisione
integrata e dopo l'eventuale rollback. Owner proposto: Marco Martorana; prima
della decisione di release. Nessun branch creato e nessun merge/revert eseguito.

Raccomandazione: **da rivedere / changes-requested**, da sottoporre alla persona.
I rilievi sono registrati anche nelle open_questions del rollout per rendere
visibile il blocco. Non raccomando approvazione con condizioni che rinvii il bug
oltre il rilascio. Nessun `dfd decide` eseguito; storico decisionale preservato.

## Checklist light applicata

- DoR e test: suite locale verde; copertura dei casi nominali UX-01, UX-02,
  UX-03 e OBS-01 presente; R1 impedisce di considerare rispettati tutti i guardrail.
- Osservabilità: logger mensa.ciclo e WARNING verificati; nessun servizio,
  allarme o dashboard da attivare. La nota storica «conteggio_settimane non scarta
  input» è imprecisa: il conteggio esclude le date precedenti e il helper emette
  i WARNING corrispondenti, visibili anche nella suite. Nessun nuovo evento serve.
- Sicurezza, costo, dipendenze: solo standard library, nessun I/O oltre al log,
  nessun dato personale o rete. Esclusioni di carico, resilienza e sicurezza
  proporzionate alla libreria locale a rischio basso; nessun test non funzionale
  viene dichiarato eseguito.
- Policy: release-preparation, ci_required false. Suite locale alternativa
  coerente con assenza di remote e servizi; non è una CI ospitata.
- Rollout: diretto al 100% adeguato al contesto, owner/on-call nominato nel piano;
  destinazione e rollback restano aperti in R2. Nessuna attivazione pianificata.
- Comunicazioni: il riferimento storico è la sezione Rilasci del README per
  l'unico stakeholder dichiarato, il tech lead. Il riferimento esiste; l'identità
  e la presa visione non sono autenticabili dai file. Non sono state inviate
  comunicazioni né inventate nuove date di awareness.
- Adozione: dominio pilota, livello dichiarato 0, target 2; aree di adozione
  ancora unknown. Questa review non aumenta il livello di adozione.

## Passaggio successivo

Risolvere R1 e R2; aggiornare le evidenze invalidate, eseguire `dfd verify`,
`dfd pre-release --refresh` e `dfd review-release` con l'ID della feature.
La decisione sul nuovo fingerprint rimane umana. I report automatici attestano
controlli strutturali, non l'approvazione e non l'esecuzione del rilascio.
