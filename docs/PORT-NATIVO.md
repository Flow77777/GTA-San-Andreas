# O que é o "port nativo" / recompilação do GTA SA de PC para Android

## O pedido, traduzido para termos técnicos

> Recompilar o GTA San Andreas **de PC** para funcionar **nativamente no
> celular Android**, gerando um **APK**, usando os arquivos do jogo de PC.

Isso tem um significado preciso — e **não** é nenhuma destas coisas:

| Caminho | O que é | É o que foi pedido? |
|---|---|---|
| **GTA SA mobile oficial (2013)** | Port separado da War Drum Studios (`libGTASA.so` v2.10), outra base de código, assets/UI mobile | ❌ Não. É outro jogo por baixo, sem os menus/mods de PC |
| **Emulador / Winlator** | Rodar o `gta_sa.exe` x86 traduzido em tempo real, dentro de uma camada Windows | ❌ Não. É emulação, não recompilação |
| **Recompilação estática (Remill)** | Pegar o `gta_sa.exe` **1.0 US** de PC, "levantar" cada função x86 para LLVM IR e compilar **antes** para código ARM64 nativo (`libgta_sa_native.so`). Sem emulador e sem JIT em runtime | ✅ **É exatamente isto** — projeto [GTA-San-Androidas](https://github.com/JesusOkay/GTA-San-Androidas) |
| **Port de código-fonte decompilado** | Reescrever/recompilar a partir de uma descompilação matching 1.0 (ex.: `sa_modern`, `gtasa-pc-matching`), trocando D3D9/DirectSound por GLES/SDL/OpenAL | ⚠️ Primo próximo, mesma meta. Este repo usa a recompilação estática, que é literalmente "recompilar o exe" |

Nenhum dos dois caminhos de port "converte o .apk oficial" nem renomeia
arquivo: o código do jogo é recompilado para ARM64 **de verdade**.

## Como funciona a recompilação estática (pipeline verificado no upstream)

```
sua cópia legal de PC (gta_sa.exe 1.0 US)
   │  sa-verify            -> confere que é exatamente o exe 1.0 US esperado
   ▼
sa-recomp                  -> x86 -> LLVM IR (Remill) -> ARM64
   │                          + patches declarativos (manifest/*.yaml):
   │                            SilentPatch, Widescreen Fix, Project2DFX
   ▼
libgta_sa_native.so        -> o jogo inteiro como biblioteca ARM64 nativa
libma_host.so              -> runtime "host": Win32, arquivos, threads, input,
                              DirectSound e Direct3D 9 traduzidos para
                              Vulkan (padrão) ou OpenGL ES sobre ANGLE
   ▼
GTASanAndroidas-personal.apk  (com.sanandroidas.game)
   + sua pasta completa do jogo importada para o armazenamento privado do app
```

Pontos importantes retirados dos READMEs/of upstream:

- O upstream **não contém código nem assets do jogo**. Você usa a **sua**
  cópia legal de PC (1.0 US — a versão Steam/GOG atual pode ser outra build;
  quem confirma é o `sa-verify`, e ele recusa exe diferente).
- O APK gerado contém dados derivados do exe recompilado: é um **APK
  pessoal**. Os próprios autores mandam guardar só para si — não publicar.
- Renderer: Vulkan nativo ou OpenGL ES no ANGLE (referência, porque o driver
  GLES próprio de vários Adreno corrompe frames neste jogo). Dá para carregar
  driver Vulkan customizado (ex.: Turnip/Mesa) pelo app, estilo emulador.
- Limite conhecido atual: **controles por toque ainda não** — usar
  gamepad ou teclado Bluetooth. Boot, menus, gameplay e saves funcionando;
  testado num vivo V2244 (Adreno 619, Android 15), ~60 FPS relatados num
  Snapdragon 8 Gen 2.

## Quais "arquivos do jogo" são necessários

A pasta completa da instalação de PC, com pelo menos:

- `gta_sa.exe` (1.0 US, na raiz — conferido pelo `sa-verify`)
- `models/gta3.img` (+ `gta_int.img`, `player.img`... numa instalação completa)
- `data/gta.dat`
- pastas `audio/`, `anim/`, `text/`, `movies/`

O script `scripts/verificar-pasta-do-jogo.py` deste repo confere **só a
estrutura** (nomes e tamanho). A conferência exata de versão é do
`sa-verify` upstream, na sua máquina, no passo 1 do build.

## Por que este repo não traz um APK pronto/commitado

1. **Legal**: o APK contém o jogo recompilado a partir do exe da Rockstar.
   Distribuir esse APK (ou os assets) seria distribuir o jogo. Por isso o
   modelo de todos os projetos sérios da área é *bring your own copy*:
   recompila-se na máquina de quem tem a cópia legal.
2. **Prático**: o `gta_sa.exe` e a pasta do jogo (vários GB) não estão neste
   repositório e não devem ser enviados por chat/commit. Sem o exe exato, o
   `sa-verify` recusa — não existe "APK genérico" deste port.
3. **De ambiente**: compilar exige Linux x86_64 com Clang/LLVM 23, CMake
   ≥ 3.28, Ninja, Android SDK (platform 34/build-tools 34) e
   **NDK 29.0.14206865**. O build leva ~10 min numa máquina adequada.

O que este repo entrega é o **pipeline completo e automatizado** para gerar
esse APK na sua máquina: verificação da pasta → conferência das ferramentas
→ clone do upstream de recompilação → Remill/`sa-recomp` → APK pessoal →
instalação via `adb` + importação dos arquivos, tudo com mensagens em
português dizendo exatamente o que faltar.

## Passo a passo (resumo — detalhes no README)

```bash
# Linux x86_64 (no Windows: WSL2 Ubuntu, via scripts/build-apk.ps1)
sudo apt install git cmake ninja-build clang-23 python3 default-jdk
# + Android SDK 34/build-tools 34 e NDK 29.0.14206865 (Android Studio ou sdkmanager)

./scripts/build-apk.sh "/caminho/para/GTA San Andreas"
# gera: .cache/upstream/GTA-San-Androidas/out/android-game/GTASanAndroidas-personal.apk

./scripts/build-apk.sh "/caminho/para/GTA San Andreas" --instalar
# instala no celular (adb) e importa sua pasta do jogo para dentro do app
```

## Alternativa pela via do código-fonte (para referência)

Se um dia o `gta_sa.exe` 1.0 US não servir (ex.: só tiver a versão atual de
loja), a outra família de projetos é o port a partir da **descompilação
matching 1.0** (`gtasa-pc-matching` / `sa_modern` e seus `port/android`):
compila-se um `gta_sa` novo em C++ para arm64-v8a com SDL2 + GLES2/OpenAL e
aponta-se para a sua pasta de dados em `/storage/emulated/0/GTA-SA/`. A meta
e os arquivos do jogo são os mesmos; muda a origem do código (recompilado do
binário vs. descompilado para C++). Este repo automatiza a via da
recompilação estática porque é a que corresponde literalmente ao pedido
"recompilação do PC".

## Créditos / fontes

- [JesusOkay/GTA-San-Androidas](https://github.com/JesusOkay/GTA-San-Androidas)
  — recompilação estática x86→ARM64 (Remill/LLVM), base deste pipeline
  (construído sobre o MacAndreas, de chocoguy).
- Remill (Trail of Bits), ANGLE (Google), libadrenotools, Mesa Turnip,
  FSR 1 / SGSR 1 — camada gráfica, conforme o upstream.
- [Kallzzxa/GTA-SA-PC-PORT (gtasa-pc-matching)](https://github.com/Kallzzxa/GTA-SA-PC-PORT)
  e `sa_modern` — via da descompilação, citada como alternativa.

Grand Theft Auto e San Andreas são marcas da Take-Two Interactive/Rockstar
Games. Projeto não oficial, sem afiliação. Nenhum arquivo do jogo está neste
repositório.
