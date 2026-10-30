"""Esporta il calendario del menu in CSV."""
import csv
from datetime import date

from mensa.ciclo import calendario_menu


def esporta_csv(percorso: str, anno: int, mese: int, inizio_ciclo: date) -> None:
    with open(percorso, "w", newline="") as file:
        scrittore = csv.writer(file)
        for giorno, settimana in calendario_menu(anno, mese, inizio_ciclo):
            scrittore.writerow([giorno.isoformat(), settimana])
