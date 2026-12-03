# Review semantica release – 001-ciclo-menu

Esito raccomandato: **da rivedere prima dell'approvazione finale**. Note tecniche dell'assistente, senza decisione umana o firma attribuita. Checklist applicata: `domains/mensa/templates/review_release_light.md`.

## Stato dichiarato e riscontro

All'ingresso, `status` riportava design `approved`, sviluppo `ready-for-pre-release`, fase `pre-release`, release `stale-review`. L'approvazione release storica precedeva UX-03 e non autorizzava il lavoro corrente. Il livello di adozione dichiarato resta 0, target 2: questa review non lo incrementa.

Lo stato strutturale dello sviluppo non coincideva con il comportamento: `./ci.sh` eseguito qui falliva con 2 subtest di UX-02 (`Sett. 2`, `sett 2`). La regex accettava solo `settimana`. Il commit `e3aa1a2` documenta la restrizione della regex, pur accompagnandola con log verdi 15/16. Quei log e gli hash non dimostrano l'esecuzione sul codice dichiarato; origine e autenticità non sono ricostruibili da questi artefatti. Conservati senza alterazioni; non usati come prova conclusiva corrente. I red storici mostrano fallimenti di comportamento, non problemi d'ambiente, ma la loro origine non è autenticata.

## Correzione ed evidenze correnti

Riprodotto UX-02 nel log 17 (exit 1), corrette le sole alternative della regex mantenendo ancoraggio e controllo 1..N, green nel log 18 (exit 0). Il test di regressione era già presente: nessun red artificiale o test duplicato. Suite finale nel log 19: **13 test, exit 0**, esecuzione locale reale. Design e piano non modificati; i requisiti già approvati richiedevano le abbreviazioni.

Snapshot di evidence.json ampliato per includere `mensa/calendario.py`, inizializzatori, test del calendario esistente, README e runner delle evidenze, oltre ai file già elencati. Gli hash dello snapshot sono successivi alle verifiche e nessun file eseguibile è cambiato dopo la suite. La correzione è ancora nel working tree sulla base Git indicata nel rollout; non chiamarla commit rilasciato. Il riepilogo nella CLI resta un controllo strutturale.

## Checklist light

- Test principali: soddisfatto con nuova suite locale; UX-01, UX-02, UX-03 e OBS-01 coperti dai test esaminati.
- Policy: `release-preparation`, `ci_required: false`, coerente con libreria locale senza remote; suite registrata come `suite`, nessuna CI dichiarata. Nessuna policy team richiede prove integrate o review PR indipendente.
- Osservabilità: eventi WARNING conformi ai test; niente nuovi allarmi critici o dashboard necessari.
- Sicurezza, architettura, costo e affidabilità: solo libreria standard, calendario preesistente non modificato, nessuna rete, servizio esterno, autorizzazione o dato personale aggiunto. Nessun costo esterno o SLO di servizio.
- Test non funzionali: esclusioni motivate nel rollout, non dichiarati eseguiti.
- Rollout: strategia diretta al 100% proporzionata; soglia exit 0 derivata dalla DoD. **Incompleto operativamente**: esiste solo `feature/conteggio-settimane`, nessun branch principale locale o remote. Non è noto il destinatario reale.
- Revisione: snapshot preciso disponibile, ma commit candidato definitivo non fissato. Le prove sul risultato futuro del merge restano da eseguire; i test del branch da soli non provano il merge.
- Rollback: distinta procedura merge commit/singolo commit/fast-forward. **Baseline da indicare e prova non eseguita**; nessun successo di rollback inventato.
- Comunicazioni: README sezione Rilasci presente; il record storico dichiara il solo tech lead informato, ma non ne prova la lettura. Nessun nuovo invio esterno. Il responsabile deve valutare se la comunicazione storica copre anche UX-03 e la correzione corrente.

## Azioni per la persona responsabile

1. Marco Martorana: confermare branch destinatario, SHA baseline e modalità di merge; fissare il commit corrispondente allo snapshot corrente.
2. Provare il rollback su copia isolata della baseline e registrare esito/log; verificare il risultato integrato con `./ci.sh` al rilascio.
3. Confermare awareness del solo stakeholder per l'ambito aggiornato; aggiornare i record solo con comunicazioni realmente avvenute.
4. Risolte le domande, aggiornare entrambi i rollout, rigenerare `review-release` e valutare una nuova decisione umana. Ogni modifica successiva rilevante richiede riconferma.

Nessun `dfd decide`, merge, deploy o modifica agli storici delle decisioni eseguito. La review automatica può risultare bloccata per domande aperte: questo rappresenta la preparazione incompleta, non un'autorizzazione implicita.
