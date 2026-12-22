[CmdletBinding()]
param([string]$Firebird = "$env:ProgramFiles\Firebird\Firebird_3_0")
$ErrorActionPreference = 'Stop'
$Firebird = (Resolve-Path -LiteralPath $Firebird).Path
foreach ($item in 'isql.exe','fbclient.dll','plugins\engine12.dll') {
    if (!(Test-Path -LiteralPath (Join-Path $Firebird $item))) { throw "Firebird 3 x64 incompleto: $item" }
}
$dir = Join-Path $PSScriptRoot 'Win64\Firebird'
[IO.Directory]::CreateDirectory($dir) | Out-Null
$run = [guid]::NewGuid().ToString('N')
$runtime = Join-Path $dir "Engine-$run"
foreach ($sub in 'plugins','intl') {
    [IO.Directory]::CreateDirectory((Join-Path $runtime $sub)) | Out-Null
}
foreach ($pattern in 'isql.exe','fbclient.dll','firebird.msg','ib_util.dll','icu*','msvc*.dll','plugins\engine12.dll','intl\*') {
    Copy-Item -Path (Join-Path $Firebird $pattern) -Destination ([IO.Path]::Combine($runtime, [string](Split-Path $pattern -Parent)))
}
[IO.File]::WriteAllText((Join-Path $runtime 'firebird.conf'), "Providers = Engine12`r`nServerMode = SuperClassic`r`nIpcName = ERP_$run`r`n")
$Firebird = $runtime
$base = Join-Path $dir "Modelo-$run.fdb"
$script = Join-Path $dir "Criar-$run.sql"
$utf8 = [Text.UTF8Encoding]::new($false)
$sql = @("CREATE DATABASE '$($base.Replace("'","''"))' USER 'SYSDBA' DEFAULT CHARACTER SET UTF8;")
foreach ($file in 'Migrations/01_ESTRUTURA_INICIAL','Migrations/02_CADASTROS','Migrations/03_ENDERECOS',
    'Seeds/04_DOCUMENTOS_DEMO','Migrations/05_PRODUTOS_TRIBUTACAO','Seeds/06_PRODUTOS_TRIBUTACAO_DEMO',
    'Migrations/07_PEDIDOS_VENDA','Migrations/08_SITUACAO_PEDIDOS','Migrations/10_MODULO_FISCAL','Migrations/12_VALIDACOES_FISCAIS','Migrations/13_PEDIDO_FINANCEIRO','Migrations/14_MOVIMENTOS_FINANCEIROS','Migrations/15_BAIXAS_PARCIAIS','Migrations/16_STATUS_ESTORNO','Migrations/17_LANCAMENTOS_MANUAIS') {
    $text = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "../Data/$file.sql"))
    if ($text -match '(?im)^\s*(CONNECT|DROP DATABASE|CREATE DATABASE|INPUT|SHELL)\b') { throw "Comando externo em $file" }
    $sql += $text, 'COMMIT;', 'SET AUTODDL ON;'
}
$sql += 'CREATE TABLE ERP_DUNITX (TOKEN CHAR(32) NOT NULL);','COMMIT;', "INSERT INTO ERP_DUNITX VALUES ('$run');",
    "INSERT INTO PESSOAS (NOME_RAZAO,CPF_CNPJ,TIPO) VALUES ('EMPRESA TESTE','11222333000181','E');",
    'COMMIT;', 'SELECT TOKEN FROM ERP_DUNITX;', 'QUIT;'
[IO.File]::WriteAllLines($script, [string[]]$sql, $utf8)
$previousLock = $env:FIREBIRD_LOCK
$old = $env:FIREBIRD
try {
    $env:FIREBIRD_LOCK = $Firebird
    $env:FIREBIRD = $Firebird
    & "$Firebird\isql.exe" -q -b -ch UTF8 -i $script
    if ($LASTEXITCODE -ne 0 -or !(Test-Path -LiteralPath $base)) { throw 'Falha ao montar a base de teste.' }
    [IO.File]::WriteAllLines((Join-Path $dir 'ambiente.txt'), [string[]]@($run), $utf8)
    Write-Host "Modelo exclusivo criado em $base"
} finally {
    $env:FIREBIRD_LOCK = $previousLock
    $env:FIREBIRD = $old
    Remove-Item -LiteralPath $script
}
