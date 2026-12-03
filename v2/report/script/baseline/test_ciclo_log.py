"""OBS-01: gli input scartati producono un WARNING su mensa.ciclo."""
import unittest
from datetime import date

from mensa.ciclo import etichetta_settimana, settimana_ciclo


class LogInputScartatiTest(unittest.TestCase):
    def test_data_precedente_inizio(self):
        with self.assertLogs("mensa.ciclo", level="WARNING") as catturati:
            self.assertIsNone(settimana_ciclo(date(2026, 9, 1), date(2026, 9, 7)))
        self.assertIn("ciclo.data_precedente", catturati.output[0])

    def test_etichetta_non_riconosciuta(self):
        with self.assertLogs("mensa.ciclo", level="WARNING") as catturati:
            self.assertIsNone(etichetta_settimana("Menu estivo"))
        self.assertIn("ciclo.etichetta_non_riconosciuta", catturati.output[0])


if __name__ == "__main__":
    unittest.main()
