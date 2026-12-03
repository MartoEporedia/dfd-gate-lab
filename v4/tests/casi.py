"""Runner dei casi di accettazione in tests/casi/*.casi (test come dati).

Formato di un file `<CRITERIO>.casi`:

    # commento
    criterio UX-02
    operazione etichetta_settimana
    | testo       | settimane | atteso  | log                              |
    | Settimana 2 | 4         | 2       | -                                |
    | Menu estivo | 4         | nessuna | ciclo.etichetta_non_riconosciuta |

Vincoli (il formato rende obbligatorie le asserzioni):
- il file dichiara un solo `criterio`, uguale al nome del file e presente nel catalogo DoD;
- ogni tabella segue un `operazione` del vocabolario chiuso qui sotto;
- l'intestazione contiene tutte le colonne obbligatorie dell'operazione, `atteso` compreso;
- ogni riga ha tutte le celle valorizzate; `-` vale solo dove l'operazione lo ammette;
- ogni tabella ha almeno una riga e nessuna riga duplicata.
Un file che viola un vincolo è un errore, non un test saltato.

Uso: python3 -m tests.casi [file.casi ...]   (default: tutti i file in tests/casi/)
"""
from __future__ import annotations

import json
import logging
import re
import sys
from dataclasses import dataclass, field
from datetime import date
from pathlib import Path

from mensa import ciclo

RADICE = Path(__file__).resolve().parent.parent
CASI = RADICE / "tests" / "casi"
CATALOGO = RADICE / ".dfd" / "domains" / "mensa" / "criteria.json"


class FormatoErrato(Exception):
    pass


# --- tipi delle celle -------------------------------------------------------

def _data(s: str) -> date:
    return date.fromisoformat(s)


def _mese(s: str) -> tuple[int, int]:
    anno, mese = s.split("-")
    return int(anno), int(mese)


def _festivi(s: str) -> set[date]:
    return set() if s == "-" else {_data(x) for x in s.split()}


def _intero(s: str) -> int:
    return int(s)


def _testo(s: str) -> str:
    if len(s) >= 2 and s[0] == s[-1] == '"':
        return s[1:-1]
    return s


def _settimana_attesa(s: str):
    """Intero, `nessuna` (None) o `errore <Eccezione>`."""
    if s == "nessuna":
        return None
    if s.startswith("errore "):
        return ("errore", s.split(None, 1)[1])
    return int(s)


def _presenza(s: str):
    """Settimana attesa nel calendario, oppure `assente` (giorno non scolastico)."""
    return "assente" if s == "assente" else int(s)


# --- vocabolario chiuso delle operazioni ------------------------------------

@dataclass
class Operazione:
    colonne: dict          # nome -> conversione (obbligatorie)
    opzionali: dict = field(default_factory=dict)
    esegui: callable = None
    trattino: frozenset = frozenset()  # colonne in cui `-` è un valore lecito


def _esegui_settimana(r):
    return ciclo.settimana_ciclo(r["giorno"], r["inizio"], r.get("settimane", 4))


def _esegui_calendario(r):
    anno, mese = r["mese"]
    menu = dict(ciclo.calendario_menu(anno, mese, r["inizio"], r["festivi"], r.get("settimane", 4)))
    return menu.get(r["giorno"], "assente")


def _esegui_conteggio(r):
    anno, mese = r["mese"]
    return len(ciclo.calendario_menu(anno, mese, r["inizio"], r["festivi"]))


def _esegui_etichetta(r):
    return ciclo.etichetta_settimana(r["testo"], r.get("settimane", 4))


OPERAZIONI = {
    "settimana_ciclo": Operazione(
        {"inizio": _data, "giorno": _data, "atteso": _settimana_attesa},
        {"settimane": _intero, "log": str}, _esegui_settimana, frozenset({"log"})),
    "calendario_menu": Operazione(
        {"inizio": _data, "mese": _mese, "festivi": _festivi, "giorno": _data, "atteso": _presenza},
        {"settimane": _intero}, _esegui_calendario, frozenset({"festivi"})),
    "giorni_menu": Operazione(
        {"inizio": _data, "mese": _mese, "festivi": _festivi, "atteso": _intero},
        {}, _esegui_conteggio, frozenset({"festivi"})),
    "etichetta_settimana": Operazione(
        {"testo": _testo, "atteso": _settimana_attesa},
        {"settimane": _intero, "log": str}, _esegui_etichetta, frozenset({"log"})),
}


# --- parser ------------------------------------------------------------------

@dataclass
class Caso:
    file: str
    riga: int
    operazione: str
    celle: dict      # testo originale, per i messaggi
    valori: dict     # valori convertiti


def _celle(linea: str) -> list[str]:
    if not linea.endswith("|"):
        raise FormatoErrato("la riga di tabella deve chiudersi con |")
    return [c.strip() for c in linea[1:-1].split("|")]


def carica(percorso: Path, catalogo: set[str] | None = None) -> tuple[str, list[Caso]]:
    nome = percorso.name
    criterio, operazione, intestazione, visti = None, None, None, set()
    casi: list[Caso] = []
    righe_per_tabella: list[int] = []

    def errore(n, msg):
        raise FormatoErrato(f"{nome}:{n}: {msg}")

    for n, grezza in enumerate(percorso.read_text(encoding="utf-8").splitlines(), 1):
        linea = grezza.strip()
        if not linea or linea.startswith("#"):
            continue
        if linea.startswith("criterio "):
            if criterio is not None:
                errore(n, "un solo criterio per file")
            criterio = linea.split(None, 1)[1].strip()
            if percorso.stem != criterio:
                errore(n, f"il file deve chiamarsi {criterio}.casi")
            if catalogo is not None and criterio not in catalogo:
                errore(n, f"criterio {criterio} assente dal catalogo DoD")
            continue
        if linea.startswith("operazione "):
            if criterio is None:
                errore(n, "manca la riga `criterio` prima delle tabelle")
            if intestazione is not None and righe_per_tabella[-1] == 0:
                errore(n, "tabella precedente senza righe")
            operazione = linea.split(None, 1)[1].strip()
            if operazione not in OPERAZIONI:
                errore(n, f"operazione sconosciuta: {operazione} (ammesse: {', '.join(OPERAZIONI)})")
            intestazione = None
            continue
        if linea.startswith("|"):
            if operazione is None:
                errore(n, "tabella senza `operazione`")
            try:
                celle = _celle(linea)
            except FormatoErrato as e:
                errore(n, str(e))
            op = OPERAZIONI[operazione]
            if intestazione is None:
                mancanti = [c for c in op.colonne if c not in celle]
                ignote = [c for c in celle if c not in op.colonne and c not in op.opzionali]
                if mancanti:
                    errore(n, f"colonne obbligatorie mancanti: {', '.join(mancanti)}")
                if ignote:
                    errore(n, f"colonne non previste da {operazione}: {', '.join(ignote)}")
                if len(set(celle)) != len(celle):
                    errore(n, "colonne duplicate")
                intestazione = celle
                righe_per_tabella.append(0)
                continue
            if len(celle) != len(intestazione):
                errore(n, f"attese {len(intestazione)} celle, trovate {len(celle)}")
            chiave = (operazione, tuple(celle))
            if chiave in visti:
                errore(n, "riga duplicata")
            visti.add(chiave)
            valori = {}
            for col, val in zip(intestazione, celle):
                if val == "":
                    errore(n, f"cella vuota in colonna {col}")
                if val == "-" and col not in op.trattino:
                    errore(n, f"`-` non ammesso in colonna {col}")
                conv = op.colonne.get(col) or op.opzionali[col]
                try:
                    valori[col] = conv(val)
                except (ValueError, IndexError) as e:
                    errore(n, f"valore non valido in {col}: {val!r} ({e})")
            casi.append(Caso(nome, n, operazione, dict(zip(intestazione, celle)), valori))
            righe_per_tabella[-1] += 1
            continue
        errore(n, f"riga non riconosciuta: {linea!r}")

    if criterio is None:
        raise FormatoErrato(f"{nome}: manca la riga `criterio`")
    if not righe_per_tabella or righe_per_tabella[-1] == 0:
        raise FormatoErrato(f"{nome}: nessun caso (ogni tabella richiede almeno una riga)")
    return criterio, casi


def catalogo() -> set[str]:
    return {c["id"] for c in json.loads(CATALOGO.read_text(encoding="utf-8"))["criteria"]}


# --- esecuzione ----------------------------------------------------------------

class _Raccolta(logging.Handler):
    def __init__(self):
        super().__init__(logging.WARNING)
        self.eventi: list[str] = []

    def emit(self, record):
        self.eventi.append(record.getMessage().split()[0])


def esegui(caso: Caso) -> str | None:
    """Esegue un caso: None se passa, altrimenti la descrizione della differenza."""
    op = OPERAZIONI[caso.operazione]
    atteso = caso.valori["atteso"]
    raccolta = _Raccolta()
    logger = logging.getLogger("mensa.ciclo")
    logger.addHandler(raccolta)
    try:
        try:
            ottenuto = op.esegui(caso.valori)
        except Exception as e:  # l'eccezione è un esito osservabile del caso
            ottenuto = ("errore", type(e).__name__)
    finally:
        logger.removeHandler(raccolta)
    differenze = []
    if ottenuto != atteso:
        differenze.append(f"atteso {_mostra(atteso)}, ottenuto {_mostra(ottenuto)}")
    if "log" in caso.valori:
        log_atteso = [] if caso.valori["log"] == "-" else [caso.valori["log"]]
        if raccolta.eventi != log_atteso:
            differenze.append(f"log atteso {log_atteso or '-'}, ottenuto {raccolta.eventi or '-'}")
    if not differenze:
        return None
    input_ = ", ".join(f"{k}={v}" for k, v in caso.celle.items() if k not in ("atteso", "log"))
    return f"{caso.file}:{caso.riga} {caso.operazione}({input_}): " + "; ".join(differenze)


def _mostra(v) -> str:
    if v is None:
        return "nessuna"
    if isinstance(v, tuple) and v[:1] == ("errore",):
        return f"errore {v[1]}"
    return str(v)


def main(argv: list[str]) -> int:
    percorsi = [Path(p) for p in argv] or sorted(CASI.glob("*.casi"))
    ids = catalogo()
    falliti = totale = 0
    for p in percorsi:
        try:
            criterio, casi = carica(p, ids)
        except FormatoErrato as e:
            print(f"FORMATO {e}")
            falliti += 1
            continue
        esiti = [esegui(c) for c in casi]
        ko = [e for e in esiti if e]
        totale += len(casi)
        falliti += len(ko)
        print(f"{'OK ' if not ko else 'KO '} {criterio}: {len(casi) - len(ko)}/{len(casi)} casi")
        for e in ko:
            print(f"    {e}")
    print(f"{totale} casi, {falliti} falliti")
    return 1 if falliti else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
