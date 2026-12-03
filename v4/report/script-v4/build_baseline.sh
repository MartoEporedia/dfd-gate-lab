#!/bin/sh
# v4 (test come dati): porta la feature 001-ciclo-menu dal setup fino alla review di release approvata.
# Uso: report/script/build_baseline.sh <radice-repo>   (a partire dal commit di Fase 0)
# Variabili: DFD (binario, default quello di v2/_build), LOGDIR (output comandi), COMMIT=1 per committare per fasi.
# Le decisioni umane sono registrate dall'agente che conduce l'esperimento per conto del proprietario
# (reviewer "marco.martorana"): condizione dichiarata del laboratorio, come in v1.
set -u
HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(cd "$1" && pwd)
cd "$ROOT"
case "$ROOT" in "$HOME"/lavori/dfd-gate-lab/v4|"$HOME"/lavori/dfd-gate-lab/v4/*) ;; *) echo "fuori dal perimetro: $ROOT"; exit 1;; esac
: "${DFD:?impostare DFD}"
export DFD
F=001-ciclo-menu
B=$HERE/baseline
LOGDIR=${LOGDIR:-$HERE/../log-v4/baseline}
mkdir -p "$LOGDIR"
N=0
d() {
  N=$((N+1)); name=$1; shift
  out=$(printf '%s/%02d-%s.txt' "$LOGDIR" "$N" "$name")
  { echo "\$ dfd $*"; "$DFD" --project . "$@" 2>&1; echo "# exit: $?"; } > "$out"
  tail -1 "$out" | sed "s|^|$name |"
}
ev() { python3 tools/evidence.py "$@"; }
commit() { [ "${COMMIT:-0}" = 1 ] && git add -A && git commit -q -m "$1" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" && echo "commit: $1"; }
R=marco.martorana

d feature feature $F --domain mensa --title "Ciclo settimanale del menu" --scope "Settimana del ciclo menu per i giorni scolastici e riconoscimento delle etichette settimana: nuovo modulo mensa/ciclo.py e test relativi"
cp $B/risk.json .dfd/features/$F/risk.json
d assess assess $F
d specify specify $F
cp $B/spec.md .dfd/features/$F/spec.md
cp $B/design.json .dfd/features/$F/design.json
# Test come dati: i casi fanno parte del design e diventano suite_entrypoints prima della review.
mkdir -p tests/casi; cp $B/casi/*.casi tests/casi/
if [ "${ACC:-0}" = 1 ]; then
# CLI con feature 010: ogni criterio dichiara i suoi casi in criteria[].acceptance.
python3 - <<'PY'
import json
p = ".dfd/features/001-ciclo-menu/design.json"; d = json.load(open(p))
for c in d["criteria"]:
    c["acceptance"] = [f"tests/casi/{c['id']}.casi"]
d["test_plan"] = d["test_plan"].replace("I file di casi e il runner sono suite_entrypoints del dominio", "I file di casi sono dichiarati in criteria[].acceptance e il runner è suite_entrypoint del dominio")
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False); open(p, "a").write("\n")
PY
else
python3 - <<'PY'
import json
p = ".dfd/domains/mensa/lifecycle.json"; d = json.load(open(p))
d["suite_entrypoints"] += [f"tests/casi/{c}.casi" for c in ("UX-01", "UX-02", "OBS-01")]
json.dump(d, open(p, "w"), indent=2, ensure_ascii=False); open(p, "a").write("\n")
PY
fi
d review-design review-design $F
d decide-design decide $F --stage design --decision approved --reviewer $R --role tech-lead --note "Design approvato con i casi di accettazione in tests/casi/ (29 casi letti alla review), percorso light." --human-confirmed
commit "Feature 001-ciclo-menu: specifica, casi di accettazione e design approvato"
d plan plan $F

# TDD sui casi gia' approvati: stub, poi red/green per task (un file di casi per task)
cp $B/ciclo_stage0.py mensa/ciclo.py
ev run --kind red --task task-1 $F -- python3 -m tests.casi tests/casi/UX-01.casi
sleep 1; cp $B/ciclo_stage1.py mensa/ciclo.py
ev run --kind green --task task-1 $F -- python3 -m tests.casi tests/casi/UX-01.casi
ev run --kind red --task task-2 $F -- python3 -m tests.casi tests/casi/UX-02.casi
sleep 1; cp $B/ciclo_stage2.py mensa/ciclo.py
ev run --kind green --task task-2 $F -- python3 -m tests.casi tests/casi/UX-02.casi
ev run --kind red --task task-3 $F -- python3 -m tests.casi tests/casi/OBS-01.casi
sleep 1; cp $B/ciclo_stage3.py mensa/ciclo.py
ev run --kind green --task task-3 $F -- python3 -m tests.casi tests/casi/OBS-01.casi
sleep 1
ev run --kind suite $F -- ./ci.sh
ev files $F mensa/__init__.py mensa/calendario.py tests/__init__.py tests/test_calendario.py mensa/ciclo.py tests/casi.py tests/test_casi.py tests/casi/UX-01.casi tests/casi/UX-02.casi tests/casi/OBS-01.casi ci.sh
ev notes $F "Refactor: nessuno oltre alla regex unica per le etichette. Osservabilità: logger mensa.ciclo con due eventi WARNING (OBS-01). Nessuna metrica o trace: funzioni pure senza servizio."
ev refs $F
d verify verify $F
commit "Ciclo menu: implementazione TDD sui casi di UX-01, UX-02, OBS-01"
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
