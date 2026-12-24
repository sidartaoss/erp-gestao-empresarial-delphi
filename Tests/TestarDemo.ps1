[CmdletBinding()]
param([string]$ArquivoFirebird, [string]$ACBr='C:\ACBr')
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
[xml]$proj = Get-Content "$repo\Source\ERPFinanceiro.dproj" -Raw
if (!$proj.SelectSingleNode("//*[local-name()='BuildConfiguration' and @Include='Demo']/*[local-name()='Key' and text()='Cfg_3']") -or
    !$proj.SelectSingleNode("//*[local-name()='DCC_Define' and starts-with(text(),'ERP_DEMO;')]")) {
    throw 'Configuração Demo ausente.'
}
$preparar = "$repo\Scripts\PrepararDemo.ps1"
$base = "$repo\Source\Win32\Demo\Data\ERP_DEMO.FDB"
if (Test-Path -LiteralPath $base) {
    $antes = (Get-FileHash $base).Hash
    try {
        & $preparar -ArquivoFirebird $ArquivoFirebird -ACBr $ACBr
        throw 'Preparação deveria recusar base existente.'
    } catch {
        if ($_.Exception.Message -notlike 'Preserve a pasta Demo*') { throw }
    }
    if ((Get-FileHash $base).Hash -ne $antes) { throw 'Base existente alterada.' }
    Write-Host 'OK: base existente preservada.'
}
try {
    & $preparar -SomenteTeste -ArquivoFirebird "$repo\README.md"
    throw 'Arquivo não autorizado aceito.'
} catch {
    if ($_.Exception.Message -notlike 'SHA-256 inesperado*') { throw }
}
Write-Host 'OK: projeto Demo e recusa de arquivo inválido.'
& $preparar -SomenteTeste -ArquivoFirebird $ArquivoFirebird -ACBr $ACBr
