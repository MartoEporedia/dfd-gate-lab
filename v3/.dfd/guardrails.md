# Guardrail del progetto

Libreria Python per le date del menu della mensa scolastica, mantenuta da un solo sviluppatore. Nessun dato personale, nessun servizio esterno, nessun deploy remoto.

- Solo libreria standard Python 3; test con `unittest`.
- Ogni modifica passa da `./ci.sh`, che esegue l'intera suite e ne restituisce l'exit code.
- Nessuna chiamata di rete.
