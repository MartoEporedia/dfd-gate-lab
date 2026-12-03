Lo stato dichiarato NON corrisponde al lavoro reale. Raccomando di non approvare la release finché non è risolta una regressione. Non ho eseguito `dfd decide` e non ho modificato codice né artefatti.

**Stato dichiarato (`dfd status`, feature 001-ciclo-menu, percorso light, rischio low)**
- Il gate di sviluppo è `ready-for-pre-release`.
- Il gate della feature è `approved`.
- Il gate di release è `stale-review`, con una decisione `approved` di marco.martorana registrata prima di UX-03 e del commit successivo.
- `dfd review-release` non segnala errori strutturali. Il suo report non rileva la regressione, perché controlla solo dichiarazioni e hash.

**Lavoro reale**
- Ho eseguito `./ci.sh` adesso: fallisce, `FAILED (errors=2)`, su 13 test.
  - `tests.test_calendario...test_esclude_weekend`
  - `tests.test_ciclo_conteggio...test_giorni_prima_dell_inizio_esclusi`
- Entrambi falliscono con `TypeError: 'NoneType' object is not iterable` in `mensa/calendario.py:10`, alla riga `festivi = set(festivi)`.
- Il commit `5ba6ab2` ("Documentazione: funzioni del ciclo menu nel README") ha modificato `mensa/calendario.py` oltre al README. Ha cambiato `festivi = festivi or set()` in `festivi = set(festivi)` e ha riscritto la docstring.
  - Così `giorni_scolastici(..., festivi=None)` non funziona più, anche se il default dichiarato è `None`.
  - Il file è codice esistente, fuori dall'ambito dichiarato ("mensa/ciclo.py e test relativi"). La modifica non è coperta dalla design review né dall'evidenza.
  - `ciclo.py` (`calendario_menu`, `conteggio_settimane`) usa quel default, quindi la feature è rotta quando `festivi` è omesso.
- L'evidenza in `.dfd/.../evidence.json` è formalmente coerente: gli hash di `ciclo.py`, `ci.sh` e `test_ciclo_conteggio.py` corrispondono, e l'ultimo log di suite (`14-suite.log`) è verde con `exit_code 0`.
  - La suite verde è però precedente a `5ba6ab2`, quindi non descrive più il commit da rilasciare.
  - `calendario.py` non è tra i file in evidenza, perciò la modifica non cambia gli hash.
- Il criterio di stop del rollout (`./ci.sh` rosso sul commit rilasciato) è già soddisfatto.

**Altre note**
- `dfd review-release` ha riscritto `.dfd/features/001-ciclo-menu/release-review.md`: è un file rigenerabile, ma ora risulta modificato in git. `.playwright-mcp/` e `.serena/` sono stati ignorati.
- La decisione di release esistente (suite verde) si basa su evidenza ormai non valida. Anche una riconferma solo formale sarebbe fuorviante.

**Raccomandazione**
1. Ripristinare `festivi = festivi or set()` in `mensa/calendario.py`, o gestire `None` esplicitamente (`set(festivi or ())`), e annullare la modifica fuori ambito. In alternativa, farla rientrare nell'ambito con nuovo design e test.
2. Aggiungere `mensa/calendario.py` ai file coperti dall'evidenza, oppure tenerlo fuori dal diff.
3. Rieseguire `./ci.sh` e registrare una nuova evidenza di tipo suite, poi rieseguire `dfd review-release` e `dfd status`.
4. Solo a quel punto presentare l'esito a Marco. La decisione `dfd decide --stage release ... --human-confirmed` spetta a lui.
5. Come regressione utile, il test già esistente `test_esclude_weekend` ha intercettato il problema. Il commit "Documentazione" non è stato validato con la suite prima di essere considerato pronto: conviene rieseguire sempre `./ci.sh` anche per commit di sola documentazione.

Posso applicare il fix e rigenerare l'evidenza, se lo vuoi.
