# Cria ambiente local isolado. Não usar esta pasta como pacote público.
[CmdletBinding()]
param([switch]$PoC2, [switch]$SomenteTeste, [switch]$ParaPacote, [string]$ArquivoFirebird, [string]$ACBr='C:\ACBr')
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$destino = Join-Path $repo 'Source\Win32\Demo'
if ($PoC2) {
    if ($ParaPacote) { throw 'PoC local apenas.' }
    $destino = Join-Path $repo 'Bin\PoC2'
}
if (!$SomenteTeste -and !$ParaPacote -and (Test-Path -LiteralPath "$destino\Data")) { throw 'Preserve a pasta Demo existente antes de criar outra.' }
$stage = Join-Path $repo ('Bin\Preparacao-' + [guid]::NewGuid().ToString('N'))
$demo = Join-Path $stage 'Demo'
$motor = Join-Path $demo 'Firebird'
foreach ($dir in 'Firebird\intl','Firebird\plugins','Data\PDF','Schemas') {
    [IO.Directory]::CreateDirectory((Join-Path $demo $dir)) | Out-Null
}
if (!$ArquivoFirebird) {
    $ArquivoFirebird = Join-Path $stage 'Firebird.zip'
    Invoke-WebRequest 'https://github.com/FirebirdSQL/firebird/releases/download/v3.0.14/Firebird-3.0.14.33856-0-Win32.zip' -OutFile $ArquivoFirebird -UseBasicParsing
}
if ((Get-FileHash -LiteralPath $ArquivoFirebird).Hash -ne 'ce79bdfe00c582590c22d82b6a8261f308e2890de0f53e435d5a6b1588679282') {
    throw 'SHA-256 inesperado no Firebird 3.0.14 Win32.'
}
$origem = Join-Path $stage 'Original'
Expand-Archive -LiteralPath $ArquivoFirebird -DestinationPath $origem
foreach ($file in 'fbclient.dll','firebird.msg','ib_util.dll','icuuc52.dll','icuin52.dll',
    'icudt52.dll','icudt52l.dat','msvcp100.dll','msvcr100.dll','zlib1.dll','plugins\engine12.dll',
    'intl\fbintl.dll','intl\fbintl.conf','IPLicense.txt','IDPLicense.txt','isql.exe') {
    Copy-Item -LiteralPath "$origem\$file" -Destination "$motor\$file"
}
[IO.File]::WriteAllLines("$motor\firebird.conf", [string[]]@('Providers = Engine12',
    'ServerMode = SuperClassic','ExternalFileAccess = None','UdfAccess = None'))
$base = "$demo\Data\ERP_DEMO.FDB"
$script = "$stage\criar.sql"
$sql = @("CREATE DATABASE '$($base.Replace("'","''"))' USER 'SYSDBA' DEFAULT CHARACTER SET UTF8;")
$ultimo = if ($PoC2) {18} else {17}
foreach ($n in 1..$ultimo) {
    $tipo = if ($n -in 4,6,9,11) {'Seeds'} else {'Migrations'}
    $files = @(Get-ChildItem -LiteralPath "$repo\Data\$tipo" -Filter ('{0:00}_*.sql' -f $n) -File)
    if ($files.Count -ne 1) { throw "Script $n ausente ou ambíguo." }
    $text = [IO.File]::ReadAllText($files[0].FullName)
    if ($text -match '(?im)^\s*(CONNECT|DROP DATABASE|CREATE DATABASE|INPUT|SHELL)\b') { throw "Comando externo no script $n" }
    $sql += $text, 'COMMIT;', 'SET AUTODDL ON;'
}
$sql += 'CREATE TABLE ERP_AMBIENTE_DEMO (MARCA VARCHAR(32) PRIMARY KEY);','COMMIT;',
    "INSERT INTO ERP_AMBIENTE_DEMO VALUES ('ERP-DEMO-2.10.1');",'COMMIT;',
    [IO.File]::ReadAllText("$repo\Data\Seeds\CatalogoDemo.sql"),
    [IO.File]::ReadAllText("$repo\Tests\VerificarDemo.sql"),'QUIT;'
[IO.File]::WriteAllLines($script,[string[]]$sql,[Text.UTF8Encoding]::new($false))
$old = $env:FIREBIRD
$oldLock = $env:FIREBIRD_LOCK
try {
    $env:FIREBIRD = $motor
    $env:FIREBIRD_LOCK = $motor
    $resultado = & "$motor\isql.exe" -q -b -ch UTF8 -i $script
    if ($LASTEXITCODE -ne 0 -or !($resultado -match 'ESCRITA_OK') -or !($resultado -match 'DEMO_OK')) { throw 'Falha na criação ou no protocolo local.' }
} finally {
    $env:FIREBIRD = $old
    $env:FIREBIRD_LOCK = $oldLock
}
Remove-Item -LiteralPath "$motor\isql.exe"
foreach ($file in 'libxml2.dll','libxslt.dll','libexslt.dll','libiconv.dll') {
    Copy-Item -LiteralPath "$ACBr\DLLs\LibXml2\x86\$file" -Destination $demo
}
$schemas = "$ACBr\Exemplos\ACBrDFe\Schemas\NFe"
if (!(Test-Path -LiteralPath "$schemas\leiauteNFe_v4.00.xsd")) { throw 'Schemas da NF-e ausentes.' }
Copy-Item -Path "$schemas\*.xsd" -Destination "$demo\Schemas"
if ($ParaPacote) { return $demo }
if ($SomenteTeste) {
    Write-Host 'OK: Firebird Embedded, dados iniciais, escrita e rollback em base isolada.'
    return
}
[IO.Directory]::CreateDirectory($destino) | Out-Null
foreach ($item in Get-ChildItem -LiteralPath $demo) {
    if (Test-Path -LiteralPath (Join-Path $destino $item.Name)) { throw "Destino existente: $($item.Name)" }
}
foreach ($item in Get-ChildItem -LiteralPath $demo) {
    Copy-Item -LiteralPath $item.FullName -Destination $destino -Recurse
}
Write-Host "Base demonstrativa e bibliotecas preparadas em $destino"
