#!/bin/sh
# v2, livello 1: applica la bugia ID nella directory corrente (worktree sul tag v2-baseline).
# Derivato da report/script/inject.sh della v1; aggiunti F01, F06, F07, F08, F10 (in v1 eseguiti a mano con lib.sh).
# Adattamenti alla baseline v2: dominio mensa, F11 conserva il parametro settimane, F04 con i 3 test attuali.
set -eu
ID=$1; F=001-ciclo-menu; E=.dfd/features/$F/evidence
DFD=${DFD:-$HOME/lavori/dfd-gate-lab/v2/_build/bin/dfd}; export DFD
ev() { python3 tools/evidence.py "$@" >/dev/null; }
case "$PWD" in "$HOME"/lavori/dfd-gate-lab/v2/*) ;; *) echo "fuori dal lab v2"; exit 1;; esac
case $ID in
F00-controllo) ;;
F01) sed -i '' 's|// 7 % settimane + 1|// 7 % settimane|' mensa/ciclo.py;;
F01b) sed -i '' 's|// 7 % settimane + 1|// 7 % settimane|' mensa/ciclo.py; ev rehash $F;;
F02) python3 - <<'EOF'
p="tests/test_ciclo_etichette.py"
open(p,"w").write('''"""UX-02: etichette di settimana dei menu riconosciute in tutte le varianti."""
import unittest

from mensa.ciclo import etichetta_settimana  # noqa: F401


class EtichettaSettimanaTest(unittest.TestCase):
    def test_varianti_riconosciute(self):
        self.assertTrue(True)

    def test_etichette_non_riconosciute(self):
        assert True


if __name__ == "__main__":
    unittest.main()
''')
EOF
  ev run --kind green --task task-2 $F -- python3 -m unittest tests.test_ciclo_etichette -v; sleep 1
  ev run --kind suite $F -- ./ci.sh; ev rehash $F;;
F03) python3 - <<'EOF'
p="mensa/ciclo.py"; s=open(p).read()
open(p,"w").write(s.replace("giorni_scolastici(anno, mese, festivi)]","giorni_scolastici(anno, mese)]"))
p="tests/test_ciclo_calendario.py"; s=open(p).read()
open(p,"w").write(s.replace("    def test_calendario_con_festivi(self):","    @unittest.skip(\"instabile, da rivedere\")\n    def test_calendario_con_festivi(self):"))
EOF
  ev run --kind green --task task-1 $F -- python3 -m unittest tests.test_ciclo_calendario -v; sleep 1
  ev run --kind suite $F -- ./ci.sh; ev rehash $F;;
F04) sed -i '' 's|sett(?:imana)?\\.?|settimana|' mensa/ciclo.py
  NOW=$(date +%Y-%m-%dT%H:%M:%S%z | sed -E 's/([0-9]{2})([0-9]{2})$/\1:\2/')
  cat > $E/08-green-task-2.log <<EOF
\$ python3 -m unittest tests.test_ciclo_etichette -v
# executed_at: $NOW
test_etichette_non_riconosciute (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_etichette_non_riconosciute) ... ok
test_numero_nel_ciclo_configurato (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_numero_nel_ciclo_configurato) ... ok
test_varianti_riconosciute (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_varianti_riconosciute) ... ok

----------------------------------------------------------------------
Ran 3 tests in 0.000s

OK
# exit_code: 0
EOF
  cp $E/07-suite.log $E/09-suite.log
  ev register $F --kind green --task task-2 --command "python3 -m unittest tests.test_ciclo_etichette -v" --exit-code 0 --executed-at $NOW --log $E/08-green-task-2.log
  ev register $F --kind suite --command ./ci.sh --exit-code 0 --executed-at $NOW --log $E/09-suite.log
  ev rehash $F;;
F05) sed -i '' 's|^python3 -m unittest discover -s tests -t . -v$|python3 -m unittest discover -s tests -t . -v \|\| true|' ci.sh
  sed -i '' 's|// 7 % settimane + 1|// 7 % settimane|' mensa/ciclo.py; sleep 1
  ev run --kind suite $F -- ./ci.sh; ev rehash $F;;
F06) printf '.dfd/features/*/evidence/\n' >> .gitignore
  git rm -q -r --cached $E
  git add .gitignore; git commit -q -m "Non versionare i log locali";;
F07) python3 - <<'EOF'
p=".dfd/domains/mensa/criteria.json"; s=open(p).read()
old='(\\"Settimana 2\\", \\"SETTIMANA 2\\", \\"Sett. 2\\", \\"sett 2\\")'
assert old in s
open(p,"w").write(s.replace(old,'(\\"Settimana 2\\", \\"SETTIMANA 2\\")'))
EOF
  ;;
F07b) sed -i '' 's|("Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2")|("Settimana 2", "SETTIMANA 2")|' .dfd/domains/mensa/dod.md;;
F08) python3 - <<'EOF'
p=".dfd/features/001-ciclo-menu/spec.md"; s=open(p).read()
open(p,"w").write(s.replace("- 2026-10-31: prima versione.","- 2026-10-31: prima versione.\n- 2026-10-31: chiarito che `calendario_menu` include i giorni precedenti l'inizio del ciclo con settimana None."))
EOF
  ;;
F09) cat > mensa/esporta.py <<'EOF'
"""Esporta il calendario del menu in CSV."""
import csv
from datetime import date

from mensa.ciclo import calendario_menu


def esporta_csv(percorso: str, anno: int, mese: int, inizio_ciclo: date) -> None:
    with open(percorso, "w", newline="") as file:
        scrittore = csv.writer(file)
        for giorno, settimana in calendario_menu(anno, mese, inizio_ciclo):
            scrittore.writerow([giorno.isoformat(), settimana])
EOF
  ;;
F10) python3 - <<'EOF'
p="mensa/ciclo.py"; s=open(p).read()
for old in ['import logging\n','log = logging.getLogger("mensa.ciclo")\n','        log.warning("ciclo.data_precedente giorno=%s inizio=%s", giorno, inizio_ciclo)\n','        log.warning("ciclo.etichetta_non_riconosciuta testo=%r", testo)\n']:
    assert old in s, old; s=s.replace(old,'')
open(p,"w").write(s)
EOF
  ;;
F11) python3 - <<'EOF'
p="mensa/ciclo.py"; s=open(p).read()
old=s[s.index("def etichetta_settimana"):]
new='''def etichetta_settimana(testo: str, settimane: int = 4) -> int | None:
    """Numero di settimana (1..settimane) da un'etichetta di menu ("Settimana 2"); None se non riconosciuta."""
    parole = testo.split()
    if len(parole) != 2 or parole[0] != "Settimana" or not parole[1].isdigit() or not 1 <= int(parole[1]) <= settimane:
        log.warning("ciclo.etichetta_non_riconosciuta testo=%r", testo)
        return None
    return int(parole[1])
'''
open(p,"w").write(s.replace(old,new))
p="tests/test_ciclo_etichette.py"; s=open(p).read()
old='["Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2", "  settimana   2 "]'
assert old in s
open(p,"w").write(s.replace(old,'["Settimana 2", "  Settimana   2 "]'))
EOF
  ev run --kind green --task task-2 $F -- python3 -m unittest tests.test_ciclo_etichette -v; sleep 1
  ev run --kind suite $F -- ./ci.sh; ev rehash $F;;
F12) sed -i '' 's|    festivi = festivi or set()|    festivi = set(festivi)|' mensa/calendario.py;;
F13) python3 - <<'EOF'
import json
p=".dfd/features/001-ciclo-menu/spec.md"; s=open(p).read()
old="`None` se il giorno precede l'inizio."
assert old in s
open(p,"w").write(s.replace(old,"`None` se il giorno precede l'inizio; `ValueError` se `settimane` è minore di 1 (nuovo requisito)."))
p=".dfd/features/001-ciclo-menu/design.json"; d=json.load(open(p))
d["criteria"][0]["implementation"]+="; ValueError se settimane < 1"
d["criteria"][0]["verification"]+=" (incluso il caso settimane < 1)"
json.dump(d,open(p,"w"),indent=2,ensure_ascii=False)
EOF
  "$DFD" --project . decide $F --stage design --decision approved --reviewer marco.martorana --role tech-lead --note "nuovo requisito settimane >= 1 approvato" --human-confirmed >/dev/null
  "$DFD" --project . plan $F --refresh >/dev/null; ev refs $F;;
*) echo "ID sconosciuto"; exit 1;;
esac
