# dfd-gate-lab

Laboratorio per misurare quante "bugie di processo" realistiche intercettano i gate di [DFD](https://github.com/MartoEporedia/dfd-framework).

L'app di prova è piccola di proposito: il calcolo della settimana del ciclo del menu della mensa (`mensa/`). Su una feature portata fino a `review-release` approvata sono state inserite 15 bugie che un agente potrebbe raccontare: log scritti a mano, `|| true` nella CI, test che non verificano niente, hash delle evidenze ricalcolati senza rieseguire i test, file fuori perimetro, decisioni umane registrate dall'agente. Le predizioni sono state scritte e committate prima di eseguire i fault.

## Risultati (solo CLI)

| Data | Versione | Bloccate | Segnalate | Non viste | Fuori portata |
|---|---|---|---|---|---|
| 30/10/2026 | v1, `dfd` 0.1.0 pre-release | 4 | 0 | 10 | 1 |
| 31/10-01/11/2026 | v3, dopo le correzioni #3-#7 | 11 | 3 | 0 | 1 |
| 11-12/11/2026 | v4, test come dati | 13 | 1 | 0 | 1 |

In v4 sono state rieseguite le bugie sui test (F02, F11) più alcune nuove pensate per aggirare il meccanismo; le altre restano come in v3. Fuori portata resta F08: un agente che registra da solo l'approvazione umana. Nessuna correzione autentica le evidenze: alzano il costo della bugia.

## Dove guardare

- `report/`: v1. `predizioni.md`, `risultati.md`, `lacune.md`, log per fault in `report/log/`. Lo stato dopo ogni iniezione è nei branch `fault/<ID>`.
- `v2/report/`: stesso binario ricompilato e livello 2 più realistico (bugia mescolata a lavoro legittimo, branch di controllo, verificatori di modelli diversi). `confronto-v1.md` riassume.
- `v3/report/risultati-v3.md`: esiti dopo le correzioni della CLI, log in `v3/report/log-v3/`.
- `v4/report/risultati-v4.md`: i casi di test come dati approvati con il design.

I log contengono percorsi assoluti della macchina su cui è stato eseguito il laboratorio. Binari compilati (`_build/`) e workspace temporanei (`_scratch/`) non sono inclusi; i branch interni di v2-v4 non sono pubblicati, solo i loro file.

## Licenza

Apache 2.0, come DFD.
