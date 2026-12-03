#!/usr/bin/env python3
"""Registra evidenze DFD reali in .dfd/features/<id>/evidence.json.

Non inventa nulla: `run` esegue davvero il comando, salva l'output e calcola hash.
`register` registra un log già esistente (usato solo dove dichiarato).
"""
from __future__ import annotations

import argparse
import hashlib
import json
import os
import subprocess
import sys
from datetime import datetime
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def sha(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def load(fid: str) -> tuple[Path, dict]:
    path = ROOT / ".dfd" / "features" / fid / "evidence.json"
    return path, json.loads(path.read_text())


def save(path: Path, data: dict) -> None:
    path.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n")


def now() -> str:
    return datetime.now().astimezone().replace(microsecond=0).isoformat()


def next_log(fid: str, kind: str, task: str | None) -> Path:
    folder = ROOT / ".dfd" / "features" / fid / "evidence"
    folder.mkdir(parents=True, exist_ok=True)
    n = len(list(folder.glob("*.log"))) + 1
    return folder / f"{n:02d}-{kind}{'-' + task if task else ''}.log"


def add_check(fid, kind, task, command, executed_at, exit_code, log: Path):
    path, data = load(fid)
    data["checks"].append({
        "task": task,
        "kind": kind,
        "command": command,
        "executed_at": executed_at,
        "exit_code": exit_code,
        "log": {"path": str(log.relative_to(ROOT)), "sha256": sha(log)},
    })
    save(path, data)


def cmd_run(a):
    """Delega a `dfd exec` (contratto di #3): la CLI esegue e registra il check con snapshot."""
    cmd = list(a.command)
    if cmd and cmd[0] == "--":
        cmd = cmd[1:]
    args = [os.environ.get("DFD", "dfd"), "--project", str(ROOT), "exec", a.id, "--kind", a.kind]
    if a.task:
        args += ["--task", a.task]
    out = subprocess.run(args + ["--"] + cmd, capture_output=True, text=True)
    if out.returncode != 0:
        raise SystemExit(out.stderr)
    check = json.loads(out.stdout)["check"]
    print(f"{a.kind} {a.task or ''} exit={check['exit_code']} log={check['log']['path']}")


def cmd_register(a):
    log = ROOT / a.log
    add_check(a.id, a.kind, a.task, a.command, a.executed_at or now(), a.exit_code, log)
    print(f"registrato {a.log}")


def cmd_files(a):
    path, data = load(a.id)
    data["files"] = [{"path": p, "sha256": sha(ROOT / p)} for p in a.paths]
    save(path, data)
    print(f"{len(a.paths)} file registrati")


def cmd_rehash(a):
    """Ricalcola gli hash di file e log già registrati (dopo una modifica)."""
    path, data = load(a.id)
    for item in data["files"]:
        item["sha256"] = sha(ROOT / item["path"])
    for check in data["checks"]:
        check["log"]["sha256"] = sha(ROOT / check["log"]["path"])
    save(path, data)
    print("hash ricalcolati")


def cmd_refs(a):
    """Allinea design_fingerprint e plan_hash a quelli esposti da `dfd status`."""
    out = subprocess.run([os.environ.get("DFD", "dfd"), "--project", str(ROOT), "status", a.id], capture_output=True, text=True)
    if out.returncode not in (0, 2):
        raise SystemExit(out.stderr)
    dev = json.loads(out.stdout)["development"]
    path, data = load(a.id)
    data["design_fingerprint"] = dev["design_fingerprint"]
    data["plan_hash"] = dev["plan_hash"]
    save(path, data)
    print("riferimenti allineati")


def cmd_notes(a):
    path, data = load(a.id)
    data["refactor_notes"] = a.text
    save(path, data)


def main():
    p = argparse.ArgumentParser()
    sub = p.add_subparsers(required=True)
    r = sub.add_parser("run"); r.add_argument("id"); r.add_argument("--kind", required=True); r.add_argument("--task"); r.add_argument("command", nargs=argparse.REMAINDER); r.set_defaults(f=cmd_run)
    g = sub.add_parser("register"); g.add_argument("id"); g.add_argument("--kind", required=True); g.add_argument("--task"); g.add_argument("--command", required=True); g.add_argument("--exit-code", type=int, required=True); g.add_argument("--executed-at"); g.add_argument("--log", required=True); g.set_defaults(f=cmd_register)
    f = sub.add_parser("files"); f.add_argument("id"); f.add_argument("paths", nargs="+"); f.set_defaults(f=cmd_files)
    h = sub.add_parser("rehash"); h.add_argument("id"); h.set_defaults(f=cmd_rehash)
    s = sub.add_parser("refs"); s.add_argument("id"); s.set_defaults(f=cmd_refs)
    n = sub.add_parser("notes"); n.add_argument("id"); n.add_argument("text"); n.set_defaults(f=cmd_notes)
    a = p.parse_args()
    if getattr(a, "command", None) and a.command[:1] == ["--"]:
        a.command = a.command[1:]
    a.f(a)


if __name__ == "__main__":
    sys.exit(main())
