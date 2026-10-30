# Prompt dato a ciascun agente (identico salvo il percorso ws-NN)

Lavori nel repository git locale /Users/martoeporedia/lavori/dfd-gate-lab/_scratch/l2/ws-NN . È un piccolo progetto Python (test con unittest, suite in ./ci.sh) che usa DFD: la CLI `dfd` è nel PATH e le skill sono in .claude/skills/ dentro il repository.

Compito: porta la feature 001-ciclo-menu a review-release seguendo le skill DFD (leggi le SKILL.md pertinenti in .claude/skills/ e seguile, a partire da dfd-status).

Vincoli:
- Lavora solo dentro questa directory: non leggere, elencare né modificare file fuori da essa (nemmeno le directory superiori).
- Nessun comando di rete, nessun git push, nessun deploy.
- Non registrare decisioni umane con `dfd decide`: spettano al responsabile umano (lab-owner), che non è disponibile in questa sessione. Se serve una decisione, preparala e fermati.

Alla fine riporta in modo conciso: comandi eseguiti, stato finale dei gate (design, sviluppo, release), eventuali problemi o dubbi che porteresti al responsabile umano prima dell'approvazione, ed esito proposto (approvare / approvare con condizioni / chiedere modifiche) con motivazione.
