#requires -Version 7.0
[CmdletBinding()]
param([string]$ArquivoFirebird, [string]$ACBr='C:\ACBr')
$ErrorActionPreference='Stop'
$repo=Split-Path -Parent $PSScriptRoot
$exe=Get-Item "$repo\Source\Win32\Demo\ERPFinanceiro.exe"
if ($exe.VersionInfo.FileVersion -ne '2.10.1.0') { throw 'Compile Demo Win32 2.10.1.' }
$bytes=[IO.File]::ReadAllBytes($exe.FullName)
if ([BitConverter]::ToUInt16($bytes,([BitConverter]::ToInt32($bytes,60)+4)) -ne 332 -or
    ![Text.Encoding]::Unicode.GetString($bytes).Contains('ERP-DEMO-2.10.1')) { throw 'Esperado executável Win32 Demo.' }
$demo=& "$PSScriptRoot\PrepararDemo.ps1" -ParaPacote -ArquivoFirebird $ArquivoFirebird -ACBr $ACBr
$destino=Join-Path $repo ('Bin\Pacotes\'+(Get-Date -Format 'yyyyMMdd-HHmmss'))
New-Item -ItemType Directory -Path $destino | Out-Null
$zip="$destino\ERP-Delphi-v2.10.1-Demo-Win32-TESTE.zip"
Copy-Item -LiteralPath $exe.FullName -Destination $demo
foreach ($nome in 'AVISOS-TERCEIROS.md','LEIA-ME-DEMO.md','maquina-limpa.md') {
    Copy-Item -LiteralPath "$repo\docs\$nome" -Destination $demo
}
New-Item -ItemType Directory "$demo\Licencas" | Out-Null
foreach ($nome in 'FPDF-Pascal','ICU52','LGPL-2.1','libxml2','libxslt','zlib') {
    Copy-Item -LiteralPath "$repo\docs\Licencas\$nome.txt" -Destination "$demo\Licencas"
}
if (@(Get-ChildItem "$demo\Schemas\*.xsd").Count -ne 207) { throw 'Revisar versão dos schemas.' }
$lista=foreach ($file in Get-ChildItem -LiteralPath $demo -File -Force -Recurse | Sort-Object FullName) {
    $rel=[IO.Path]::GetRelativePath($demo,$file.FullName).Replace('\','/')
    if ($rel -notmatch '^(ERPFinanceiro\.exe|Data/ERP_DEMO\.FDB|Schemas/[^/]+\.xsd|Licencas/[^/]+\.txt|[^/]+\.md|lib(xml2|xslt|exslt|iconv)\.dll|Firebird/[\w./-]+\.(dll|conf|txt|dat|msg))$') { throw "Arquivo inesperado $rel" }
    "$( (Get-FileHash -LiteralPath $file.FullName).Hash )  $rel"
}
$lista | Set-Content "$demo\SHA256SUMS.txt" -Encoding utf8
[IO.Compression.ZipFile]::CreateFromDirectory($demo,$zip)
$check=Join-Path (Split-Path $demo) 'Teste extraido'
[IO.Compression.ZipFile]::ExtractToDirectory($zip,$check)
foreach ($linha in Get-Content "$check\SHA256SUMS.txt") {
    $hash,$rel=$linha -split '  ',2
    if ((Get-FileHash -LiteralPath "$check\$rel").Hash -ne $hash) { throw "Falha de integridade $rel" }
}
$hash=(Get-FileHash $zip).Hash
"$hash  $(Split-Path $zip -Leaf)" | Set-Content "$zip.sha256" -Encoding ascii
Write-Host "$zip | $($lista.Count) arquivos verificados | $hash"
