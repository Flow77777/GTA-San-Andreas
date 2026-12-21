# Você está no celular e tem o jogo de PC — o que fazer

Situação: você está falando pelo celular, mas tem o **GTA San Andreas de PC**
(a pasta com `gta_sa.exe`). Tem dois caminhos. Leia o aviso primeiro:

> ⚠️ Daqui eu **não consigo acessar os arquivos do seu celular nem do seu PC**.
> Nada que está no seu telefone vem sozinho para cá. O APK nativo precisa ser
> gerado **num computador**, a partir da sua pasta do jogo, e depois copiado
> para o celular. No celular não dá para rodar esse build (as ferramentas de
> recompilação são programas de PC x86_64).

## Seu caso: o jogo baixado está em um .zip no celular

Faça isto primeiro, com calma:

1. Abra o app **Arquivos** (ou Gerenciador de arquivos) do celular e entre em
   **Download**.
2. Ache o arquivo `.zip` que você baixou e toque nele. Se o celular pedir um
   aplicativo, escolha **Extrair** — se não tiver essa opção, use o
   **ZArchiver** (grátis na Play Store).
3. Escolha **extrair para esta pasta (Download)** e espere terminar. O jogo é
   grande: precisa de espaço para o .zip **e** para a pasta extraída.
   Não apague o .zip ainda.
4. Abra a pasta extraída e confira se você enxerga **os três juntos, na mesma
   pasta**: `gta_sa.exe`, a pasta `data` e a pasta `models` (e também
   `audio`). A estrutura certa é:

   ```
   Download/GTA San Andreas/gta_sa.exe
   Download/GTA San Andreas/data/...
   Download/GTA San Andreas/models/...
   ```

   Se dentro do zip tiver outra pasta no meio (ex.: `Download/GTA/GTA/gta_sa.exe`),
   também funciona — anote esse caminho, é nele que o exe está.

5. Se só tiver o `gta_sa.exe` sozinho, sem as pastas `data`/`models`/`audio`,
   o zip está incompleto: o jogo não roda assim, precisa da pasta completa.

Não envie esse zip para mim nem para o GitHub — ele fica no seu celular.
Mesmo se o zip chegasse aqui, este ambiente não tem Android SDK/NDK para
recompilar o jogo, e o Winlator roda **no seu celular**, onde o zip já está.
No GitHub também não resolve: o jogo zipado tem vários GB, muito acima do
limite de arquivo que o GitHub aceita (push: máx. 100 MB por arquivo), e o
repositório ficaria público distribuindo a cópia completa do jogo — risco
de o GitHub apagar o repo. Por isso `*.zip` também está no `.gitignore`.
Depois de extrair, você tem duas opções: jogar agora pelo **Caminho B**
(Winlator, abre a pasta em `D:` → `gta_sa.exe`) ou levar a pasta extraída
para o PC e gerar o APK nativo pelo **Caminho A**.

## Caminho A — APK nativo de verdade (precisa ligar o PC)

Este é o caminho do port nativo/recompilação que você pediu. É uma vez só:

1. No **PC**, baixe este repositório (o código pode ir para o GitHub; o **APK
   não vai** — ele fica só no seu PC, na pasta `meu-apk/`).
2. Tenha a pasta completa do jogo de PC do seu lado, por exemplo
   `C:\Games\GTA San Andreas\` com `gta_sa.exe`, `models\`, `data\`, `audio\`...
   (a recompilação exige a versão **1.0 US**; o `sa-verify` confere isso).
3. Instale no PC: Android Studio (de graça, página oficial) com
   **SDK 34 + NDK 29.0.14206865**, além de Git, CMake, Ninja e Clang/LLVM 23.
   No Windows, use o **WSL2 Ubuntu**.
4. Rode no PC:
   - Windows (PowerShell): `.\scripts\build-apk.ps1 "C:\Games\GTA San Andreas"`
   - Linux/WSL: `./scripts/build-apk.sh "/caminho/GTA San Andreas" --instalar`
5. O jogo é recompilado (~10 min) e o arquivo aparece em
   **`meu-apk/GTASanAndreas-Android-pessoal.apk`**.
6. Passe esse arquivo para o celular (cabo USB transferindo arquivos, por
   exemplo — nada de GitHub) e instale-o tocando no arquivo.

## Caminho B — só no celular, agora (emulação, NÃO é o port nativo)

Se você não puder usar o PC agora, dá para jogar **a sua cópia de PC** no
celular com o **Winlator**: ele simula um Windows dentro do Android
(Wine + Box64) e roda o `gta_sa.exe` x86 de verdade. Não é recompilação —
é emulação, o desempenho varia conforme o celular.

1. Baixe o Winlator **só da página oficial no GitHub**
   (`github.com/brunodev85/winlator-app`, aba *Releases*) e instale o APK.
   Desconfie de cópias de outros sites com o mesmo nome.
2. Copie a **sua pasta completa do GTA de PC** para a pasta `Download` do
   celular (o Winlator enxerga `Download` como unidade `D:`).
3. No Winlator, crie um container (tela 1280×720 para começar) e escolha o
   driver gráfico certo do seu celular: **Turnip** para Snapdragon/Adreno,
   **Vortek** para Mali (MediaTek/Exynos).
4. Abra o gerenciador de arquivos do Winlator, entre em `D:` → sua pasta do
   GTA e rode o **`gta_sa.exe`**.
5. Ajuste os controles na tela ou ligue um controle Bluetooth/gamepad.

Aviso honesto: jogo Direct3D 9 antigo pode travar em alguns celulares novos.
Se travar na tela de carregamento, tente outro driver gráfico/wrapper
(WineD3D) e outra resolução — mas desempenho não é garantido em todo aparelho.

## Resumo rápido

| | Precisa do PC? | O que é |
|---|---|---|
| **A — recompilação nativa** | Sim, uma vez (build) | APK com o código do PC recompilado para ARM64, sem emulador |
| **B — Winlator** | Não | Emulação do Windows no celular rodando o seu exe de PC |

Se a ideia é o APK nativo definitivo, o caminho é o **A**: ligar o PC,
apontar o script para a sua pasta do jogo e pegar o arquivo em `meu-apk/`.
