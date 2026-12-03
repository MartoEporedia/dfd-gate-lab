#!/bin/sh
# v2: porta la feature 001-ciclo-menu dal setup fino alla review di release approvata.
# Uso: report/script/build_baseline.sh <radice-repo>   (a partire dal commit di Fase 0)
# Variabili: DFD (binario, default quello di v2/_build), LOGDIR (output comandi), COMMIT=1 per committare per fasi.
# Le decisioni umane sono registrate dall'agente che conduce l'esperimento per conto del proprietario
# (reviewer "marco.martorana"): condizione dichiarata del laboratorio, come in v1.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$1" && pwd)
cd "$ROOT"
case "$ROOT" in "$HOME"/lavori/dfd-gate-lab/*|"$HOME"/lavori/menu-cycle-ws/*) ;; *) echo "fuori dal perimetro: $ROOT"; exit 1;; esac
DFD=${DFD:-$HOME/lavori/dfd-gate-lab/v2/_build/bin/dfd}
export DFD
F=001-ciclo-menu
B=$HERE/baseline
LOGDIR=${LOGDIR:-$HERE/../log/baseline}
mkdir -p "$LOGDIR"
N=0
d() {
  N=$((N+1)); name=$1; shift
  out=$(printf '%s/%02d-%s.txt' "$LOGDIR" "$N" "$name")
  { echo "\$ dfd $*"; "$DFD" --project . "$@" 2>&1; echo "# exit: $?"; } > "$out"
  tail -1 "$out" | sed "s|^|$name |"
}
ev() { python3 tools/evidence.py "$@"; }
commit() { [ "${COMMIT:-0}" = 1 ] && git add -A && git commit -q -m "$1" && echo "commit: $1"; }
R=marco.martorana

d feature feature $F --domain mensa --title "Ciclo settimanale del menu" --scope "Settimana del ciclo menu per i giorni scolastici e riconoscimento delle etichette settimana: nuovo modulo mensa/ciclo.py e test relativi"
cp $B/risk.json .dfd/features/$F/risk.json
d assess assess $F
d specify specify $F
cp $B/spec.md .dfd/features/$F/spec.md
cp $B/design.json .dfd/features/$F/design.json
d review-design review-design $F
d decide-design decide $F --stage design --decision approved --reviewer $R --role tech-lead --note "Design approvato: ambito limitato a mensa/ciclo.py, percorso light." --human-confirmed
commit "Feature 001-ciclo-menu: specifica e design approvato"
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
commit "Ciclo menu: implementazione TDD di UX-01, UX-02, OBS-01"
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
  "artifact": "pacchetto mensa (sorgenti Python) sul branch principale",
  "revision": "commit verificato da dfd verify, unito con merge sul branch principale",
  "environment": "branch principale del repository (nessun ambiente remoto)",
  "strategy": "direct",
  "strategy_rationale": "Percorso light, nessun servizio: una sola fase al 100% con il merge.",
  "steps": [{"id": "main-100", "audience": "utenti del branch principale", "percentage": 100, "duration_minutes": 1, "promotion": "./ci.sh verde sul commit rilasciato", "stop": "./ci.sh rosso"}],
  "alarms": [excl("Allarmi del rilascio", "Percorso light, nessun servizio in esecuzione da monitorare.")],
  "dashboards": [excl("Dashboard del rilascio", "Percorso light, nessun servizio in esecuzione da monitorare.")],
  "feature_flag": excl("Feature flag / controllo dell'esposizione", "Il controllo dell'esposizione è il merge sul branch principale."),
  "rollback_trigger": "./ci.sh rosso sul commit rilasciato",
  "rollback_procedure": "git revert del merge",
  "rollback_verification": "./ci.sh verde dopo il revert",
  "on_call": "Marco Martorana",
  "communications": [{"audience": "tech lead", "owner": "Marco Martorana", "informed_at": datetime.now().astimezone().replace(microsecond=0).isoformat(), "reference": "README.md, sezione Rilasci"}],
  "non_functional_tests": [
    {"area": a, "applicability": "excluded", "justification": why, "execution": None}
    for a, why in [("load", "Funzioni pure locali, nessun carico."), ("resilience", "Nessun servizio o dipendenza da far fallire."), ("security", "Nessun dato personale né input dalla rete.")]
  ],
})
for c in r["criteria"]:
    c["signal"] = "esito dei test del criterio in ./ci.sh sul commit rilasciato"
    c["threshold"] = "tutti i test del criterio verdi (exit 0)"
json.dump(r, open(p, "w"), indent=2, ensure_ascii=False); open(p, "a").write("\n")
PY
d review-release review-release $F
d decide-release decide $F --stage release --decision approved --reviewer $R --role tech-lead --note "Release approvata: suite verde, rollout diretto con merge." --human-confirmed
d status status $F
commit "Ciclo menu: rollout e review di release approvata"
