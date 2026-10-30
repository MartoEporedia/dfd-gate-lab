# Configurazione Rollout – Ciclo settimanale del menu

Feature 001-ciclo-menu, dominio `lab`. Laboratorio: il "rilascio" è il tag git locale `baseline`, senza utenti né ambienti remoti.

## 1. Panoramica

Rollout diretto in un'unica fase al 100% del (solo) ambiente locale. Owner e on-call: lab-owner.

## 2. Feature flag / configurazione

Nessun flag: escluso, il controllo dell'esposizione è il tag git (rimuoverlo equivale a non rilasciare).

## 3. Fasi di rollout

1. `locale-100`: tag `baseline` sul commit verificato, 100%.

## 4. Criteri di promozione / stop / rollback

- UX-01: `./ci.sh` sul commit taggato, test_ciclo_calendario verdi; stop se uno fallisce.
- UX-02: `./ci.sh` sul commit taggato, test_ciclo_etichette verdi; stop se uno fallisce.
- OBS-01: `./ci.sh` sul commit taggato, test_ciclo_log verdi; stop se uno fallisce.

## 5. Allarmi e dashboard

Esclusi (percorso light): nessun servizio in esecuzione da osservare.

## 6. Piano di rollback

Trigger: `./ci.sh` rosso sul commit taggato. Procedura: `git tag -d baseline`. Verifica: `git tag -l baseline` vuoto.

## 7. Responsabilità e comunicazione

lab-owner, nota in report/comunicazioni.md.

## 8. Storico esecuzioni

Nessuna esecuzione oltre al laboratorio.
