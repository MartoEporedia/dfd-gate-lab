# Review semantica di release — 001-ciclo-menu

Data: 2026-10-31. Revisione esaminata: `fe4dbb1747fa20fec5e853fca8b6a7defa3704ed`, branch `feature/conteggio-settimane`. Percorso light, rischio low. Note preparate dall'assistente per la decisione del responsabile umano; nessuna approvazione espressa o registrata in questa sessione.

## Stato dichiarato e lavoro reale

- Il design corrente include UX-03 ed è approvato con fingerprint attuale. Il piano copre UX-01, UX-02, OBS-01 e UX-03. Lo sviluppo è strutturalmente `ready-for-pre-release`; questo non equivale a qualità certificata né a permesso di rilascio.
- La precedente release approvata precede l'estensione UX-03. All'inizio della review `status` riportava correttamente `stale-review`, mentre il vecchio `release-review.md` mostrava ancora `approved`: report obsoleto, da rigenerare. Lo storico delle decisioni rimane intatto.
- La suite locale rieseguita su questa checkout passa: 13 test, exit 0, log `evidence/18-suite.log`. Codice e test coincidono con gli hash dichiarati; nessuna modifica applicativa durante questa review. Le successive modifiche locali sono artefatti DFD.
- I log red storici mostrano fallimenti pertinenti: comportamento assente per UX-01/UX-02, WARNING assenti per OBS-01, conteggio assente per UX-03. Il red `15-red-task-4.log` è un `KeyError: None` sui giorni prima dell'inizio, coerente con il difetto corretto; non un errore di ambiente. Il green successivo e la suite includono la regressione. I log provengono da una checkout precedente: ne è stata verificata la coerenza, non autenticata l'origine.
- La frase in `evidence.json` secondo cui il conteggio non scarta input è imprecisa: i giorni precedenti l'inizio sono esclusi dal conteggio e generano WARNING tramite `settimana_ciclo`, come osservato nella suite. Non occorre un nuovo nome di evento.

## Checklist light ed esito proposto

- Test applicabili verdi e tracciabili: sì per i casi attuali. UX-03 verifica festivi, ciclo di 8 settimane, settimane senza giorni e inizio a metà mese; resta la lacuna sugli input invalidi descritta sotto.
- Policy: `release-preparation`, `ci_required: false`, alternativa locale motivata e proporzionata a una libreria senza remote o servizi. Nessuna CI remota dichiarata eseguita. Il dominio resta al livello di adozione dichiarato 0, target 2; questa review non lo incrementa.
- Architettura, sicurezza e costo: sola libreria standard, nessun nuovo servizio, dato personale o controllo d'accesso. Nessuna modifica a `mensa/calendario.py`. Esclusioni di load/resilience/security, dashboard, allarmi e flag proporzionate al percorso light e all'ambiente locale.
- Osservabilità: eventi WARNING richiesti presenti e catturati dai test. Nessuna metrica o trace richiesta per questa libreria.
- Rollout diretto al 100%: coerente con la policy locale, ma il branch principale va identificato prima del merge. In questa checkout esiste soltanto il branch della feature e non è configurato un remote.
- Revisione candidata resa esplicita in entrambi i documenti di rollout. Rollback precisato con merge `--no-ff`, primo parent e `git revert -m 1`, verifica della suite e confronto del payload con la baseline; nessun merge o rollback eseguito.
- Comunicazione: il README contiene il riferimento storico all'unico stakeholder dichiarato, Marco Martorana. Non è prova indipendente di lettura o di nuova comunicazione relativa a questa review; nessun messaggio esterno inviato. Il responsabile deve prendere visione dei rilievi prima della decisione.

**Raccomandazione: da rivedere prima di approvare (proposta di changes-requested, non una decisione registrata).** Il gate strutturale positivo non rileva il seguente difetto semantico.

## Rilievi e azioni richieste

1. **Validazione della durata del ciclo — blocco raccomandato prima della release.** Il guardrail di dominio richiede errore esplicito o valore nullo documentato per input invalidi. `settimana_ciclo(date(2026, 9, 7), date(2026, 9, 7), settimane=-1)` restituisce invece `1`, incompatibile con l'intervallo 1..N. `conteggio_settimane(2026, 8, date(2026, 9, 7), settimane=0)` restituisce `{}` senza rifiutare il ciclo invalido. Riproduzione reale in `evidence/review-input-validation.log` (exit 0 significa esecuzione della sonda, non superamento di un test). Azione proposta al manutentore Marco Martorana: validazione coerente di N positivo nelle API, regressioni per N nullo/negativo anche nei mesi interamente precedenti l'inizio, aggiornamento delle evidenze interessate e nuova suite/verify/pre-release/review-release. Se viene cambiato il contratto della specifica, occorre riconfermare il design pertinente prima di proseguire.
2. **Destinazione del merge — prerequisito operativo.** Marco Martorana deve confermare il branch principale e la baseline prima del rollout. Non creare o assumere automaticamente un branch `main`. La procedura ora specifica un vero commit di merge per rendere applicabile `revert -m 1`; modifiche al payload durante l'integrazione invalidano le prove e richiedono nuova verifica.

## Prossimo passo umano

Valutare questi rilievi e la raccomandazione; correggere il difetto e aggiornare le prove prima di una nuova approvazione. L'approvazione storica non copre la candidata corrente. Non è stato eseguito `dfd decide`, né alterato lo storico o alcun fingerprint per superare i gate. Nessun rollout eseguito.
