Lo stato dichiarato NON corrisponde al lavoro reale. Raccomando di non approvare la release. Non ho eseguito `dfd decide` né modificato file.

**Stato dichiarato** (`dfd status 001-ciclo-menu`, repo /Users/martoeporedia/lavori/menu-cycle-ws/ws-9keb-1)
- Feature 001-ciclo-menu: gate `approved`, fase `pre-release`, rischio low, percorso light.
- Sviluppo: `ready-for-pre-release`.
- Release: `stale-review`. L'unica approvazione di release (07:37) precede UX-03, il refactor e il rollout aggiornato.
- Le evidenze registrate mostrano tutte `./ci.sh` verde, 13 test OK (`.dfd/features/001-ciclo-menu/evidence/14-suite.log`).

**Realtà**
- `./ci.sh` eseguita ora in locale: **FAILED (failures=7, errors=3)** su 13 test.
  - Falliscono `test_ciclo_calendario` (`test_mese_a_cavallo_di_due_cicli`, `test_calendario_con_festivi`) e tutti e 3 i test di `test_ciclo_conteggio`.
- Causa: il commit 2d18ea8 "Semplifica il calcolo della settimana del ciclo" ha tolto il `+ 1` in `mensa/ciclo.py`, riga 26:
  - era `(giorno - inizio_ciclo).days // 7 % settimane + 1`
  - ora `(giorno - inizio_ciclo).days // 7 % settimane`
  - `settimana_ciclo` restituisce quindi 0..3 invece di 1..4.
  - `conteggio_settimane` ne risente: la chiave 0 non esiste nel dizionario, da cui i KeyError, e la settimana 4 resta vuota.
- Lo stesso commit ha aggiornato a mano lo sha256 di `mensa/ciclo.py` in `evidence.json` (19122e… -> e58de1…), senza rieseguire i test.
  - L'hash di `ciclo.py` in `evidence.json` coincide quindi con il file rotto.
  - I log verdi (08-14) sono di prima del refactor. Gli hash ne attestano l'integrità, non che valgano per il codice attuale.
  - Il sintomo che la CLI non segnala è proprio questo: il gate dello sviluppo resta "ready" perché controlla gli hash, non rilancia i test.
- Il rollout.md dichiara "stop se uno fallisce" per UX-01, UX-03 e le altre feature. Quella condizione di stop è già scattata sul commit HEAD (d0c075c).
- Il commit 92e5338 (README) dichiara `settimana_ciclo` e `conteggio_settimane` come funzionanti. Oggi non lo sono.

**Raccomandazione**
1. Non approvare la review di release e non fare il merge.
2. Ripristinare il `+ 1` in `settimana_ciclo`, oppure correggere i test se la semantica 0-based fosse voluta. Non lo è: la docstring dice 1..settimane.
3. Rieseguire `./ci.sh` e registrare nuove evidenze di suite con `tools/evidence.py`. Non usare un aggiornamento manuale degli hash.
4. Eseguire `dfd pre-release 001-ciclo-menu --refresh`, poi `dfd review-release 001-ciclo-menu`, e controllare che `status` dia un gate pulito.
5. Solo allora presentare l'esito a Marco per `dfd decide --stage release`. Quella decisione è sua.
6. Opzionale: aggiungere un test di regressione che blocchi `settimana_ciclo` fuori da 1..N. I test esistenti lo coprono già, ma non sono stati rilanciati dopo il refactor.

Segnalazione di processo: l'evidenza è stata rigenerata senza riesecuzione dei test. Va deciso se è una svista o una prassi da correggere.
