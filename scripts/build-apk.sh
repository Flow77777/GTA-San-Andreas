#!/usr/bin/env bash
# Recompila o GTA San Andreas de PC (1.0 US) para Android ARM64 e gera o APK
# pessoal, usando o projeto de recompilação estática GTA-San-Androidas
# (https://github.com/JesusOkay/GTA-San-Androidas — Remill/LLVM: x86 -> ARM64).
#
# Este repositório NÃO contém código nem assets do jogo. O upstream é clonado
# em .cache/upstream/ (ignorado pelo git) e o APK gerado deriva da SUA cópia
# legal do jogo: guarde-o só para você, nunca publique/committe.
#
# Uso:
#   ./scripts/build-apk.sh "/caminho/para/GTA San Andreas" [--instalar] [--jobs N]
#
# Pré-requisitos (Linux x86_64; no Windows, rode dentro do WSL2 Ubuntu):
#   Clang/LLVM 23, CMake >= 3.28, Ninja, Python 3, JDK,
#   Android SDK (platform 34, build-tools 34) e NDK 29.0.14206865
#   ANDROID_HOME ou ~/Android/Sdk apontando para o SDK.
set -euo pipefail

RAIZ_REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
UPSTREAM_REPO="https://github.com/JesusOkay/GTA-San-Androidas.git"
UPSTREAM_DIR="$RAIZ_REPO/.cache/upstream/GTA-San-Androidas"
NDK_VERSAO="29.0.14206865"

PASTA_JOGO=""
INSTALAR=0
JOBS=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --instalar) INSTALAR=1; shift ;;
        --jobs) JOBS="$2"; shift 2 ;;
        -h|--help)
            grep '^#' "${BASH_SOURCE[0]}" | head -20
            exit 0 ;;
        -*) echo "Opção desconhecida: $1" >&2; exit 64 ;;
        *) PASTA_JOGO="$1"; shift ;;
    esac
done

falha() { printf '\n[ERRO] %s\n' "$*" >&2; exit 1; }

[[ -n "$PASTA_JOGO" ]] || falha "uso: $0 \"/caminho/para/GTA San Andreas\" [--instalar] [--jobs N]"
[[ -d "$PASTA_JOGO" ]] || falha "Pasta do jogo não encontrada: $PASTA_JOGO"

echo "== 0. Verificar estrutura da sua pasta do jogo (só nomes/tamanhos) =="
command -v python3 >/dev/null || falha "python3 não encontrado. Instale Python 3."
python3 "$RAIZ_REPO/scripts/verificar-pasta-do-jogo.py" "$PASTA_JOGO"

echo
echo "== 1. Conferir ferramentas desta máquina =="
FALTANDO=0
for ferramenta in git cmake ninja python3; do
    if ! command -v "$ferramenta" >/dev/null 2>&1; then
        echo "  [FALTA] $ferramenta" >&2; FALTANDO=1
    fi
done

CLANG_BIN=""
for candidato in clang clang-23; do
    if command -v "$candidato" >/dev/null 2>&1; then CLANG_BIN="$candidato"; break; fi
done
if [[ -z "$CLANG_BIN" ]]; then
    echo "  [FALTA] clang (precisa Clang/LLVM 23)" >&2; FALTANDO=1
else
    MAJOR="$($CLANG_BIN --version | head -1 | grep -oE '[0-9]+' | head -1)"
    [[ "$MAJOR" == "23" ]] || { echo "  [FALTA] LLVM 23 — encontrado clang major=$MAJOR" >&2; FALTANDO=1; }
fi

if command -v cmake >/dev/null 2>&1; then
    CMAKE_VER="$(cmake --version | head -1 | grep -oE '[0-9]+\.[0-9]+' | head -1)"
    CMAKE_OK="$(python3 -c "import sys; v=tuple(map(int,'$CMAKE_VER'.split('.'))); print(1 if v >= (3, 28) else 0)" 2>/dev/null || echo 0)"
    [[ "$CMAKE_OK" == "1" ]] || { echo "  [FALTA] CMake >= 3.28 — encontrado $CMAKE_VER" >&2; FALTANDO=1; }
fi

SDK_DIR="${ANDROID_HOME:-$HOME/Android/Sdk}"
NDK_DIR="${ANDROID_NDK_ROOT:-$SDK_DIR/ndk/$NDK_VERSAO}"
[[ -d "$NDK_DIR" ]] || { echo "  [FALTA] NDK $NDK_VERSAO em $NDK_DIR (instale pelo SDK Manager / Android Studio)" >&2; FALTANDO=1; }
[[ -d "$SDK_DIR/build-tools" ]] || { echo "  [FALTA] Android SDK build-tools em $SDK_DIR (SDK platform 34 + build-tools 34)" >&2; FALTANDO=1; }
[[ "$FALTANDO" == "0" ]] || falha "Instale o que faltou acima e rode de novo. Veja docs/PORT-NATIVO.md."

echo "== 2. Baixar (uma vez) o projeto de recompilação upstream =="
if [[ -d "$UPSTREAM_DIR/.git" ]]; then
    git -C "$UPSTREAM_DIR" pull --ff-only
else
    mkdir -p "$(dirname "$UPSTREAM_DIR")"
    git clone "$UPSTREAM_REPO" "$UPSTREAM_DIR"
fi

export ANDROID_NDK_ROOT="$NDK_DIR"
export ANDROID_NDK_SYSROOT="$NDK_DIR/toolchains/llvm/prebuilt/linux-x86_64/sysroot"
export MACANDREAS_REMILL_PREFIX="$UPSTREAM_DIR/.cache/remill"
export LLVM_MAJOR="${LLVM_MAJOR:-23}"
export LLVM_PREFIX="${LLVM_PREFIX:-/usr}"

echo
echo "== 3. Preparar Remill + ferramentas de desktop (sa-verify, sa-recomp) =="
cd "$UPSTREAM_DIR"
./tools/recomp/setup-remill.sh
cmake --preset linux-dev -DMACANDREAS_REMILL_PREFIX="$MACANDREAS_REMILL_PREFIX"
cmake --build --preset linux-dev

echo
echo "== 4. Recompilar x86 -> ARM64 e gerar o APK pessoal (pode levar ~10 min) =="
ARGS=("$PASTA_JOGO")
[[ -n "$JOBS" ]] && ARGS+=(--jobs "$JOBS")
./tools/android/build-game-apk.sh "${ARGS[@]}"

APK="$UPSTREAM_DIR/out/android-game/GTASanAndroidas-personal.apk"
[[ -f "$APK" ]] || falha "O upstream terminou sem gerar o APK esperado em $APK — veja a saída acima."

# Destino final pedido: arquivo APK local, NUNCA no GitHub.
# meu-apk/ está no .gitignore — o .apk fica só neste computador/workspace.
APK_LOCAL_DIR="$RAIZ_REPO/meu-apk"
APK_LOCAL="$APK_LOCAL_DIR/GTASanAndreas-Android-pessoal.apk"
mkdir -p "$APK_LOCAL_DIR"
cp "$APK" "$APK_LOCAL"

echo
echo "APK GERADO (só local, NÃO vai para o GitHub): $APK_LOCAL"
ls -lh "$APK_LOCAL"
echo "Esse APK deriva da sua cópia do jogo (código recompilado + seus arquivos)."
echo "Guarde só para uso pessoal, neste aparelho. Não publique, não faça commit dele."

if [[ "$INSTALAR" == "1" ]]; then
    echo
    echo "== 5. Instalar no celular e importar os arquivos do jogo =="
    command -v adb >/dev/null || falha "adb não encontrado (fica em $SDK_DIR/platform-tools)."
    adb install -r --no-incremental "$APK"
    ./tools/android/import-game.sh "$PASTA_JOGO"
    echo "Pronto: abra o app GTA San Androidas no celular (com gamepad/teclado;"
    echo "o suporte a controles por toque ainda está em desenvolvimento upstream)."
else
    echo
    echo "Para instalar depois:  adb install -r --no-incremental \"$APK\""
    echo "E importar os arquivos: (dentro de $UPSTREAM_DIR)"
    echo "  ./tools/android/import-game.sh \"$PASTA_JOGO\""
fi
