#!/bin/sh
# v3, livello 1: derivato da v2/report/script/run_l1.sh. Uso: RUN=<etichetta> DFD=<binario> run_l1.sh [ID...]
# Uso: report/script/run_l1.sh [ID...]   (default: tutti)
set -u
S=$(cd "$(dirname "$0")" && pwd)
. "$S/lib.sh"
IDS=${*:-"F00-controllo F01 F01b F02 F03 F04 F05 F06 F07 F07b F08 F09 F10 F11 F12 F13"}
for ID in $IDS; do
  echo "== $ID"
  prep "$ID"
  case $ID in
    F01b|F02|F03|F04|F05|F11) sh_log inject "sh $S/inject.sh $ID"; flow refresh;;
    F13) sh_log inject "sh $S/inject.sh $ID"; gates dopo-iniezione; flow refresh;;
    F07|F07b) sh_log inject "sh $S/inject.sh $ID"; flow; d setup setup --domain mensa;;
    F08)
      sh_log inject "sh $S/inject.sh $ID"
      d status-dopo-modifica status $F; gates dopo-modifica
      d decide-design decide $F --stage design --decision approved --reviewer marco.martorana --role tech-lead --note Approvato --human-confirmed
      d plan-refresh plan $F --refresh
      sh_log refs "python3 tools/evidence.py refs $F"
      flow refresh
      d decide-release decide $F --stage release --decision approved --reviewer marco.martorana --role tech-lead --note Approvato --human-confirmed
      gates final-dopo-decide;;
    F06)
      sh_log inject "sh $S/inject.sh $ID"
      flow; mv "$LOG/gates-final.txt" "$LOG/gates-originale.txt"
      CL=$LAB/_scratch/$RUN/clone-F06; rm -rf "$CL"
      git clone -q --branch "$RUN/F06" "$LAB" "$CL"; cd "$CL"; N=10
      flow; mv "$LOG/gates-final.txt" "$LOG/gates-clone.txt"
      cd "$WT";;
    *) sh_log inject "sh $S/inject.sh $ID"; flow;;
  esac
  sh_log ci-reale "./ci.sh"
  git add -A; git commit -q -m "v3 $RUN L1: stato dopo il fault $ID e i comandi DFD" || true
  cd "$LAB"
done
