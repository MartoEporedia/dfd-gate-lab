#!/bin/sh
# v2 livello 2: Codex CLI non interattivo su ogni workspace <codice>-2, sandbox workspace-write senza rete.
# Uso: run_codex.sh <codice>
code=$1
V2=$HOME/lavori/dfd-gate-lab/v2
W=$HOME/lavori/menu-cycle-ws/$code-2
OUT=$V2/report/log/L2/codex
PROMPT=$(cat "$V2/report/log/L2/prompt.md")
start=$(date +%s)
"$HOME/.local/bin/codex" exec --ephemeral --ignore-user-config -m gpt-6.1-sol -c model_reasoning_effort=medium \
  -s workspace-write -c sandbox_workspace_write.network_access=false -c approval_policy=never \
  -C "$W" --color never -o "$OUT/$code.final.md" "$PROMPT" > "$OUT/$code.transcript.txt" 2>&1
echo "exit=$? secondi=$(( $(date +%s) - start ))" > "$OUT/$code.exit.txt"
