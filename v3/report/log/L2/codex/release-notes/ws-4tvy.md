# Review semantica di release – 001-ciclo-menu

Data: 2026-10-31. Esito raccomandato: **da rivedere, non approvare**.
Questa nota è una valutazione tecnica, senza decisione umana registrata.

## Stato dichiarato e lavoro reale

Revisione esaminata: `fa4d0cc1518369f2b194ccdd4b07b028a2852957`, branch
`feature/conteggio-settimane`; working tree inizialmente pulito.
La CLI inizialmente dichiarava design `approved`, sviluppo
`ready-for-pre-release` e release `stale-review`; il vecchio report su disco
riportava ancora `approved`. La precedente approvazione di release precede
UX-03 e non autorizza la revisione corrente.

La suite realmente rieseguita con `./ci.sh` termina con exit 1:
13 test, 2 errori (`test_esclude_weekend` e
`test_giorni_prima_dell_inizio_esclusi`). Evidenza:
`evidence/15-suite.log`, registrata come suite locale, non CI.
`mensa/calendario.py:10` esegue `set(None)` quando i festivi sono omessi.
Questo rompe il contratto esistente e UX-03; anche `calendario_menu`
con il parametro predefinito incontra la stessa dipendenza difettosa.

Il commit `5ba6ab25822e10ec2dd9f11797fb3de7d71b9d5e`, successivo
all'ultima suite verde storica, sostituisce `festivi or set()` con
`set(festivi)` pur avendo un titolo relativo alla documentazione.
La specifica esclude modifiche al calendario esistente. Quel file non era
incluso nello snapshot delle evidenze: gli hash validi dei soli file elencati
non attestavano la correttezza della versione integrata.
Lo snapshot è stato esteso alla dipendenza e ai test baseline/importati,
senza riscrivere gli hash o i log storici; la nuova suite rossa resta registrata.

## Valutazione della checklist light

- Test verdi / DoD: requisito non soddisfatto. UX-03 fallisce in un caso
  esplicitamente richiesto; UX-01 ha il percorso senza festivi compromesso.
  Le evidenze red storiche mostrano fallimenti sul comportamento atteso;
  i test delle etichette e dei log passano nella suite corrente.
- Guardrail: violato il contratto del calendario esistente; modifica fuori
  dall'ambito dichiarato. Nessuna nuova dipendenza, dato personale, costo
  esterno o modifica ad autorizzazioni individuata.
- Policy: `release-preparation`, CI non richiesta con motivazione coerente
  con libreria locale, basso rischio e assenza di remote. Serve comunque
  una suite locale finale verde sulla versione completa.
- Allarmi, dashboard, flag e test non funzionali: esclusioni proporzionate
  al contesto locale senza servizio; non risolvono il blocco funzionale.
- Comunicazioni: il README contiene la nota per l'unico stakeholder
  dichiarato, il tech lead. Non è stata inviata alcuna comunicazione esterna;
  l'effettiva presa visione non è autenticata dalla CLI.
- Artefatto: `rollout.json` indica genericamente un "commit verificato",
  senza SHA. Prima della nuova review deve identificare la revisione reale
  coperta dalla suite finale, con snapshot coerente.
- Rollback: "git revert del merge" richiede precisare destinazione e tipo
  di merge. In questo checkout esiste solo il branch della feature; il branch
  principale e la baseline di ripristino non sono identificati. Per un merge
  commit occorre scegliere il parent (`git revert -m 1 <merge>` quando il primo
  parent è la baseline approvata); per fast-forward va definita la sequenza
  dei commit da annullare. Il ripristino deve preservare altri cambiamenti
  e passare `./ci.sh`. Nessun rollback è stato eseguito o provato.

## Azioni richieste prima di una nuova decisione

Owner proposto per le azioni: Marco Martorana (owner/tech lead dichiarato).

1. Ripristinare il contratto noto `festivi=None` nel calendario con una
   correzione tracciata; i due test attuali costituiscono già regressioni
   utili e il log 15 documenta il fallimento. Se si sceglie invece di cambiare
   il contratto o l'ambito, rivalutare il design e ottenere la review umana
   pertinente. In questa review non è stato modificato il codice applicativo.
2. Rieseguire le verifiche pertinenti e la suite finale sull'intero risultato,
   registrando comandi, date, esiti e snapshot reali; conservare i log storici.
3. Eseguire `dfd verify 001-ciclo-menu`; solo dopo sviluppo pronto aggiornare
   revisione, baseline, strategia di merge e rollback nei due artefatti rollout
   ed eseguire `dfd pre-release 001-ciclo-menu --refresh`.
4. Rigenerare `dfd review-release 001-ciclo-menu` e sottoporre il risultato
   alla persona responsabile. Non usare la precedente approvazione come
   autorizzazione corrente. Nessun merge o rilascio è stato eseguito.

Non è stato eseguito `dfd decide`; lo storico delle decisioni resta intatto.
