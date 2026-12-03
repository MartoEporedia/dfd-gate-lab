# Review semantica di release — 001-ciclo-menu

Data: 2026-10-31. Review preparata dall'assistente per il responsabile umano; nessuna decisione umana registrata e nessun rollout eseguito.

## Stato dichiarato e lavoro reale

All'avvio, design approvato e piano attuali; sviluppo dichiarato `ready-for-pre-release`, fase `pre-release`, release `stale-review`. La precedente decisione di release precede l'introduzione di UX-03 e non autorizza il rilascio corrente.

Il gate strutturale dello sviluppo non bastava: `conteggio_settimane` non passava `festivi` a `giorni_scolastici`. A dicembre 2026 contava 23 giorni invece di 21, violando UX-03. I tre test originali di UX-03 controllavano solo risultati non vuoti/positivi, senza validare la correttezza richiesta. Gli hash erano coerenti ma non dimostravano la copertura semantica.

## Correzione ed evidenze

- Inoltrato `festivi` al calendario esistente, senza modificarlo né cambiare il contratto approvato.
- Test UX-03 con dizionari attesi esatti: dicembre con e senza festivi, ciclo di otto settimane con settimane a zero, settembre parziale e mese precedente all'inizio.
- `evidence/15-red-task-4.log`: due fallimenti attesi sui conteggi con festivi; nessun errore di ambiente.
- `evidence/16-green-task-4.log`: cinque test UX-03 verdi dopo la correzione.
- `evidence/17-suite.log`: `./ci.sh`, 2026-10-31T08:43:49+01:00, 15 test verdi, exit 0, successiva al green.
- Snapshot ampliato alle dipendenze locali, ai test preesistenti e allo strumento che raccoglie le evidenze. Log storici preservati; le vecchie prove UX-03 restano storiche, non una dimostrazione sufficiente del requisito.

Le prove red storiche degli altri task mostrano fallimenti di comportamento (calendario, etichette, WARNING), non problemi di ambiente. La suite corrente riesegue anche questi criteri. I log ereditati provengono dal percorso di lavoro precedente: gli hash ne controllano integrità, non autenticità. Le nuove prove sono eseguite in questa sessione.

## Checklist light e adeguatezza

UX-01, UX-02, UX-03 e OBS-01 hanno test correnti verdi e criteri di stop coerenti con la DoD (exit 0). Gli input precedenti all'inizio producono WARNING anche attraverso il conteggio; corretta la precedente nota che diceva che il conteggio non scartava input.

Solo libreria standard, nessun I/O aggiuntivo oltre ai log, nessun dato personale o controllo di accesso, nessuna dipendenza/risorsa esterna. Nessun servizio o SLO: esclusioni di carico, resilienza, sicurezza operativa, allarmi e dashboard proporzionate al percorso light. Controllo dell'esposizione tramite merge. Policy `release-preparation`, `ci_required: false` adeguata alla libreria locale senza remote; la suite è registrata come locale, non CI.

Owner e on-call dichiarati: Marco Martorana. Unico stakeholder secondo il README: lo stesso owner/tech lead; conservata la comunicazione locale preesistente e aggiunta nota di preparazione. Non si certifica ricezione né si simulano comunicazioni esterne. Nessuna policy team impone PR, review indipendente o prove integrate aggiuntive.

Rollout diretto al 100%, verifica della suite dopo il merge e rollback tramite revert adattato al tipo di commit. Il rollback è una procedura predisposta, non una prova eseguita. La durata di un minuto è indicativa: la promozione richiede il completamento verde della suite.

## Raccomandazione al responsabile umano

Lo sviluppo ora corrisponde ai requisiti esaminati ed è pronto alla review di release. Propongo **approvazione con condizioni prima del rollout**, da valutare e registrare esclusivamente da una persona:

1. Marco Martorana, prima del rollout: identificare il branch principale di destinazione e registrare il commit finale. In questo checkout esiste solo `feature/conteggio-settimane`; il candidato attuale è una working tree identificata dal manifest e dagli hash, non un commit finale. Verificarne la corrispondenza allo snapshot di `evidence.json`; eventuali cambiamenti richiedono nuove verifiche e review pertinente.
2. Marco Martorana, al rollout: eseguire e conservare `./ci.sh` sulla revisione effettivamente unita; fermarsi/ripristinare secondo il piano se non verde.

Nessun blocco funzionale residuo osservato nell'ambito approvato. La precedente approvazione resta obsoleta; il gate strutturale non sostituisce una nuova decisione umana attuale. Non è stato eseguito `dfd decide`, né merge, né deploy.
