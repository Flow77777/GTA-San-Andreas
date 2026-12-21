"""Testes da verificação estrutural — usam apenas arquivos vazios de teste.

Nada aqui é o jogo real: só nomes de arquivos para testar a lógica.
"""
import sys
import tempfile
import unittest
from pathlib import Path

import importlib.util

_spec = importlib.util.spec_from_file_location(
    "verificar_pasta_do_jogo",
    Path(__file__).resolve().parents[1] / "scripts" / "verificar-pasta-do-jogo.py",
)
_modulo = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(_modulo)
verificar_pasta = _modulo.verificar_pasta


def montar_pasta(raiz: Path, *, exe=True, gta3=True, gta_dat=True, completo=True):
    if exe:
        (raiz / "gta_sa.exe").write_bytes(b"x" * 2_000_000)
    (raiz / "models").mkdir(parents=True, exist_ok=True)
    (raiz / "data").mkdir(parents=True, exist_ok=True)
    if gta3:
        (raiz / "models/gta3.img").write_bytes(b"teste")
    if gta_dat:
        (raiz / "data/gta.dat").write_text("teste")
    if completo:
        for nome in ("gta_int.img", "player.img"):
            (raiz / f"models/{nome}").write_bytes(b"teste")
        for pasta in ("audio", "anim", "text", "movies"):
            (raiz / pasta).mkdir(exist_ok=True)


class TestVerificarPasta(unittest.TestCase):
    def test_pasta_completa_passa(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz)
            r = verificar_pasta(raiz)
            self.assertTrue(r["ok"], r["erros"])
            self.assertEqual(r["avisos"], [])

    def test_sem_exe_falha(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz, exe=False)
            r = verificar_pasta(raiz)
            self.assertFalse(r["ok"])
            self.assertTrue(any("gta_sa.exe" in e for e in r["erros"]))

    def test_sem_gta3_img_falha(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz, gta3=False)
            r = verificar_pasta(raiz)
            self.assertFalse(r["ok"])
            self.assertTrue(any("models/gta3.img" in e for e in r["erros"]))

    def test_sem_gta_dat_falha(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz, gta_dat=False)
            r = verificar_pasta(raiz)
            self.assertFalse(r["ok"])

    def test_pasta_incompleta_gera_avisos_mas_nao_erros_extras(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz, completo=False)
            r = verificar_pasta(raiz)
            self.assertTrue(r["ok"], r["erros"])  # obrigatórios presentes
            self.assertTrue(any("audio" in a for a in r["avisos"]))

    def test_nome_do_exe_em_maiusculas(self):
        with tempfile.TemporaryDirectory() as tmp:
            raiz = Path(tmp)
            montar_pasta(raiz, exe=False)
            (raiz / "GTA_SA.EXE").write_bytes(b"x" * 2_000_000)
            r = verificar_pasta(raiz)
            self.assertTrue(r["ok"], r["erros"])

    def test_pasta_inexistente(self):
        r = verificar_pasta(Path("/caminho/que/nao/existe/gta"))
        self.assertFalse(r["ok"])


if __name__ == "__main__":
    unittest.main()
