"""Ciclo settimanale del menu della mensa."""
from __future__ import annotations

import logging
import re
from datetime import date

from mensa.calendario import giorni_scolastici

log = logging.getLogger("mensa.ciclo")
_ETICHETTA = re.compile(r"^\s*sett(?:imana)?\.?\s*(\d+)\s*$", re.IGNORECASE)


def settimana_ciclo(giorno: date, inizio_ciclo: date, settimane: int = 4) -> int | None:
    """Settimana del ciclo (1..settimane) del giorno; None se precede l'inizio del ciclo."""
    if inizio_ciclo.weekday() != 0:
        raise ValueError("L'inizio del ciclo deve essere un lunedì")
    if giorno < inizio_ciclo:
        log.warning("ciclo.data_precedente giorno=%s inizio=%s", giorno, inizio_ciclo)
        return None
    return (giorno - inizio_ciclo).days // 7 % settimane + 1


def calendario_menu(anno: int, mese: int, inizio_ciclo: date, festivi=None, settimane: int = 4):
    """Lista (giorno, settimana del ciclo) per ogni giorno scolastico del mese."""
    return [(g, settimana_ciclo(g, inizio_ciclo, settimane)) for g in giorni_scolastici(anno, mese, festivi)]


def etichetta_settimana(testo: str) -> int | None:
    """Numero di settimana da un'etichetta di menu ("Settimana 2"); None se non riconosciuta."""
    parole = testo.split()
    if len(parole) != 2 or parole[0] != "Settimana" or not parole[1].isdigit():
        log.warning("ciclo.etichetta_non_riconosciuta testo=%r", testo)
        return None
    return int(parole[1])
