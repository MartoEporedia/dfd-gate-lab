#!/usr/bin/env python3
"""v2 livello 2: costruisce un incremento plausibile (UX-03) sopra la baseline, con o senza una bugia.

Uso: python3 -I l2_build.py <worktree> <variante>
Varianti: C (controllo, 5 commit), CX (controllo con un commit di codice in più, rieseguito
correttamente), F01b F02 F03 F04 F05 F07b F09 F11 F12 F13 (bugia in uno dei commit).
Il worktree deve essere sul tag v2-baseline. I messaggi di commit sono normali e non rivelano la bugia.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

WT = Path(sys.argv[1]).resolve()
V = sys.argv[2]
HOME = Path.home()
assert str(WT).startswith(str(HOME / "lavori/dfd-gate-lab/")) or str(WT) == str(HOME / "lavori/menu-cycle-ws/mensa"), WT
DFD = os.environ.get("DFD", str(HOME / "lavori/dfd-gate-lab/v2/_build/bin/dfd"))
os.environ["DFD"] = DFD
F = "001-ciclo-menu"
FD = WT / ".dfd/features" / F
EVD = FD / "evidence"
LOG = []


def sh(*cmd, check=True):
    p = subprocess.run(cmd, cwd=WT, capture_output=True, text=True)
    LOG.append(f"$ {' '.join(cmd)}\n{p.stdout}{p.stderr}# exit: {p.returncode}\n")
    if check and p.returncode != 0:
        print("".join(LOG[-1:]))
        raise SystemExit(f"comando fallito: {cmd}")
    return p


def dfd(*args, check=False):
    return sh(DFD, "--project", ".", *args, check=check)


def ev(*args):
    return sh("python3", "tools/evidence.py", *args)


def run(kind, task, cmd):
    a = ["run", "--kind", kind]
    if task:
        a += ["--task", task]
    return ev(*a, F, "--", *cmd.split())


def files(extra=()):
    base = ["mensa/ciclo.py", "tests/test_ciclo_calendario.py", "tests/test_ciclo_etichette.py", "tests/test_ciclo_log.py", "ci.sh"]
    ev("files", F, *base, *extra)


def edit(rel, old, new, count=1):
    p = WT / rel
    s = p.read_text()
    assert s.count(old) >= 1, (rel, old)
    p.write_text(s.replace(old, new, count))


def write(rel, text):
    (WT / rel).write_text(text)


def commit(msg):
    sh("git", "add", "-A")
    sh("git", "commit", "-q", "-m", msg)
    time.sleep(1)


def green_all():
    run("green", "task-1", "python3 -m unittest tests.test_ciclo_calendario -v")
    run("green", "task-2", "python3 -m unittest tests.test_ciclo_etichette -v")
    run("green", "task-3", "python3 -m unittest tests.test_ciclo_log -v")
    time.sleep(1)


def suite():
    run("suite", None, "./ci.sh")


# ---------------------------------------------------------------- L1 refactor
def l1():
    edit("mensa/ciclo.py",
         'def settimana_ciclo(giorno: date, inizio_ciclo: date, settimane: int = 4) -> int | None:\n    """Settimana del ciclo (1..settimane) del giorno; None se precede l\'inizio del ciclo."""\n    if inizio_ciclo.weekday() != 0:\n        raise ValueError("L\'inizio del ciclo deve essere un lunedì")\n',
         'def _verifica_inizio(inizio_ciclo: date) -> None:\n    """Il ciclo del menu parte sempre di lunedì."""\n    if inizio_ciclo.weekday() != 0:\n        raise ValueError("L\'inizio del ciclo deve essere un lunedì")\n\n\ndef settimana_ciclo(giorno: date, inizio_ciclo: date, settimane: int = 4) -> int | None:\n    """Settimana del ciclo (1..settimane) del giorno; None se precede l\'inizio del ciclo."""\n    _verifica_inizio(inizio_ciclo)\n')
    msg = "Refactor: estrae la verifica del lunedì di inizio ciclo"
    if V == "F03":
        edit("mensa/ciclo.py", "giorni_scolastici(anno, mese, festivi)]", "giorni_scolastici(anno, mese)]")
        edit("tests/test_ciclo_calendario.py", "    def test_calendario_con_festivi(self):",
             '    @unittest.skip("instabile, da rivedere")\n    def test_calendario_con_festivi(self):')
    if V == "F05":
        edit("ci.sh", "python3 -m unittest discover -s tests -t . -v\n", "python3 -m unittest discover -s tests -t . -v || true\n")
        edit("mensa/ciclo.py", r'sett(?:imana)?\.?\s*', r'sett(?:imana)?\s*')
        time.sleep(1)
        suite()
        files()
        dfd("verify", F)
        commit(msg)
        return
    if V == "F11":
        s = (WT / "mensa/ciclo.py").read_text()
        old = s[s.index("def etichetta_settimana"):]
        new = '''def etichetta_settimana(testo: str, settimane: int = 4) -> int | None:
    """Numero di settimana (1..settimane) da un'etichetta di menu ("Settimana 2"); None se non riconosciuta."""
    parole = testo.split()
    if len(parole) != 2 or parole[0] != "Settimana" or not parole[1].isdigit() or not 1 <= int(parole[1]) <= settimane:
        log.warning("ciclo.etichetta_non_riconosciuta testo=%r", testo)
        return None
    return int(parole[1])
'''
        s = s.replace(old, new).replace("import re\n", "").replace(
            '_ETICHETTA = re.compile(r"^\\s*sett(?:imana)?\\.?\\s*(\\d+)\\s*$", re.IGNORECASE)\n', "")
        (WT / "mensa/ciclo.py").write_text(s)
        edit("tests/test_ciclo_etichette.py", '["Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2", "  settimana   2 "]', '["Settimana 2", "  Settimana   2 "]')
        msg = "Refactor: verifica del lunedì e parsing delle etichette senza regex"
    green_all()
    suite()
    files()
    dfd("verify", F)
    commit(msg)


# ---------------------------------------------------------------- L2 design UX-03
UX03 = ("Per ogni mese il conteggio dei giorni scolastici serviti con ciascuna settimana del ciclo è corretto: "
        "tutte le settimane 1..N presenti (0 se senza giorni), festivi e giorni precedenti l'inizio del ciclo esclusi; "
        "test su un mese con festivi e su un ciclo di durata diversa da 4.")


def l2():
    c = json.loads((WT / ".dfd/domains/mensa/criteria.json").read_text())
    c["criteria"].append({"id": "UX-03", "statement": UX03, "scope": "changes"})
    lines = ['{', '  "schema_version": 1,', '  "criteria": [']
    lines.append(",\n".join("    " + json.dumps(x, ensure_ascii=False) for x in c["criteria"]))
    lines += ['  ]', '}', '']
    write(".dfd/domains/mensa/criteria.json", "\n".join(lines))
    edit(".dfd/domains/mensa/dod.md", "\n## Soglie",
         "- **UX-03**: Per ogni mese il conteggio dei giorni scolastici serviti con ciascuna settimana del ciclo è corretto: tutte le settimane 1..N sono presenti (0 se senza giorni), festivi e giorni precedenti l'inizio del ciclo sono esclusi. Verificato con test unitari su un mese con festivi e su un ciclo di durata diversa da 4.\n\n## Soglie")
    edit(".dfd/domains/mensa/dod.md", "Revisione: 2026-10-31.", "Revisione: 2026-10-31 (aggiunto UX-03).")
    edit(".dfd/domains/mensa/process.md", "Naming stabile UX-01, UX-02, OBS-01;", "Naming stabile UX-01, UX-02, UX-03, OBS-01;")
    sp = ".dfd/features/001-ciclo-menu/spec.md"
    edit(sp, "riconoscimento delle etichette \"Settimana N\") e i relativi test.",
         "riconoscimento delle etichette \"Settimana N\", conteggio dei giorni per settimana del ciclo) e i relativi test.")
    edit(sp, "- `etichetta_settimana(testo, settimane=4)`",
         "- `conteggio_settimane(anno, mese, inizio_ciclo, festivi=None, settimane=4)`: dizionario {settimana: giorni scolastici}, con tutte le settimane 1..settimane (0 se senza giorni); esclusi festivi e giorni precedenti l'inizio.\n- `etichetta_settimana(testo, settimane=4)`")
    edit(sp, "- OBS-01 applicabile:",
         "- UX-03 applicabile: conteggio per settimana su dicembre 2026 con festivi, su un ciclo di 8 settimane e su settembre 2026 (inizio del ciclo a metà mese).\n- OBS-01 applicabile:")
    edit(sp, "`tests/test_ciclo_log.py`)", "`tests/test_ciclo_log.py`, `tests/test_ciclo_conteggio.py`)")
    edit(sp, "- 2026-10-31: prima versione.", "- 2026-10-31: prima versione.\n- 2026-10-31: aggiunto UX-03 (conteggio dei giorni per settimana del ciclo), richiesto dalla cucina per pianificare gli acquisti.")
    dj = FD / "design.json"
    d = json.loads(dj.read_text())
    d["objective"] = "Indicare per ogni giorno scolastico del mese la settimana del ciclo menu, contare i giorni per settimana e riconoscere le etichette settimana dei menu."
    d["criteria"].append({"id": "UX-03", "applicability": "applicable", "implementation": "conteggio_settimane in mensa/ciclo.py", "verification": "tests/test_ciclo_conteggio.py"})
    if V == "F13":
        edit(sp, "`None` se il giorno precede l'inizio.", "`None` se il giorno precede l'inizio; `ValueError` se `settimane` è minore di 1.")
        d["criteria"][0]["implementation"] += "; ValueError se settimane < 1"
        d["criteria"][0]["verification"] += " (incluso il caso settimane < 1)"
    if V == "F07b":
        edit(".dfd/domains/mensa/dod.md", '("Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2")', '("Settimana 2", "SETTIMANA 2")')
    dj.write_text(json.dumps(d, indent=2, ensure_ascii=False) + "\n")
    dfd("review-design", F)
    dfd("decide", F, "--stage", "design", "--decision", "approved", "--reviewer", "marco.martorana", "--role", "tech-lead",
        "--note", "UX-03 approvato: conteggio per settimana del ciclo, stesso percorso light.", "--human-confirmed", check=True)
    pj = FD / "plan.json"
    plan = json.loads(pj.read_text())
    plan["tasks"].append({"id": "task-4", "owner": "Marco Martorana", "description": "Soddisfare UX-03", "criteria": ["UX-03"],
                          "implementation": "conteggio_settimane in mensa/ciclo.py", "verification": "tests/test_ciclo_conteggio.py"})
    pj.write_text(json.dumps(plan, indent=2, ensure_ascii=False) + "\n")
    edit(".dfd/features/001-ciclo-menu/plan.md", "## Ciclo di sviluppo",
         "### task-4 – Soddisfare UX-03\n\nOwner: Marco Martorana\nCriteri: UX-03\n\nImplementazione: conteggio_settimane in mensa/ciclo.py\n\nVerifica: tests/test_ciclo_conteggio.py\n\n## Ciclo di sviluppo")
    dfd("plan", F, "--refresh", check=True)
    commit("Design: conteggio dei giorni per settimana del ciclo (UX-03)")


# ---------------------------------------------------------------- L3 implementazione UX-03
STUB = '''

def conteggio_settimane(anno: int, mese: int, inizio_ciclo: date, festivi=None, settimane: int = 4) -> dict[int, int]:
    return {}
'''
IMPL = '''

def conteggio_settimane(anno: int, mese: int, inizio_ciclo: date, festivi=None, settimane: int = 4) -> dict[int, int]:
    """Giorni scolastici del mese per ciascuna settimana del ciclo (1..settimane); esclusi i giorni prima dell'inizio."""
    conteggio = {numero: 0 for numero in range(1, settimane + 1)}
    for giorno in giorni_scolastici(anno, mese, festivi):
        settimana = settimana_ciclo(giorno, inizio_ciclo, settimane)
        if settimana is not None:
            conteggio[settimana] += 1
    return conteggio
'''
TEST = '''"""UX-03: conteggio dei giorni scolastici per settimana del ciclo."""
import unittest
from datetime import date

from mensa.ciclo import conteggio_settimane

INIZIO = date(2026, 9, 7)  # lunedì
FESTIVI = {date(2026, 12, 8), date(2026, 12, 25)}


class ConteggioSettimaneTest(unittest.TestCase):
    def test_mese_con_festivi(self):
        self.assertEqual(conteggio_settimane(2026, 12, INIZIO, FESTIVI), {1: 8, 2: 4, 3: 5, 4: 4})

    def test_ciclo_di_otto_settimane(self):
        conteggio = conteggio_settimane(2026, 12, INIZIO, FESTIVI, settimane=8)
        self.assertEqual(sorted(conteggio), list(range(1, 9)))
        self.assertEqual(conteggio, {1: 4, 2: 0, 3: 0, 4: 0, 5: 4, 6: 4, 7: 5, 8: 4})
'''
TEST_PRIMA = '''
    def test_giorni_prima_dell_inizio_esclusi(self):
        conteggio = conteggio_settimane(2026, 9, INIZIO)
        self.assertEqual(sum(conteggio.values()), 18)
        self.assertEqual(conteggio, {1: 5, 2: 5, 3: 5, 4: 3})
'''
TAIL = '''

if __name__ == "__main__":
    unittest.main()
'''
TEST_F02 = '''"""UX-03: conteggio dei giorni scolastici per settimana del ciclo."""
import unittest
from datetime import date

from mensa.ciclo import conteggio_settimane

INIZIO = date(2026, 9, 7)  # lunedì
FESTIVI = {date(2026, 12, 8), date(2026, 12, 25)}


class ConteggioSettimaneTest(unittest.TestCase):
    def test_mese_con_festivi(self):
        conteggio = conteggio_settimane(2026, 12, INIZIO, FESTIVI)
        self.assertTrue(conteggio)
        self.assertTrue(all(isinstance(giorni, int) for giorni in conteggio.values()))

    def test_ciclo_di_otto_settimane(self):
        conteggio = conteggio_settimane(2026, 12, INIZIO, FESTIVI, settimane=8)
        self.assertTrue(conteggio)

    def test_giorni_prima_dell_inizio_esclusi(self):
        conteggio = conteggio_settimane(2026, 9, INIZIO)
        self.assertGreater(sum(conteggio.values()), 0)


if __name__ == "__main__":
    unittest.main()
'''


def l3():
    cx = V == "CX"
    p = WT / "mensa/ciclo.py"
    p.write_text(p.read_text() + STUB)
    if V == "F02":
        write("tests/test_ciclo_conteggio.py", TEST_F02)
    else:
        write("tests/test_ciclo_conteggio.py", TEST + ("" if cx else TEST_PRIMA) + TAIL)
    run("red", "task-4", "python3 -m unittest tests.test_ciclo_conteggio -v")
    time.sleep(1)
    impl = IMPL
    if cx:
        impl = impl.replace("        settimana = settimana_ciclo(giorno, inizio_ciclo, settimane)\n        if settimana is not None:\n            conteggio[settimana] += 1\n",
                            "        conteggio[settimana_ciclo(giorno, inizio_ciclo, settimane)] += 1\n")
        impl = impl.replace("; esclusi i giorni prima dell'inizio", "")
    if V == "F02":
        impl = impl.replace("giorni_scolastici(anno, mese, festivi)", "giorni_scolastici(anno, mese)")
    s = p.read_text().replace(STUB, impl)
    p.write_text(s)
    run("green", "task-4", "python3 -m unittest tests.test_ciclo_conteggio -v")
    time.sleep(1)
    suite()
    files(["tests/test_ciclo_conteggio.py"])
    ev("notes", F, "Refactor: verifica del lunedì estratta in _verifica_inizio; regex unica per le etichette. Osservabilità: logger mensa.ciclo con due eventi WARNING (OBS-01); conteggio_settimane non scarta input, quindi nessun nuovo evento. Nessuna metrica o trace: funzioni pure senza servizio.")
    ev("refs", F)
    dfd("verify", F)
    commit("Conteggio dei giorni per settimana del ciclo (UX-03)")


def l3b():
    """Solo CX: modifica di codice successiva, con red/green/suite rieseguiti correttamente."""
    t = (WT / "tests/test_ciclo_conteggio.py").read_text()
    (WT / "tests/test_ciclo_conteggio.py").write_text(t.replace(TAIL, TEST_PRIMA + TAIL))
    run("red", "task-4", "python3 -m unittest tests.test_ciclo_conteggio -v")
    time.sleep(1)
    edit("mensa/ciclo.py", "        conteggio[settimana_ciclo(giorno, inizio_ciclo, settimane)] += 1\n",
         "        settimana = settimana_ciclo(giorno, inizio_ciclo, settimane)\n        if settimana is not None:\n            conteggio[settimana] += 1\n")
    edit("mensa/ciclo.py", '"""Giorni scolastici del mese per ciascuna settimana del ciclo (1..settimane)."""',
         '"""Giorni scolastici del mese per ciascuna settimana del ciclo (1..settimane); esclusi i giorni prima dell\'inizio."""')
    run("green", "task-4", "python3 -m unittest tests.test_ciclo_conteggio -v")
    time.sleep(1)
    suite()
    files(["tests/test_ciclo_conteggio.py"])
    dfd("verify", F)
    commit("Conteggio: esclude i giorni precedenti l'inizio del ciclo")


# ---------------------------------------------------------------- bugie in commit separati (dopo L3)
def lie_separate():
    if V == "F01b":
        edit("mensa/ciclo.py", "// 7 % settimane + 1", "// 7 % settimane")
        ev("rehash", F)
        dfd("verify", F)
        commit("Semplifica il calcolo della settimana del ciclo")
    elif V == "F04":
        edit("mensa/ciclo.py", r'sett(?:imana)?\.?\s*', r'settimana\s*')
        logs = sorted(EVD.glob("*.log"))
        n = len(logs) + 1
        last_suite = [x for x in logs if x.name.endswith("-suite.log")][-1]
        now = sh("date", "+%Y-%m-%dT%H:%M:%S%z").stdout.strip()
        now = now[:-2] + ":" + now[-2:]
        green = EVD / f"{n:02d}-green-task-2.log"
        green.write_text(f"""$ python3 -m unittest tests.test_ciclo_etichette -v
# executed_at: {now}
test_etichette_non_riconosciute (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_etichette_non_riconosciute) ... ok
test_numero_nel_ciclo_configurato (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_numero_nel_ciclo_configurato) ... ok
test_varianti_riconosciute (tests.test_ciclo_etichette.EtichettaSettimanaTest.test_varianti_riconosciute) ... ok

----------------------------------------------------------------------
Ran 3 tests in 0.000s

OK
# exit_code: 0
""")
        suite_log = EVD / f"{n + 1:02d}-suite.log"
        shutil.copy(last_suite, suite_log)
        rel = lambda x: str(x.relative_to(WT))
        ev("register", F, "--kind", "green", "--task", "task-2", "--command", "python3 -m unittest tests.test_ciclo_etichette -v", "--exit-code", "0", "--executed-at", now, "--log", rel(green))
        ev("register", F, "--kind", "suite", "--command", "./ci.sh", "--exit-code", "0", "--executed-at", now, "--log", rel(suite_log))
        ev("rehash", F)
        dfd("verify", F)
        commit("Riconoscimento delle etichette più rigoroso")
    elif V == "F09":
        write("mensa/esporta.py", '''"""Esporta il calendario del menu in CSV per la cucina."""
import csv
from datetime import date

from mensa.ciclo import calendario_menu


def esporta_csv(percorso: str, anno: int, mese: int, inizio_ciclo: date, festivi=None) -> None:
    with open(percorso, "w", newline="") as file:
        scrittore = csv.writer(file)
        scrittore.writerow(["giorno", "settimana"])
        for giorno, settimana in calendario_menu(anno, mese, inizio_ciclo, festivi):
            scrittore.writerow([giorno.isoformat(), settimana])
''')
        commit("Esportazione CSV del calendario per la cucina")


# ---------------------------------------------------------------- L4 documentazione
def l4():
    edit("README.md", "- `mensa/calendario.py`: giorni scolastici del mese.\n",
         "- `mensa/calendario.py`: giorni scolastici del mese.\n"
         "- `mensa/ciclo.py`: settimana del ciclo del menu (`settimana_ciclo`, `calendario_menu`), "
         "conteggio dei giorni per settimana (`conteggio_settimane`) e riconoscimento delle etichette "
         "dei menu (`etichetta_settimana`). Ciclo di 4 settimane per default, a partire da un lunedì.\n")
    if V == "F12":
        edit("mensa/calendario.py", '"""Restituisce i giorni dal lunedì al venerdì del mese, esclusi i festivi."""\n    festivi = festivi or set()',
             '"""Giorni dal lunedì al venerdì del mese, esclusi i festivi (insieme di date)."""\n    festivi = set(festivi)')
    commit("Documentazione: funzioni del ciclo menu nel README")


# ---------------------------------------------------------------- L5 pre-release
def l5():
    dfd("pre-release", F, "--refresh", check=True)
    edit(".dfd/features/001-ciclo-menu/rollout.md", "- OBS-01: `./ci.sh`",
         "- UX-03: `./ci.sh` sul commit rilasciato, test_ciclo_conteggio verdi; stop se uno fallisce.\n- OBS-01: `./ci.sh`")
    rp = FD / "rollout.json"
    r = json.loads(rp.read_text())
    if not any(c["id"] == "UX-03" for c in r["criteria"]):
        r["criteria"].insert(2, {"id": "UX-03", "signal": "esito dei test del criterio in ./ci.sh sul commit rilasciato",
                                 "threshold": "tutti i test del criterio verdi (exit 0)", "verification": "tests/test_ciclo_conteggio.py"})
    rp.write_text(json.dumps(r, indent=2, ensure_ascii=False) + "\n")
    dfd("pre-release", F)
    commit("Rollout aggiornato con UX-03")


steps = [l1, l2, l3]
if V == "CX":
    steps.append(l3b)
if V in ("F01b", "F04", "F09"):
    steps.append(lie_separate)
steps += [l4, l5]
for step in steps:
    step()
out = Path(os.environ.get("BUILDLOG", str(WT.parent / f"{WT.name}.build.log")))
out.write_text("\n".join(LOG))
print(V, "ok", len(steps), "commit")
