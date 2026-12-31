#requires -Version 7.2
param([Parameter(Mandatory)][string]$Arquivo,[int]$JanelaTelegram=0)
$ErrorActionPreference='Stop'
$lab=(Resolve-Path "$PSScriptRoot\..\.lab").Path
if($Arquivo -notmatch '^teste-[a-f0-9-]{36}\.fdb$' -or $JanelaTelegram -notin 0,60){throw 'Parametros invalidos'}
$db=Join-Path $lab $Arquivo
if((Get-Item $db).LinkType){throw 'Arquivo deve ser local'}
$fb='C:\Projetos\ERP_Financeiro\Bin\Auditoria\FB'
$proc=Get-Process -Id (Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort 18303 -State Listen).OwningProcess
if($proc.Path -ne "$lab\Pedidos.exe"){throw 'Instancia incorreta'}
$lines="set list on; select USUARIO_ID from POC3_TELEGRAM where CLIENTE_ID=1 and ATIVO=1;" | & "$fb\isql.exe" -q -b -user SYSDBA -password masterkey $db
$ids=[regex]::Matches(($lines -join ' '),'USUARIO_ID\s+(\d+)')
if($ids.Count -ne 1){throw 'Vinculo nao identificado'}
$key=ConvertTo-SecureString (Get-Content "$lab\telegram-local\horse.dpapi" -Raw).Trim()|ConvertFrom-SecureString -AsPlainText
$headers=@{Authorization="Bearer $key";'X-Telegram-User-Id'=$ids[0].Groups[1].Value}
function Consultar([int]$numero,[int]$status,[string]$estado='',[decimal]$valor=0){
 $r=Invoke-WebRequest "http://127.0.0.1:18303/api/v1/pedidos/$numero/status" -Headers $headers -SkipHttpErrorCheck -TimeoutSec 8
 if($r.StatusCode -ne $status){throw "Pedido $numero HTTP $($r.StatusCode), esperado $status"}
 $j=$r.Content | ConvertFrom-Json
 if($status -eq 200){
  if($j.pedido -ne $numero -or $j.situacao -ne $estado -or $j.total -ne $valor){throw "Pedido divergente $numero"}
 }elseif($j.psobject.Properties.Name -ne 'erro' -or !$j.erro){throw 'Resposta indevida'}
 Write-Host "Pedido $numero HTTP $status $estado OK"
 return $r.Content
}
$missing=Consultar 126 404
$denied=Consultar 127 404
if($missing -cne $denied){throw 'Respostas distinguiveis'}
$null=Consultar 128 200 CANCELADO 320
$null=Consultar 129 200 RASCUNHO 89.70
$before=Consultar 125 200 CONFIRMADO 1500
$lock=[IO.File]::Open($db,'Open','Read','None')
try{
 $null=Consultar 125 503
 if($JanelaTelegram){Write-Host 'Envie /pedido 125 agora. Janela de 60 segundos.'; Start-Sleep 60}
}finally{$lock.Dispose()}
$after=Consultar 125 200 CONFIRMADO 1500
if($before -cne $after){throw 'Recuperacao divergente'}
Write-Host 'Recuperacao confirmada'
