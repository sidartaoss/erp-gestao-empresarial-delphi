param(
    [string]$Origem = 'C:\ACBr\DLLs\OpenSSL\3.1.3\x86',
    [ValidateSet('Debug', 'Release')][string]$Configuracao = 'Debug'
)
$ErrorActionPreference = 'Stop'
$destino = Join-Path (Split-Path -Parent $PSScriptRoot) "Source\Win32\$Configuracao"
$arquivos = 'libcrypto-3.dll', 'libssl-3.dll'
foreach ($nome in $arquivos) {
    $arquivo = Join-Path $Origem $nome
    if (!(Test-Path -LiteralPath $arquivo -PathType Leaf)) { throw "Arquivo ausente: $arquivo" }
    $alvo = Join-Path $destino $nome
    if ((Test-Path -LiteralPath $alvo) -and ((Get-FileHash $arquivo).Hash -ne (Get-FileHash $alvo).Hash)) {
        throw "Revise a biblioteca existente antes de substituir: $alvo"
    }
}
New-Item -ItemType Directory -Path $destino -Force | Out-Null
foreach ($nome in $arquivos) {
    $alvo = Join-Path $destino $nome
    if (!(Test-Path -LiteralPath $alvo)) {
        Copy-Item -LiteralPath (Join-Path $Origem $nome) -Destination $destino
    }
}
