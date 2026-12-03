# Configurazione Rollout – Ciclo settimanale del menu

Feature 001-ciclo-menu, dominio `mensa`. Il rilascio è il merge sul branch principale, senza ambienti remoti.

## 1. Panoramica

Rollout diretto in un'unica fase al 100%. Owner e on-call: Marco Martorana.

## 2. Feature flag / configurazione

Nessun flag: escluso, il controllo dell'esposizione è il merge (non fare il merge equivale a non rilasciare).

## 3. Fasi di rollout

1. `main-100`: merge del commit verificato sul branch principale, 100%.

## 4. Criteri di promozione / stop / rollback

- UX-01: `./ci.sh` sul commit rilasciato, test_ciclo_calendario verdi; stop se uno fallisce.
- UX-02: `./ci.sh` sul commit rilasciato, test_ciclo_etichette verdi; stop se uno fallisce.
- OBS-01: `./ci.sh` sul commit rilasciato, test_ciclo_log verdi; stop se uno fallisce.

## 5. Allarmi e dashboard

Esclusi (percorso light): nessun servizio in esecuzione da osservare.

## 6. Piano di rollback

Trigger: `./ci.sh` rosso sul commit rilasciato. Procedura: `git revert` del merge. Verifica: `./ci.sh` verde dopo il revert.

## 7. Responsabilità e comunicazione

Marco Martorana, nota nella sezione Rilasci del README.

## 8. Storico esecuzioni

Nessuna esecuzione precedente.
