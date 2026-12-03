"""Calendario scolastico: codice esistente prima della feature del ciclo menu."""
from __future__ import annotations

import calendar
from datetime import date


def giorni_scolastici(anno: int, mese: int, festivi: set[date] | None = None) -> list[date]:
    """Restituisce i giorni dal lunedì al venerdì del mese, esclusi i festivi."""
    festivi = festivi or set()
    _, ultimo = calendar.monthrange(anno, mese)
    giorni = []
    for numero in range(1, ultimo + 1):
        giorno = date(anno, mese, numero)
        if giorno.weekday() < 5 and giorno not in festivi:
            giorni.append(giorno)
    return giorni
