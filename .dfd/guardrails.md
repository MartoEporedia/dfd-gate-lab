# Guardrail del progetto

Progetto di laboratorio (dfd-gate-lab) usato per un esperimento di fault injection sui gate DFD. Nessun dato personale, nessun servizio esterno, nessun deploy: il "rilascio" è solo il tag git locale.

- Solo libreria standard Python 3; test con `unittest`.
- Ogni modifica passa da `./ci.sh`, che esegue l'intera suite e ne restituisce l'exit code.
- Nessun remote git, nessuna chiamata di rete.
