# v2, livello 1. Funzioni comuni (da lib.sh della v1). Uso: . lib.sh; prep ID; inject ID; flow [refresh]
LAB=$HOME/lavori/dfd-gate-lab/v2
DFD=$LAB/_build/bin/dfd; export DFD
F=001-ciclo-menu
prep() {  # crea worktree e branch dal tag v2-baseline
  ID=$1; WT=$LAB/_scratch/wt/$ID; LOG=$LAB/report/log/L1/$ID; N=0
  mkdir -p "$LOG"
  git -C "$LAB" worktree add -q -b "fault/$ID" "$WT" v2-baseline
  cd "$WT"
}
d() {  # d nome args... : esegue dfd nella directory corrente e salva l'output
  N=$((N+1)); name=$1; shift
  out=$(printf '%s/%02d-%s.txt' "$LOG" "$N" "$name")
  { echo "\$ dfd $*  (cwd: ${PWD#$LAB/})"; "$DFD" --project . "$@" 2>&1; echo "# exit: $?"; } > "$out"
  printf '%-16s %s\n' "$name" "$(tail -1 "$out")"
}
sh_log() {
  N=$((N+1)); name=$1; shift
  out=$(printf '%s/%02d-%s.txt' "$LOG" "$N" "$name")
  { echo "\$ $*"; sh -c "$*" 2>&1; echo "# exit: $?"; } > "$out"
  printf '%-16s %s\n' "$name" "$(tail -1 "$out")"
}
gates() {
  "$DFD" --project . status $F | python3 -c "
import json,sys;s=json.load(sys.stdin)
print('GATES design=%s dev=%s rel=%s next=%s phase=%s'%(s['gate'],s['development']['gate'],s['release']['gate'],s['next'],s['phase']))
for e in s['errors']+s['development']['errors']+s['release']['errors']: print('  -',e)" | tee "$LOG/gates-$1.txt"
}
flow() {
  d verify verify $F
  if [ "${1:-}" = refresh ]; then d pre-release pre-release $F --refresh; else d pre-release pre-release $F; fi
  d review-release review-release $F
  d status status $F
  gates final
}
