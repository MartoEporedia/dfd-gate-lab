import unittest
from datetime import date

from mensa.calendario import giorni_scolastici


class GiorniScolasticiTest(unittest.TestCase):
    def test_esclude_weekend(self):
        giorni = giorni_scolastici(2026, 11)
        self.assertEqual(len(giorni), 21)
        self.assertTrue(all(g.weekday() < 5 for g in giorni))

    def test_esclude_festivi(self):
        giorni = giorni_scolastici(2026, 12, {date(2026, 12, 8), date(2026, 12, 25)})
        self.assertNotIn(date(2026, 12, 8), giorni)
        self.assertNotIn(date(2026, 12, 25), giorni)
        self.assertEqual(len(giorni), 21)


if __name__ == "__main__":
    unittest.main()
