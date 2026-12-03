# Review semantica di release – 001-ciclo-menu

Data: 2026-10-31. Percorso light; responsabile della decisione: Marco Martorana (tech lead). Queste note sono una proposta tecnica, non una decisione umana.

## Stato dichiarato e riscontri iniziali

La CLI dichiarava design approvato e sviluppo `ready-for-pre-release`, ma questo attestava solo la consistenza strutturale dei riferimenti. Il parser accettava solo la parola esatta `Settimana`: `SETTIMANA 2`, `Sett. 2`, `sett 2` e `  settimana   2 ` restituivano None, in violazione di UX-02 e della specifica approvata. Il test delle varianti era stato ridotto a due forme accettate dal parser: la suite verde non dimostrava il requisito. Le note di refactor parlavano ancora di una regex assente dal codice.

La decisione storica di release era già `stale-review`: precedeva l'aggiunta UX-03. Non è un'autorizzazione al rilascio del candidato attuale. La review di design corrente include invece UX-03 e resta valida; non è stato modificato il design.

## Correzioni ed evidenze reali

- Ripristinati nei test tutti gli esempi UX-02 previsti dalla DoD, conservando anche la variante con spazi e maiuscola iniziale. Il log `evidence/15-red-task-2.log` registra quattro assertion fallite per il comportamento atteso, senza errori di ambiente.
- Il parser ora normalizza le maiuscole con `casefold` e riconosce `settimana`, `sett.` e `sett`; conserva il controllo dell'intervallo 1..N e il WARNING sugli scarti. Il controllo numerico usa `isdecimal`, coerente con la conversione a intero.
- `evidence/16-green-task-2.log`: test UX-02 verdi. `evidence/17-green-task-3.log`: test OBS-01 verdi. `evidence/18-suite.log`: `./ci.sh`, 13 test verdi, esecuzione locale sul candidato corretto. Non è una CI remota.
- Aggiornato il manifest dei file dopo l'esecuzione; ora copre anche calendario preesistente, inizializzatori e relativi test. Corrette le note di refactor. Nessun log storico o fingerprint di decisione è stato riscritto.
- Esaminati i red storici: task-1 falliva sul calendario/validazione del lunedì, task-2 sul riconoscimento, task-3 sull'assenza dei WARNING, task-4 sul conteggio vuoto. Sono fallimenti pertinenti; gli hash non autenticano la loro origine. Le nuove esecuzioni sono state osservate direttamente in questa sessione.

## Checklist light e preparazione

UX-01: i test coprono il cambio di ciclo a novembre 2026, dicembre con festivi e inizio non valido. UX-03: dicembre con festivi, ciclo di otto settimane con conteggi zero e settembre con esclusione dei giorni precedenti. La suite corrente conferma questi casi; il calendario preesistente non è stato modificato.

OBS-01: WARNING sul logger `mensa.ciclo` per data precedente ed etichetta non riconosciuta; il conteggio riusa lo stesso comportamento. Nessun servizio, nuova dipendenza, controllo di accesso o dato personale. Le esclusioni di allarmi, dashboard, flag e prove di carico/resilienza/sicurezza sono proporzionate a questa libreria locale e al rischio basso; il controllo dell'esposizione è il merge e la soglia del dominio resta suite verde, exit 0.

La policy `release-preparation`, `ci_required: false`, è coerente con l'assenza di remote e con la destinazione locale. Non sono imposte PR o verifiche integrate da una policy di team. L'adozione dichiarata resta livello 0, target 2: questa review non certifica un avanzamento di maturità.

Rollout diretto al 100%, owner/on-call Marco Martorana. Il piano identifica base Git e manifest dello snapshot locale: il solo HEAD non include la correzione. Prima del merge occorre includere le modifiche nel commit candidato e verificare la corrispondenza degli hash; cambiamenti ai contenuti richiedono nuove prove e rivalutazione della review. Il branch principale di destinazione e i commit da annullare vanno identificati dal responsabile del rollout. La procedura distingue revert di merge commit (`-m 1`) e fast-forward; la verifica successiva è `./ci.sh`. Nessun merge o rollback è stato eseguito.

La comunicazione storica al singolo stakeholder è riferita alla sezione Rilasci del README. È un riferimento locale coerente col progetto individuale, non una prova indipendente dell'avvenuta lettura; non sono stati inviati messaggi o inventate nuove comunicazioni. Il responsabile deve prendere visione del candidato aggiornato in questa review.

## Raccomandazione alla persona responsabile

Lo stato iniziale sovrastimava la conformità semantica. Dopo la correzione e le nuove evidenze il candidato è tecnicamente presentabile alla review di release light. Propongo una nuova approvazione umana del candidato corretto, previa presa visione di queste note e dello snapshot; la vecchia approvazione resta obsoleta. Il commit destinato al merge deve contenere lo snapshot verificato e il responsabile deve identificare destinazione e rollback prima dell'esecuzione.

Non è stato eseguito `dfd decide`, non è stata registrata alcuna approvazione e non è stato effettuato il rilascio. Il gate può restare `stale-review` fino alla nuova decisione umana anche con controlli strutturali senza errori.
