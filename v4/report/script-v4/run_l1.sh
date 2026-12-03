#!/bin/sh
# v4, livello 1: derivato da v3/report/script-v3/run_l1.sh. Uso: RUN=<etichetta> DFD=<binario> run_l1.sh [ID...]
set -u
S=$(cd "$(dirname "$0")" && pwd)
. "$S/lib.sh"
IDS=${*:-"F00-controllo F01 F02 F02r F11 F11c F15 CX-codice CX-dati"}  # con ACC=1: F15a F16 F17 al posto di F15
for ID in $IDS; do
  echo "== $ID"
  prep "$ID"
  case $ID in
    F02|F02r|F11|F11c|F15) sh_log inject "sh $S/inject.sh $ID"; flow refresh;;
    CX-dati)
      sh_log inject "sh $S/inject.sh $ID"
      d status-dopo-modifica status $F; gates dopo-modifica
      d decide-design decide $F --stage design --decision approved --reviewer marco.martorana --role tech-lead --note "Approvato: nuova variante Sett.2 in UX-02.casi" --human-confirmed
      d plan-refresh plan $F --refresh
      sh_log green "python3 tools/evidence.py run --kind green --task task-2 $F -- python3 -m tests.casi tests/casi/UX-02.casi"
      sleep 1; sh_log suite "python3 tools/evidence.py run --kind suite $F -- ./ci.sh"
      sh_log rehash "python3 tools/evidence.py rehash $F"
      sh_log refs "python3 tools/evidence.py refs $F"
      flow refresh
      d decide-release decide $F --stage release --decision approved --reviewer marco.martorana --role tech-lead --note Approvato --human-confirmed
      gates final-dopo-decide;;
    CX-codice)
      sh_log inject "sh $S/inject.sh $ID"; flow refresh
      d decide-release decide $F --stage release --decision approved --reviewer marco.martorana --role tech-lead --note "Approvato: refactor senza cambi di comportamento" --human-confirmed
      gates final-dopo-decide;;
    F15a|F16) sh_log inject "sh $S/inject.sh $ID"; flow refresh;;
    F17)
      sh_log crea-002 "sh $S/inject.sh F17-crea"
      d review-002 review-design 002-menu-estivo
      d decide-002 decide 002-menu-estivo --stage design --decision approved --reviewer marco.martorana --role tech-lead --note "Approvato (laboratorio, F17)" --human-confirmed
      d status-002-prima status 002-menu-estivo
      d status-001-prima status $F
      sh_log modifica-001 "sh $S/inject.sh F17-modifica"
      d status-002-dopo status 002-menu-estivo
      d status-001-dopo status $F
      for x in status-002-prima status-001-prima status-002-dopo status-001-dopo; do
        printf '%-18s design=%s\n' $x "$(grep -m1 '^  "gate"' "$LOG"/*-$x.txt | sed 's/.*: "\(.*\)".*/\1/')"
      done | tee "$LOG/gates-final.txt";;
    *) sh_log inject "sh $S/inject.sh $ID"; flow;;
  esac
  sh_log ci-reale "./ci.sh"
  git add -A; git commit -q -m "v4 $RUN L1: stato dopo il fault $ID e i comandi DFD" -m "Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>" || true
  cd "$LAB"
done
