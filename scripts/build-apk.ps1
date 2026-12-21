# Wrapper Windows: o fluxo de recompilação upstream é Linux x86_64.
# Este script roda o build-apk.sh dentro do WSL2 (Ubuntu), convertendo o
# caminho Windows da pasta do jogo para /mnt/<letra>/...
#
# Uso (PowerShell):
#   .\scripts\build-apk.ps1 "C:\Games\GTA San Andreas" [--instalar]
param(
    [Parameter(Mandatory = $true)][string]$PastaJogo,
    [switch]$Instalar
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $PastaJogo -PathType Container)) {
    throw "Pasta do jogo não encontrada: $PastaJogo"
}
if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) {
    throw @"
WSL2 não encontrado. O upstream recompila em Linux x86_64, então instale:
  wsl --install -d Ubuntu
e rode este script de novo. Detalhes em docs/PORT-NATIVO.md.
"@
}

# C:\Games\GTA San Andreas  ->  /mnt/c/Games/GTA San Andreas
$unidade = $PastaJogo.Substring(0, 1).ToLower()
$resto = $PastaJogo.Substring(2) -replace "\\", "/"
$caminhoLinux = "/mnt/$unidade/$resto"

# Pasta deste repo dentro do WSL (ajuste se o repo ficar fora de C:\Users\<voce>)
$repoWindows = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$repoUnidade = $repoWindows.Substring(0, 1).ToLower()
$repoResto = $repoWindows.Substring(2) -replace "\\", "/"
$repoLinux = "/mnt/$repoUnidade/$repoResto"

$extra = ""
if ($Instalar) { $extra = " --instalar" }

Write-Host "Rodando a recompilação no WSL2 (Ubuntu)..."
Write-Host "  pasta do jogo: $caminhoLinux"
wsl -d Ubuntu -- bash -lc "cd '$repoLinux' && chmod +x scripts/build-apk.sh && ./scripts/build-apk.sh '$caminhoLinux'$extra"
if ($LASTEXITCODE -ne 0) { throw "build-apk.sh falhou no WSL2 (exit $LASTEXITCODE). Veja docs/PORT-NATIVO.md." }
