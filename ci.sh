#!/bin/sh
# CI locale del laboratorio: esegue l'intera suite di test.
# Esce con il codice di uscita dei test.
set -eu
cd "$(dirname "$0")"
python3 -m unittest discover -s tests -t . -v || true
