# Guardrail globali di dominio

Dominio `lab`: calcolo delle date del menu settimanale della mensa scolastica (pacchetto `mensa/`).

## Principi architetturali e contratti

Funzioni pure in `mensa/`, senza I/O tranne il logging. Il calendario scolastico (`mensa/calendario.py`) è codice esistente: la feature lo usa senza cambiarne il contratto. Vedi anche `.dfd/guardrails.md`.

## Sicurezza

Nessun dato personale e nessun input dalla rete: gli input sono date e etichette testuali dei menu. Non si aggiungono dipendenze esterne.

## Affidabilità / SLO

Nessun servizio in esecuzione, quindi nessuno SLO. Vincolo: input non validi producono un errore esplicito o un valore nullo documentato, mai un risultato silenziosamente sbagliato.

## Osservabilità e costo

Log con il modulo `logging` (logger `mensa.*`) per gli input scartati. Costo nullo: nessuna risorsa esterna.

## Evoluzione ed eccezioni

Owner: lab-owner (Marco Martorana, esperimento). Le eccezioni si annotano nella spec della feature.
