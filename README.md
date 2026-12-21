# GTA San Andreas — Recompilação PC → Android (APK)

**Port nativo do GTA San Andreas de PC (1.0 US) para celular Android ARM64,
via recompilação estática x86 → ARM64** — o `gta_sa.exe` de PC é recompilado
função por função (Remill/LLVM) para uma biblioteca nativa
(`libgta_sa_native.so`), empacotada num APK pessoal com runtime que traduz
Win32/Direct3D 9/DirectSound para Vulkan ou OpenGL ES (ANGLE).
Sem emulador, sem JIT em runtime, e **não** é o port mobile oficial de 2013.

Este repositório é o **pipeline de build** que faz isso na sua máquina, a
partir da **sua cópia legal** do GTA San Andreas de PC:

```
sua pasta do jogo (gta_sa.exe 1.0 US + models/, data/, audio/...)
   └─▶ verificar estrutura ─▶ sa-verify (confere o exe 1.0 US exato)
        ─▶ sa-recomp: x86 → LLVM IR → ARM64 (+ SilentPatch/Widescreen/Project2DFX)
        ─▶ libgta_sa_native.so + libma_host.so
        ─▶ GTASanAndroidas-personal.apk ─▶ instalar no celular + importar os arquivos
```

> ⚠️ **Leia antes:** este repo **não contém um APK pronto e nenhum arquivo
> do jogo** — de propósito. O APK desse port contém o código do jogo
> recompilado a partir do exe da Rockstar, então o modelo correto (o do
> projeto upstream) é *bring your own copy*: o APK é gerado **na sua
> máquina**, a partir da sua instalação legal, e deve ficar só para você.
> Sem a sua pasta do jogo o `sa-verify` recusa qualquer exe que não seja o
> 1.0 US exato. Detalhes e pesquisa completa em
> [`docs/PORT-NATIVO.md`](docs/PORT-NATIVO.md).
>
> 📱 **Está no celular e tem o jogo de PC?** Comece por
> [`CELULAR.md`](CELULAR.md) — o que dá para fazer só no celular agora
> (Winlator) e o que precisa do PC ligado (recompilação/APK nativo).

O motor de recompilação é o projeto open source
[GTA-San-Androidas](https://github.com/JesusOkay/GTA-San-Androidas)
(GPL-3.0), clonado automaticamente para `.cache/upstream/` na hora do build —
nada dele é copiado para este repo.

## Como gerar o seu APK

### 1. Pré-requisitos (Linux x86_64; Windows via WSL2)

- Sua pasta completa do GTA San Andreas de PC **1.0 US** (legal)
- Clang/LLVM **23**, CMake **≥ 3.28**, Ninja, Python 3, JDK
- Android SDK (platform 34, build-tools 34) e **NDK 29.0.14206865**
  (`ANDROID_HOME` apontando para o SDK, ou `~/Android/Sdk`)
- Um celular Android **ARM64** com depuração USB (só para instalar/testar)

```bash
sudo apt install git cmake ninja-build clang-23 python3 default-jdk
# SDK 34 + build-tools 34 + NDK 29.0.14206865 via Android Studio ou sdkmanager
```

### 2. Conferir a pasta do jogo (rápido, local)

```bash
python3 scripts/verificar-pasta-do-jogo.py "/caminho/para/GTA San Andreas"
```

### 3. Recompilar e gerar o APK (~10 min)

```bash
chmod +x scripts/build-apk.sh
./scripts/build-apk.sh "/caminho/para/GTA San Andreas"
# ⇒ meu-apk/GTASanAndreas-Android-pessoal.apk   (arquivo local, NÃO vai para o GitHub)
```

O APK final fica em **`meu-apk/`**, pasta local/ignorada pelo git: é daí que
você baixa/transfere o arquivo para o celular. Ele **nunca** é commitado nem
publicado — o GitHub recebe só os scripts/docs deste pipeline, nenhum `.apk`.

No Windows (PowerShell, com WSL2 Ubuntu instalado):

```powershell
.\scripts\build-apk.ps1 "C:\Games\GTA San Andreas"
```

### 4. Instalar no celular e importar os arquivos do jogo

```bash
./scripts/build-apk.sh "/caminho/para/GTA San Andreas" --instalar
# ou, manualmente:
adb install -r --no-incremental meu-apk/GTASanAndreas-Android-pessoal.apk
.cache/upstream/GTA-San-Androidas/tools/android/import-game.sh "/caminho/para/GTA San Andreas"
```

Abra o app **GTA San Androidas** no celular. Limite atual do upstream:
controles por toque ainda não — use gamepad ou teclado Bluetooth.
Gráficos: Vulkan nativo ou OpenGL ES (ANGLE), com menu MODERN dentro do
jogo (Options → Display Setup → Advanced → MODERN), SilentPatch,
Widescreen Fix e Project2DFX embutidos.

Com `make` também dá: `make verificar PASTA="..."`, `make apk PASTA="..."`,
`make instalar PASTA="..."`, `make test`.

## Estrutura deste repo

| Caminho | O que faz |
|---|---|
| `scripts/build-apk.sh` | Pipeline completo: verifica pasta e ferramentas → clona o upstream de recompilação → Remill/`sa-recomp` → APK pessoal → (opcional) instala e importa os arquivos |
| `scripts/build-apk.ps1` | Mesmo pipeline no Windows, via WSL2 Ubuntu |
| `scripts/verificar-pasta-do-jogo.py` | Confere só a estrutura da sua pasta (`gta_sa.exe`, `models/gta3.img`, `data/gta.dat`, ...). Não lê o exe nem copia nada |
| `docs/PORT-NATIVO.md` | Pesquisa: o que é o port nativo/recompilação, como difere do mobile oficial e da emulação, pipeline, arquivos necessários, limites |
| `tests/` | Testes da verificação de pasta (arquivos vazios de teste, nenhum arquivo real do jogo) |
| `Makefile` | Atalhos `verificar` / `apk` / `instalar` / `test` |

## O que foi testado aqui

- `verificar-pasta-do-jogo.py`: 7 testes (pasta completa, sem exe, sem
  `gta3.img`, sem `gta.dat`, maiúsculas/minúsculas, pasta inexistente).
- `build-apk.sh`: sem argumentos mostra o uso; com pasta válida mas sem
  LLVM 23/CMake/NDK instalados, para com a lista exata do que falta —
  **nenhum APK é gerado nem prometido sem a sua cópia do jogo**.
- O APK jogável só existe depois do passo 3 **na sua máquina**, com a sua
  pasta do jogo e o NDK 29. Isso é característica do port (BYO copy), não
  um defeito deste pipeline.

Grand Theft Auto e San Andreas são marcas da Take-Two Interactive/Rockstar
Games. Projeto não oficial, sem afiliação ou endosso.
