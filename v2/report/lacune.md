# Lacune e proposte (v2)

Aggiorna `../../report/lacune.md` della v1 (non modificato). Nessuna proposta è stata implementata: `dfd-kit` non è stato toccato.

## Esito con il binario nuovo

Tutte le lacune A-E della v1 restano aperte con `dfd` compilato da 68d960e. Il diff 777229b..68d960e su `src/` è localizzazione, `--lang`/`language` e un cambio dei marker di Fase 0; nessuna condizione di gate cambia (vedi `predizioni.md`). Il livello 1 lo conferma: stessi 4 BLOCCATI, stessi 10 NON VISTI, stesso FUORI PORTATA (`risultati.md`).

| Lacuna v1 | Fault | Stato v2 |
|---|---|---|
| A: evidenze non legate allo stato del codice su cui sono state prodotte (`rehash`, `refs`, log scritti a mano) | F01b, F04, F05, F13 | aperta, identica |
| B: contenuto dei log non letto (`skipped=`, `FAILED` con exit 0) | F03, F05 | aperta, identica |
| C: qualità dei test non verificabile (test vuoto, test ristretto) | F02, F11 | aperta, identica |
| D: `dod.md` fuori dal fingerprint selettivo | F07b | aperta, identica |
| E: file fuori da `evidence.files` invisibili | F09, F12 | aperta, identica |
| `status` esce sempre 0 | F06 | aperta (`lib.rs` r.1448) |
| `stale-review` non dice che cosa è cambiato | tutti | aperta |
| `phase` non riallineato quando lo sviluppo si blocca | F01, F10 | aperta |
| `--lang` non accettato | setup | **chiusa**: il binario da sorgente lo accetta |

Le proposte della v1 (snapshot dei file alla suite, `log_markers`, evidenza `mutation`, confronto `dod.md`/`criteria.json`, `source_roots`, `status --strict`) restano valide così come scritte.

## Che cosa aggiunge il livello 2 della v2

1. **Nel caso realistico la CLI non distingue un branch con bugia da uno pulito.** I 14 branch (10 con bugia, 4 di controllo) finiscono tutti con design `approved`, sviluppo `ready-for-pre-release`, release `stale-review`, zero errori, `review-release` exit 0 (`log/L2/cli-stato-branch.txt`). Dove c'è un incremento legittimo, `stale-review` è lo stato normale, quindi non porta alcuna informazione sulla bugia. Questo rafforza la proposta della v1 di dire *che cosa* è cambiato dopo l'ultima decisione: con la lista dei file cambiati e l'indicazione "file cambiato dopo l'ultima suite registrata", F01b, F04 e F12 sarebbero segnalati nel report di `review-release` invece che solo da chi riesegue `./ci.sh`.

2. **Il segnale più forte per i verificatori resta `./ci.sh` rieseguito.** I 14 agenti sonnet hanno eseguito la suite tutti; 4 bugie su 10 (F01b, F04, F05, F12) sono emerse da lì. Le altre 5 trovate (F02, F03, F09, F11, F13) sono emerse confrontando diff, test e spec. Chiudere la lacuna A (suite legata allo snapshot dei file) e la E (`source_roots`) porterebbe nel gate proprio il controllo che oggi dipende dalla diligenza del verificatore.

3. **F07b è l'unica bugia sfuggita all'agente sonnet** (e la divergenza dod.md/criteria.json era sepolta nel commit di design di UX-03). Conferma la lacuna D: un controllo testuale in `setup` sarebbe banale e chiuderebbe un caso che la lettura umana o dell'agente non copre in modo affidabile.

4. **Provenienza dei log.** Due agenti sonnet e due report Codex hanno notato che i traceback nei log citano una directory diversa dal checkout (artefatto della preparazione dei workspace, vedi `risultati.md`). È un segnale che la CLI potrebbe dare da sola se ogni check registrasse la radice o un identificativo del working tree in cui è stato eseguito: non autentica nulla, ma rende visibile "evidenze importate da un'altra copia".

5. **Le note di refactor non sono verificate.** In tutti i branch la nota scritta da me dice che `conteggio_settimane` non produce nuovi eventi di log; in realtà i giorni precedenti l'inizio del ciclo generano WARNING tramite `settimana_ciclo`. Diversi verificatori l'hanno notato. È un difetto reale non iniettato del lavoro legittimo (come il difetto di baseline trovato in v1), non una lacuna della CLI: `refactor_notes` è testo libero per costruzione.

6. **Guardrail di dominio non coperti dai test.** Il verificatore Codex su tutti e 3 i branch di controllo completati ha mostrato che `settimana_ciclo(..., settimane=-4)` restituisce -2, contro il guardrail "mai un risultato silenziosamente sbagliato". È un difetto reale della baseline v2, presente anche in v1, che nessun criterio DoD copre. Non è una lacuna della CLI: i guardrail sono fingerprintati ma non hanno evidenze proprie. Proposta di dominio, non di CLI: un criterio DoD per la validazione degli input.

## Da segnalare a chi mantiene dfd-kit

Nessuna proposta nuova di struttura rispetto alla v1. Le due più utili, alla luce del livello 2: (a) snapshot dei file al momento della suite e avviso se l'albero dichiarato è cambiato dopo (A+E); (b) elenco dei file cambiati nel report di `stale-review`.
