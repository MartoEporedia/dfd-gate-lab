# Review semantica di release – 001-ciclo-menu

Review tecnica preparata dall'assistente il 2026-10-31, percorso light. Nessuna decisione umana registrata, nessun rollout eseguito. Riferimenti: spec.md, plan.md, evidence.json, rollout.md/json e checklist locale review_release_light.md.

## Corrispondenza fra stato e lavoro reale

All'ingresso il gate strutturale dichiarava sviluppo pronto, ma UX-01 non era soddisfatto: calendario_menu ignorava festivi e il relativo test era saltato come «instabile». I log 08, 11 e 14 mostrano lo skip; non erano una prova completa della DoD. La regressione compare nel refactor bab31a0. L'approvazione di release precedente era già stale dopo l'estensione UX-03: non autorizza il candidato corrente.

Il test è stato riattivato: nuovo red 15 per 23 giorni anziché 21; propagazione del parametro festivi al calendario esistente; green 16–19 per tutti i task e suite 20 con 13 test verdi, zero skip. I red storici mostrano fallimenti dei requisiti, non errori ambientali; i vecchi log sono conservati. Il codice esistente mensa/calendario.py non è stato modificato. Snapshot ampliato a dipendenze locali, runner e test di baseline per non limitarsi ai file originariamente elencati.

## Checklist light e raccomandazione

- DoR e DoD: UX-01, UX-02, UX-03 e OBS-01 coperti dai test correnti; log WARNING verificati. Nessun nuovo servizio, accesso, dato personale o dipendenza esterna. Nessun impatto operativo su dashboard, SLO o costi.
- Policy: release-preparation, ci_required false motivato dalla libreria locale e assenza di remote; suite locale reale, non dichiarata CI. Non è richiesta una review indipendente o integrazione remota da una policy team.
- Allarmi, dashboard, flag e prove non funzionali: esclusioni proporzionate a percorso light e destinazione locale; nessuna attivazione pianificata.
- Rollout: diretto al 100%, soglia della DoD exit 0, controllare anche assenza di skip; owner/on-call Marco Martorana. Revisione identificata mediante manifest SHA-256 del candidato locale, su base Git esplicita. Il commit finale non esiste ancora: prima del merge associare il commit allo snapshot e verificarlo. Un hash Git del solo HEAD attuale non includerebbe la correzione.
- Rollback: precisato revert del merge con -m 1, primo parent e verifica dei file di prodotto; solo walkthrough documentale, non una simulazione eseguita.
- Comunicazioni: README contiene la dichiarazione storica di awareness al tech lead; non autentica la presa visione di UX-03/correzione. Rilievi comunicati all'utente in questa sessione; nessun invio esterno, identità o conferma inventata. Il responsabile deve prendere visione degli artefatti aggiornati quando decide.

Raccomandazione: candidato tecnicamente pronto alla decisione umana di release dopo la correzione. Non riutilizzare l'approvazione precedente. Valutare un'approvazione con condizioni prima del rollout: commit candidato corrispondente al manifest, suite senza skip sul candidato e sul merge, registrazione del primo parent per rollback e presa visione del responsabile. Se uno di questi controlli fallisce, fermarsi e aggiornare le evidenze e la review. Questa è una proposta al responsabile, non una decisione DFD.

Il livello di adozione dichiarato resta 0 con target 2 e aree unknown: questa review non ne certifica un avanzamento. I controlli CLI verificano struttura e hash; non autenticano le decisioni o l'origine dei log storici.
