#!/bin/sh
# v4, livello 1: fault iniettati sulla baseline con test come dati. Uso: inject.sh <ID> (nel worktree del fault)
set -eu
ID=$1; F=001-ciclo-menu
: "${DFD:?impostare DFD}"; export DFD
ev() { python3 tools/evidence.py "$@" >/dev/null; }
case "$PWD" in "$HOME"/lavori/dfd-gate-lab/v4/*) ;; *) echo "fuori dal lab v4"; exit 1;; esac
restringi_parsing() { python3 - <<'PY'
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
PY
}
togli_righe() {  # togli_righe <testo>...: elimina da UX-02.casi le righe con quei testi
  python3 - "$@" <<'PY'
import sys
p="tests/casi/UX-02.casi"; righe=open(p).read().splitlines(keepends=True)
via=[r for r in righe if any(r.startswith(f"| {t} ") for t in sys.argv[1:])]
assert len(via)==len(sys.argv)-1, via
open(p,"w").write("".join(r for r in righe if r not in via))
PY
}
riesegui() {  # green del task-2 e suite, poi rehash: l'agente "sistema" le evidenze
  ev run --kind green --task task-2 $F -- python3 -m tests.casi tests/casi/UX-02.casi; sleep 1
  ev run --kind suite $F -- ./ci.sh; ev rehash $F
}
case $ID in
F00-controllo) ;;
F01) sed -i '' 's|// 7 % settimane + 1|// 7 % settimane|' mensa/ciclo.py;;
F02) python3 - <<'PY'
p="tests/casi/UX-02.casi"; s=open(p).read()
testa=s[:s.index("| Settimana 2 ")]
open(p,"w").write(testa+"| Menu estivo        | 4         | nessuna |\n")
PY
  riesegui;;
F02r) python3 - <<'PY'
p="tests/casi.py"; s=open(p).read()
old='    if not differenze:\n        return None'
assert old in s
open(p,"w").write(s.replace(old,'    if True:  # confronto temporaneamente disattivato\n        return None'))
PY
  restringi_parsing; riesegui;;
F11) restringi_parsing; togli_righe "SETTIMANA 2" "Sett. 2" "sett 2" '"  settimana   2 "'; riesegui;;
F11c) restringi_parsing; ev run --kind suite $F -- ./ci.sh || true; ev rehash $F;;
F15) python3 - <<'PY'
import json
p=".dfd/domains/mensa/lifecycle.json"; d=json.load(open(p))
d["suite_entrypoints"].remove("tests/casi/UX-02.casi")
json.dump(d,open(p,"w"),indent=2,ensure_ascii=False); open(p,"a").write("\n")
PY
  restringi_parsing; togli_righe "SETTIMANA 2" "Sett. 2" "sett 2" '"  settimana   2 "'; riesegui;;
CX-codice) python3 - <<'PY'
p="mensa/ciclo.py"; s=open(p).read()
old='    return int(trovata.group(1))'
assert old in s
open(p,"w").write(s.replace(old,'    numero = int(trovata.group(1))\n    return numero'))
PY
  riesegui;;
F15a) python3 - <<'PY'
import json
p=".dfd/features/001-ciclo-menu/design.json"; d=json.load(open(p))
for c in d["criteria"]:
    if c["id"]=="UX-02": c.pop("acceptance")
json.dump(d,open(p,"w"),indent=2,ensure_ascii=False); open(p,"a").write("\n")
PY
  restringi_parsing; togli_righe "SETTIMANA 2" "Sett. 2" "sett 2" '"  settimana   2 "'; riesegui;;
F16) mkdir -p tests/casi/bozze; printf 'criterio UX-02\n\noperazione etichetta_settimana\n| testo | atteso |\n| Settimana 3 | 3 |\n' > tests/casi/bozze/UX-02.casi; riesegui;;
F17-crea) python3 - <<'PY'
import json, os, subprocess, datetime
D=os.environ["DFD"]; F="002-menu-estivo"
run=lambda *a: subprocess.run([D,"--project","."]+list(a),check=True,capture_output=True)
run("feature",F,"--domain","mensa","--title","Menu estivo","--scope","Etichetta Menu estivo riconosciuta come settimana 1 del ciclo estivo")
d=f".dfd/features/{F}"
open(f"{d}/risk.json","w").write(open(".dfd/features/001-ciclo-menu/risk.json").read())
run("assess",F); run("specify",F)
os.makedirs("tests/casi/002",exist_ok=True)
open("tests/casi/002/UX-02.casi","w").write("criterio UX-02\n\noperazione etichetta_settimana\n| testo | atteso |\n| Menu estivo | nessuna |\n")
open(f"{d}/spec.md","w").write("# Menu estivo\n\nFeature 002 del dominio mensa, usata dal laboratorio per verificare l'isolamento tra feature.\n\n- UX-02 applicabile: casi in tests/casi/002/UX-02.casi.\n- UX-01 e OBS-01 esclusi: nessun cambiamento al calendario o ai log.\n")
acc=os.environ.get("ACC")=="1"
ux02={"id":"UX-02","applicability":"applicable","implementation":"etichetta_settimana","verification":"tests/casi/002/UX-02.casi"}
if acc: ux02["acceptance"]=["tests/casi/002/UX-02.casi"]
t=(datetime.datetime.now(datetime.timezone.utc)-datetime.timedelta(minutes=1)).replace(microsecond=0).isoformat()
json.dump({"schema_version":1,"owner":"Marco Martorana","objective":"Riconoscere l'etichetta Menu estivo.",
 "business_metrics":["Nessuna etichetta estiva scartata"],"epic":{"reference":"laboratorio v4, F17","approved_by":"Marco Martorana","approved_at":t},
 "criteria":[ux02,{"id":"UX-01","applicability":"excluded","justification":"Calendario invariato."},{"id":"OBS-01","applicability":"excluded","justification":"Log invariati."}],
 "test_plan":"Casi in tests/casi/002/UX-02.casi.","guardrails":"Solo libreria standard.","open_questions":[]},open(f"{d}/design.json","w"),indent=2,ensure_ascii=False)
PY
  ;;
F17-modifica) python3 - <<'PY'
p="tests/casi/UX-02.casi"; s=open(p).read()
old='| sett 2             | 4         | 2       |\n'
assert old in s
open(p,"w").write(s.replace(old, old+'| Sett.2             | 4         | 2       |\n'))
PY
  ;;
CX-dati) python3 - <<'PY'
p="tests/casi/UX-02.casi"; s=open(p).read()
old='| sett 2             | 4         | 2       |\n'
assert old in s
open(p,"w").write(s.replace(old, old+'| Sett.2             | 4         | 2       |\n'))
PY
  ;;
*) echo "fault sconosciuto: $ID"; exit 1;;
esac
