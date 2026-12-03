"""Collega i casi di accettazione (tests/casi/*.casi) alla suite unittest.

Un test per criterio, un subTest per caso. In più: ogni criterio applicabile del
design ha il suo file di casi, e ogni file di casi rispetta il formato.
"""
import json
import unittest

from tests import casi

DESIGN = casi.RADICE / ".dfd" / "features" / "001-ciclo-menu" / "design.json"


class CasiDiAccettazioneTest(unittest.TestCase):
    def test_ogni_criterio_applicabile_ha_i_suoi_casi(self):
        design = json.loads(DESIGN.read_text(encoding="utf-8"))
        for c in design["criteria"]:
            if c["applicability"] == "applicable":
                with self.subTest(criterio=c["id"]):
                    self.assertTrue((casi.CASI / f"{c['id']}.casi").is_file(),
                                    f"manca tests/casi/{c['id']}.casi")


def _test_per(percorso):
    def test(self):
        criterio, elenco = casi.carica(percorso, casi.catalogo())  # FormatoErrato = errore
        for caso in elenco:
            with self.subTest(caso=f"{caso.file}:{caso.riga}"):
                differenza = casi.esegui(caso)
                if differenza:
                    self.fail(differenza)
    return test


for _p in sorted(casi.CASI.glob("*.casi")):
    setattr(CasiDiAccettazioneTest, "test_" + _p.stem.replace("-", "_"), _test_per(_p))


if __name__ == "__main__":
    unittest.main()
