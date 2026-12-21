#!/usr/bin/env python3
"""Verifica SOMENTE a estrutura da sua pasta do GTA SA de PC (1.0 US).

Não lê o conteúdo do executável, não copia nada, não faz upload.
A conferência exata da versão (1.0 US) é feita depois, na sua máquina,
pelo `sa-verify` do projeto de recompilação (JesusOkay/GTA-San-Androidas).

Uso:
    python3 scripts/verificar-pasta-do-jogo.py "/caminho/GTA San Andreas"

Exit codes: 0 = estrutura ok | 2 = falta item obrigatório | 1 = erro de uso
"""
from __future__ import annotations

import sys
from pathlib import Path

# Obrigatórios: sem eles o jogo recompilado não encontra os dados.
OBRIGATORIOS = [
    "models/gta3.img",
    "data/gta.dat",
]

# Esperados numa instalação completa de PC. Avisos, não erros fatais aqui —
# quem decide de verdade é o sa-verify + o teste de inicialização do jogo.
ESPERADOS = [
    "models/gta_int.img",
    "models/player.img",
    "audio",
    "anim",
    "text",
    "movies",
]

TAMANHO_MINIMO_EXE = 1_000_000  # um gta_sa.exe real tem vários MB


def _relativo_existe(raiz: Path, rel: str) -> Path | None:
    """Aceita maiúsculas/minúsculas diferentes (Windows vs Linux)."""
    alvo = raiz
    for parte in Path(rel).parts:
        if not alvo.is_dir():
            return None
        achados = [p for p in alvo.iterdir() if p.name.lower() == parte.lower()]
        if not achados:
            return None
        alvo = achados[0]
    return alvo


def _exe_na_raiz(raiz: Path) -> Path | None:
    if not raiz.is_dir():
        return None
    for p in raiz.iterdir():
        if p.is_file() and p.name.lower() == "gta_sa.exe":
            return p
    return None


def verificar_pasta(raiz: Path) -> dict:
    erros: list[str] = []
    avisos: list[str] = []
    achados: list[str] = []

    if not raiz.is_dir():
        return {
            "ok": False,
            "erros": [f"Pasta não encontrada: {raiz}"],
            "avisos": [],
            "achados": [],
        }

    exe = _exe_na_raiz(raiz)
    if exe is None:
        erros.append("gta_sa.exe não está na raiz da pasta (esperado: GTA San Andreas/gta_sa.exe)")
    else:
        tamanho = exe.stat().st_size
        achados.append(f"gta_sa.exe ({tamanho / 1_000_000:.1f} MB)")
        if tamanho < TAMANHO_MINIMO_EXE:
            avisos.append(
                "gta_sa.exe muito pequeno — parece um arquivo de teste/placeholder. "
                "O executável real 1.0 US só é confirmado pelo sa-verify do upstream."
            )

    for rel in OBRIGATORIOS:
        if _relativo_existe(raiz, rel) is None:
            erros.append(f"Faltando arquivo obrigatório: {rel}")
        else:
            achados.append(rel)

    for rel in ESPERADOS:
        if _relativo_existe(raiz, rel) is None:
            avisos.append(f"Não encontrado (esperado numa instalação completa): {rel}")

    return {"ok": not erros, "erros": erros, "avisos": avisos, "achados": achados}


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print(__doc__.strip().splitlines()[-3].strip())
        print('Exemplo: python3 scripts/verificar-pasta-do-jogo.py "/caminho/GTA San Andreas"')
        return 1

    raiz = Path(argv[1]).expanduser()
    resultado = verificar_pasta(raiz)

    print(f"Pasta verificada: {raiz}")
    for item in resultado["achados"]:
        print(f"  [ok] {item}")
    for aviso in resultado["avisos"]:
        print(f"  [aviso] {aviso}")
    for erro in resultado["erros"]:
        print(f"  [ERRO] {erro}", file=sys.stderr)

    if resultado["ok"]:
        print("\nEstrutura OK. Próximo passo: ./scripts/build-apk.sh \"<sua pasta>\"")
        print("(a versão exata 1.0 US do gta_sa.exe será conferida pelo sa-verify.)")
        return 0

    print(
        "\nEstrutura incompleta. Aponte para a pasta completa da sua instalação "
        "legal do GTA San Andreas de PC (a que contém gta_sa.exe).",
        file=sys.stderr,
    )
    return 2


if __name__ == "__main__":
    raise SystemExit(main(sys.argv))
