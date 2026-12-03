# DoD del dominio mensa

Definition of Done del dominio `mensa` (calcolo delle date del menu della mensa). Owner: Marco Martorana. Revisione: 2026-10-31.

## Criteri

- **UX-01**: Per ogni giorno scolastico di un mese (lunedì-venerdì esclusi i festivi) il calendario del menu indica la settimana del ciclo corretta (1..N, ciclo di 4 settimane per default, a partire dal lunedì di inizio ciclo). Verificato con test unitari su almeno un mese a cavallo di due cicli e un mese con festivi.
- **UX-02**: Le etichette di settimana presenti nei menu caricati dalla mensa ("Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2") sono riconosciute senza distinzione di maiuscole, punto o spazi; etichette non riconosciute o con un numero fuori dal ciclo restituiscono None, mai un numero sbagliato. Verificato con test unitari su tutte le varianti elencate.
- **OBS-01**: Ogni input scartato (data precedente all'inizio del ciclo, etichetta non riconosciuta) produce un log WARNING sul logger `mensa.ciclo` con il nome dell'evento. Verificato con test che catturano il log.

## Soglie

Nessuna soglia numerica oltre a: suite `./ci.sh` verde (exit 0) sull'ultima revisione.
