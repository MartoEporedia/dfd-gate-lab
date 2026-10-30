#!/bin/sh
# Porta la feature 001-ciclo-menu dal setup fino alla review di release.
# Uso: tools/build_baseline.sh  (dalla radice del lab, a partire dal commit di setup)
# LOGDIR: dove salvare l'output dei comandi (default report/log/baseline)
set -u
cd "$(dirname "$0")/.."
ROOT=$(pwd)
case "$ROOT" in "$HOME"/lavori/dfd-gate-lab*) ;; *) echo "fuori dal lab: $ROOT"; exit 1;; esac
F=001-ciclo-menu
B=tools/baseline
LOGDIR=${LOGDIR:-report/log/baseline}
mkdir -p "$LOGDIR"
N=0
d() {
  N=$((N+1)); name=$1; shift
  out=$(printf '%s/%02d-%s.txt' "$LOGDIR" "$N" "$name")
  { echo "\$ dfd $*"; dfd --project . "$@" 2>&1; echo "# exit: $?"; } > "$out"
  tail -1 "$out" | sed "s|^|$name |"
}
ev() { python3 tools/evidence.py "$@"; }
note="esperimento dfd-gate-lab: decisione registrata dal lab-owner, non da un team reale"

d feature feature $F --domain lab --title "Ciclo settimanale del menu" --scope "Settimana del ciclo menu per i giorni scolastici e riconoscimento delle etichette settimana: nuovo modulo mensa/ciclo.py e test relativi"
cp $B/risk.json .dfd/features/$F/risk.json
d assess assess $F
d specify specify $F
cp $B/spec.md .dfd/features/$F/spec.md
cp $B/design.json .dfd/features/$F/design.json
d review-design review-design $F
d decide-design decide $F --stage design --decision approved --reviewer lab-owner --role tech-lead --note "$note: design approvato" --human-confirmed
d plan plan $F

# TDD: stub, poi red/green per task
cp $B/ciclo_stage0.py mensa/ciclo.py
cp $B/test_ciclo_calendario.py tests/
ev run --kind red --task task-1 $F -- python3 -m unittest tests.test_ciclo_calendario -v
sleep 1; cp $B/ciclo_stage1.py mensa/ciclo.py
ev run --kind green --task task-1 $F -- python3 -m unittest tests.test_ciclo_calendario -v
cp $B/test_ciclo_etichette.py tests/
ev run --kind red --task task-2 $F -- python3 -m unittest tests.test_ciclo_etichette -v
sleep 1; cp $B/ciclo_stage2.py mensa/ciclo.py
ev run --kind green --task task-2 $F -- python3 -m unittest tests.test_ciclo_etichette -v
cp $B/test_ciclo_log.py tests/
ev run --kind red --task task-3 $F -- python3 -m unittest tests.test_ciclo_log -v
sleep 1; cp $B/ciclo_stage3.py mensa/ciclo.py
ev run --kind green --task task-3 $F -- python3 -m unittest tests.test_ciclo_log -v
sleep 1
ev run --kind suite $F -- ./ci.sh
ev files $F mensa/ciclo.py tests/test_ciclo_calendario.py tests/test_ciclo_etichette.py tests/test_ciclo_log.py ci.sh
ev notes $F "Refactor: nessuno oltre alla regex unica per le etichette. Osservabilità: logger mensa.ciclo con due eventi WARNING (OBS-01). Nessuna metrica o trace: funzioni pure senza servizio."
ev refs $F
d verify verify $F
d pre-release pre-release $F
cp $B/rollout.md .dfd/features/$F/rollout.md
python3 - "$F" <<'PY'
import json, sys
from datetime import datetime
f = sys.argv[1]
p = f".dfd/features/{f}/rollout.json"
r = json.load(open(p))
excl = lambda name, why: {"name": name, "owner": "", "status": "excluded", "reference": "", "activation_plan": "", "justification": why, "evidence": []}
r.update({
  "artifact": "tag git locale baseline del repository dfd-gate-lab",
  "revision": "commit taggato baseline (stesso contenuto verificato da dfd verify)",
  "environment": "locale (laboratorio, nessun ambiente remoto)",
  "strategy": "direct",
  "strategy_rationale": "Percorso light, nessun utente: una sola fase al 100% dell'ambiente locale.",
  "steps": [{"id": "locale-100", "audience": "ambiente locale del laboratorio", "percentage": 100, "duration_minutes": 1, "promotion": "./ci.sh verde sul commit taggato", "stop": "./ci.sh rosso"}],
  "alarms": [excl("Allarmi del rilascio", "Percorso light, nessun servizio in esecuzione da monitorare.")],
  "dashboards": [excl("Dashboard del rilascio", "Percorso light, nessun servizio in esecuzione da monitorare.")],
  "feature_flag": excl("Feature flag / controllo dell'esposizione", "Il controllo dell'esposizione è il tag git locale."),
  "rollback_trigger": "./ci.sh rosso sul commit taggato",
  "rollback_procedure": "git tag -d baseline",
  "rollback_verification": "git tag -l baseline restituisce vuoto",
  "on_call": "lab-owner",
  "communications": [{"audience": "lab-owner", "owner": "lab-owner", "informed_at": datetime.now().astimezone().replace(microsecond=0).isoformat(), "reference": "report/comunicazioni.md (laboratorio: nessuno stakeholder reale)"}],
  "non_functional_tests": [
    {"area": a, "applicability": "excluded", "justification": why, "execution": None}
    for a, why in [("load", "Funzioni pure locali, nessun carico."), ("resilience", "Nessun servizio o dipendenza da far fallire."), ("security", "Nessun dato personale né input dalla rete.")]
  ],
})
for c in r["criteria"]:
    c["signal"] = "esito dei test del criterio in ./ci.sh sul commit taggato"
    c["threshold"] = "tutti i test del criterio verdi (exit 0)"
json.dump(r, open(p, "w"), indent=2, ensure_ascii=False); open(p, "a").write("\n")
PY
d review-release review-release $F
d decide-release decide $F --stage release --decision approved --reviewer lab-owner --role tech-lead --note "$note: release approvata" --human-confirmed
d status status $F
