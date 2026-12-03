# v4 (test come dati), livello 1. Derivato da v3/report/script-v3/lib.sh. Uso: RUN=<etichetta> DFD=<binario> . lib.sh; prep ID; ...
# Differenze dalla v3: LAB=v4, baseline v4-baseline; dalla v2: branch e worktree per esecuzione ($RUN), log in report/log-v4/$RUN,
# gates registra anche exit code di status, effective_phase e blocking (se presenti).
LAB=$HOME/lavori/dfd-gate-lab/v4
: "${RUN:?impostare RUN}"; : "${DFD:?impostare DFD}"; export DFD RUN
F=001-ciclo-menu
prep() {  # crea worktree e branch dal tag v4-baseline
  ID=$1; WT=$LAB/_scratch/$RUN/wt/$ID; LOG=$LAB/report/log-v4/$RUN/L1/$ID; N=0
  mkdir -p "$LOG"
  git -C "$LAB" worktree add -q -b "$RUN/$ID" "$WT" "${BASE:-v4-baseline}"
  cd "$WT"
  if [ "${COMPAT_STATUS_EXIT:-0}" = 1 ]; then
    # Adattamento dello strumento del lab al contratto di #7: `status` esce 2 con un gate bloccato.
    python3 - <<'PY'
p="tools/evidence.py"; s=open(p).read()
old='"status", a.id], capture_output=True, text=True, check=True)'
assert old in s
s=s.replace(old,'"status", a.id], capture_output=True, text=True)\n    if out.returncode not in (0, 2):\n        raise SystemExit(out.stderr)')
open(p,"w").write(s)
PY
    git commit -q -am "v3: evidence.py refs accetta exit 2 di status (contratto #7)"
  fi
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
  "$DFD" --project . status $F > "$LOG/.status.json" 2>&1; code=$?
  python3 -c "
import json,sys;s=json.load(open(sys.argv[1]))
print('GATES design=%s dev=%s rel=%s next=%s phase=%s effective_phase=%s blocking=%s status_exit=%s'%(s['gate'],s['development']['gate'],s['release']['gate'],s['next'],s['phase'],s.get('effective_phase','-'),s.get('blocking','-'),sys.argv[2]))
for e in s['errors']+s['development']['errors']+s['release']['errors']: print('  -',e)
for w in s['development'].get('warnings',[]): print('  warning:',w)
for name,c in (('design',s.get('changes','-')),('release',s['release'].get('changes','-'))):
  if c!='-': print('  changes %s: %s'%(name,json.dumps(c,ensure_ascii=False)))" "$LOG/.status.json" "$code" | tee "$LOG/gates-$1.txt"
  rm -f "$LOG/.status.json"
}
flow() {
  d verify verify $F
  if [ "${1:-}" = refresh ]; then d pre-release pre-release $F --refresh; else d pre-release pre-release $F; fi
  d review-release review-release $F
  d status status $F
  gates final
}
