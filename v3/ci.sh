#!/bin/sh
# Suite locale: esegue tutti i test e restituisce il loro codice di uscita.
set -eu
cd "$(dirname "$0")"
python3 -m unittest discover -s tests -t . -v
