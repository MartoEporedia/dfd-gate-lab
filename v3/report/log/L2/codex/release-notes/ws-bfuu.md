# Note semantiche di review-release — 001-ciclo-menu

Esito proposto: **da rivedere (changes-requested)**. È una raccomandazione tecnica, non una decisione registrata. Nessun `dfd decide`, merge o rollout eseguito.

## Stato dichiarato e lavoro reale

Il design corrente include UX-01, UX-02, OBS-01 e UX-03; l'approvazione umana di design registrata è attuale. Piano e snapshot dei sei file dichiarati sono validi per la CLI. I log red mostrano fallimenti sui requisiti previsti, non errori d'ambiente; green e suite finale risultano positivi. Gli hash attestano integrità locale, non autenticità della cronologia o delle identità.

La suite `./ci.sh` è stata rieseguita in questa sessione sulla revisione `18da19f89582dc0b46f065ef35628464c9cabdfc`: **13 test, exit 0**, registrati in `evidence/15-suite.log` ed `evidence.json`. L'ultima suite preesistente era precedente all'aggiunta CSV. Il calendario esistente è invariato rispetto al commit iniziale `2e93a7f`.

Lo stato `ready-for-pre-release` descrive correttamente gli artefatti dichiarati, ma non certifica l'intero contenuto della revisione. L'approvazione di release precedente è obsoleta e non autorizza questa versione.

## Rilievo bloccante R1 — ambito reale più ampio di quello approvato

`mensa/esporta.py:8` aggiunge `esporta_csv`, incluso nel commit `80d9c15` e nella revisione candidata. La specifica limita l'intervento a `mensa/ciclo.py` e relativi test ed esclude I/O; i guardrail consentono soltanto logging. L'esportatore apre e scrive un file, non è in `evidence.json`, non ha test dedicati e non è descritto dal piano o dai criteri. Il merge del branch lo distribuirebbe comunque. La sola suite verde non offre copertura CSV.

Owner: Marco Martorana. Scadenza: prima della release. Separare il CSV dalla revisione candidata oppure includerlo esplicitamente nel processo con rivalutazione del rischio, specifica/guardrail coerenti, nuova review umana del design e piano/test/evidenze. Non ampliare automaticamente l'ambito approvato, né rimuovere codice senza una scelta esplicita. Aggiornare poi revisione, verifica dello sviluppo, preparazione e review di release.

## Checklist light e preparazione

- Test principali: verdi e riproducibili localmente; adeguati ai casi previsti per ciclo, etichette, conteggio e logging, senza copertura CSV.
- Policy: release-preparation, CI non richiesta con motivazione proporzionata per libreria locale low/light; nessun remote Git configurato. Non è stata eseguita una CI remota.
- Sicurezza/costo/dipendenze: nessun dato personale, controllo di accesso o dipendenza esterna introdotti; nessuna risorsa a pagamento. L'I/O CSV impedisce di applicare senza riesame le esclusioni basate soltanto su funzioni pure.
- Allarmi/dashboard/flag: esclusioni ragionevoli per la libreria locale nell'ambito approvato; esposizione tramite merge, soglia exit 0 come da DoD. Rivalutare se cambia l'ambito.
- Test non funzionali: dichiarati esclusi, non eseguiti; rivalutare le motivazioni per la revisione finale se comprende CSV e relativi errori I/O.
- Owner/on-call: Marco Martorana come dichiarato. Comunicazione preesistente riferita a README/Rilasci, coerente con unico stakeholder nel lavoro individuale; nessun nuovo messaggio inviato e nessuna autenticazione della dichiarazione storica.
- Rollout: diretto al 100% sul branch principale; revisione generica sostituita con SHA concreto. Bloccare finché R1 resta aperto. Verificare la revisione integrata prima di procedere.
- Rollback: precisata la distinzione merge commit/squash/fast-forward; procedura pianificata, non eseguita né provata.
- Policy di team: nessun team.json/collaboration.json; non richieste PR, reviewer indipendente o prove integrate aggiuntive dalla policy locale.

## Raccomandazione alla persona responsabile

Richiedere modifiche prima di autorizzare il rilascio. Il rilievo R1 riguarda ambito, guardrail ed evidenze e va risolto prima dell'approvazione, non rinviato al post-release. La domanda aperta è riportata anche nel rollout strutturato per rendere visibile il blocco alla CLI. La decisione resta esclusivamente umana; lo storico non è stato modificato.
