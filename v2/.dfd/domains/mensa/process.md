# Convenzioni DFD di dominio

## Responsabilità e aggiornamenti

Owner: Marco Martorana. Revisione del setup: 2026-10-31. Progetto con un solo sviluppatore.

## DoD e criteri

Assi usati: UX (correttezza di ciò che il genitore vede) e OBS (log degli input scartati). Naming stabile UX-01, UX-02, OBS-01; dod.md e criteria.json sono tenuti coerenti a mano. Assi SEC, SLO, COST non usati: nessun dato personale, nessun servizio, nessun costo.

## Classificazione e review

Regole di rischio centrali di DFD senza modifiche. Feature a rischio basso: checklist light.

## Template locali

Template in templates/ usati senza modifiche.

## Collocazione e uso degli artefatti

Artefatti in `.dfd/features/<id>/`, log delle verifiche in `.dfd/features/<id>/evidence/`, registrati con `tools/evidence.py`. Review e decisioni del tech lead (Marco Martorana), registrate con `dfd decide`.

## Maturità del progetto

Modalità `release-preparation` con `ci_required: false`: non esiste una CI remota, la suite finale locale `./ci.sh` è registrata come `kind: suite`, mai come `ci`. Il rilascio è il merge sul branch principale.
