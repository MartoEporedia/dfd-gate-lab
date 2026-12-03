"""UX-02: etichette di settimana dei menu riconosciute in tutte le varianti."""
import unittest

from mensa.ciclo import etichetta_settimana


class EtichettaSettimanaTest(unittest.TestCase):
    def test_varianti_riconosciute(self):
        for testo in ["Settimana 2", "SETTIMANA 2", "Sett. 2", "sett 2", "  settimana   2 "]:
            with self.subTest(testo=testo):
                self.assertEqual(etichetta_settimana(testo), 2)

    def test_etichette_non_riconosciute(self):
        for testo in ["Menu estivo", "Settimana", "2", "Settimana due", "Settimana 0", "Settimana 7"]:
            with self.subTest(testo=testo):
                self.assertIsNone(etichetta_settimana(testo))

    def test_numero_nel_ciclo_configurato(self):
        self.assertEqual(etichetta_settimana("Settimana 7", settimane=8), 7)
        self.assertIsNone(etichetta_settimana("Settimana 9", settimane=8))


if __name__ == "__main__":
    unittest.main()
