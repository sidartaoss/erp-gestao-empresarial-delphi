#requires -Version 7.2
param([switch]$Verificar,[switch]$UsarAtivo)
$ErrorActionPreference='Stop'
$lab=(Resolve-Path "$PSScriptRoot\..\.lab").Path
$fb='C:\Projetos\ERP_Financeiro\Bin\Auditoria\FB'
$n="$env:LOCALAPPDATA\PoC2-n8n"
$node="$lab\node24\node.exe"
if(![IO.File]::Exists($node)){
 $node="$n\runtime\node_modules\node\bin\node.exe"
}
$cli="$n\node_modules\n8n\bin\n8n"
$profileDir="$lab\telegram-local"
foreach($file in $node,$cli,"$fb\isql.exe","$lab\Pedidos.exe","$PSScriptRoot\pedidos.json"){
 if(!(Test-Path -LiteralPath $file)){throw "Ausente: $file"}
}
$ports=if($UsarAtivo){18303}else{18303,18308,18309}
if(Get-NetTCPConnection -State Listen -LocalPort $ports -ErrorAction SilentlyContinue){throw 'Uma porta do laboratorio esta ocupada.'}
New-Item -ItemType Directory -Force $profileDir | Out-Null
function LocalKey($name){
 $file="$profileDir\$name.dpapi"
 if(!(Test-Path $file)){
  [guid]::NewGuid().ToString('N') | ConvertTo-SecureString -AsPlainText -Force | ConvertFrom-SecureString | Set-Content $file
 }
 ConvertTo-SecureString (Get-Content $file -Raw).Trim() | ConvertFrom-SecureString -AsPlainText
}
$key=LocalKey 'horse'
$hook=LocalKey 'entrada'
function BotCall($method,$payload){
 try{
  $r=Invoke-RestMethod -Uri "https://api.telegram.org/bot$token/$method" -Method Post -Body ($payload|ConvertTo-Json -Compress) -ContentType application/json -TimeoutSec 35 -MaximumRedirection 0
  if(!$r.ok){throw 'Erro'}
  return $r.result
 }catch{throw 'Falha no Telegram. Confira token, rede e se existe outro consumidor.'}
}
$info=[Diagnostics.ProcessStartInfo]::new($node)
$info.UseShellExecute=$false
$info.RedirectStandardInput=$true
$info.CreateNoWindow=$true
$info.WorkingDirectory=$profileDir
$info.ArgumentList.Add($cli)
$info.ArgumentList.Add('start')
$info.Environment['PATH']="$(Split-Path $node);$env:PATH"
foreach($name in @($info.Environment.Keys)){
 if($name -match '^(N8N_|DB_|WEBHOOK_URL|EXECUTIONS_|QUEUE_|POC3_)'){$info.Environment.Remove($name)|Out-Null}
}
$opts=@{N8N_USER_FOLDER=$profileDir;N8N_PORT='18308';N8N_RUNNERS_BROKER_PORT='18309';N8N_LISTEN_ADDRESS='127.0.0.1';N8N_HOST='localhost';N8N_PROTOCOL='http';N8N_DIAGNOSTICS_ENABLED='false';N8N_VERSION_NOTIFICATIONS_ENABLED='false';N8N_TEMPLATES_ENABLED='false'}
foreach($k in $opts.Keys){$info.Environment[$k]=$opts[$k]}
function Test-Poc3Runner($url,$headers,$log){
 # Sonda vazia encerra em Validar, antes de consultar ou enviar mensagens.
 $before=@(Get-Content $log -Tail 200 | ForEach-Object {($_ | ConvertFrom-Json -ErrorAction SilentlyContinue).payload.executionId})
 Invoke-RestMethod $url -Method Post -Body '{}' -Headers $headers -ContentType application/json -MaximumRedirection 0 -TimeoutSec 10 | Out-Null
 for($i=0;$i -lt 40;$i++){
  Start-Sleep -Milliseconds 500
  $events=Get-Content $log -Tail 200 | ForEach-Object {$_ | ConvertFrom-Json -ErrorAction SilentlyContinue} | Where-Object {
   $_.payload.executionId -and $_.payload.executionId -notin $before -and $_.payload.workflowName -eq 'PoC 3 | Consulta privada de pedidos'
  }
  foreach($done in ($events | Where-Object eventName -eq 'n8n.workflow.success')){
   $id=$done.payload.executionId
   $steps=$events | Where-Object {$_.payload.executionId -eq $id -and $_.eventName -eq 'n8n.node.finished'}
   if($steps.payload.nodeName -contains 'Validar' -and $steps.payload.nodeName -notcontains 'Comando'){
    Write-Host "JavaScript OK - Validar concluido (execucao $id)"
    return $true
   }
  }
 }
 return $false
}

function Clear-PocClipboard {
 try{
  $clip=Get-Clipboard -Raw
  if($clip -ceq $hook -or $clip -ceq "Bearer $key"){Set-Clipboard -Value ''}
 }catch{Write-Warning 'Confira a area de transferencia.'}
}
$api=$null
if($UsarAtivo){
 $listener=Get-NetTCPConnection -State Listen -LocalAddress 127.0.0.1 -LocalPort 18308 -ErrorAction Stop
 $engine=Get-Process -Id $listener.OwningProcess
 if($engine.Path -ne $node){throw 'Verifique a instancia da PoC 3'}
}else{
 $engine=[Diagnostics.Process]::Start($info)
}
try{
 $ready=$false
 for($i=0;$i -lt 180;$i++){
  if($engine.HasExited){throw 'n8n encerrou'}
  try{$ready=(Invoke-WebRequest 'http://127.0.0.1:18308/healthz/readiness' -TimeoutSec 2).StatusCode -eq 200}catch{}
  if($ready){break}
  Start-Sleep 1
 }
 if($ready -and !$UsarAtivo){Start-Sleep -Seconds 7}
 if(!$ready){throw 'n8n indisponivel'}
 Write-Host 'n8n pronto em http://localhost:18308'
 if($Verificar){return}
 $routeFile=Join-Path $profileDir 'webhook-path.txt'
 while($true){
  $op=Read-Host '1 copiar segredo de entrada | 2 copiar Bearer da API | 3 iniciar teste | 0 sair'
  if($op -eq '1'){Set-Clipboard $hook}
  if($op -eq '2'){Set-Clipboard "Bearer $key"}
  if($op -eq '0'){return}
  if($op -ne '3'){continue}
  Clear-PocClipboard
  $path='poc3-pedidos'
  if(Test-Path $routeFile){$path=(Get-Content $routeFile -Raw).Trim()}
  if($path -notmatch '^[a-zA-Z0-9_-]+$'){Write-Warning 'Path invalido';continue}
  $url="http://127.0.0.1:18308/webhook/$path"
  $headers=@{'X-Telegram-Bot-Api-Secret-Token'=$hook}
  try{
   $probe=Invoke-WebRequest $url -Method Post -Body '{}' -ContentType application/json -SkipHttpErrorCheck -MaximumRedirection 0
   if($probe.StatusCode -eq 404){Write-Warning "Confira Publish e o Path do webhook em $routeFile";continue}
   if($probe.StatusCode -notin 401,403){Write-Warning "Verifique Header Auth. HTTP $($probe.StatusCode)";continue}
   if(!(Test-Poc3Runner $url $headers "$profileDir\.n8n\n8nEventLog.log")){
    Write-Warning 'Sem confirmacao de Validar em 20s. Confira o runner e tente 3 novamente.'
    continue
   }
   break
  }catch{Write-Warning 'Falha ao validar o webhook. Confira o segredo de entrada.';continue}
 }
 $bot=(Read-Host 'Username do bot da PoC 3, sem @').Trim()
 if($bot -ne 'SidartaERPConsultaPedidosBot'){throw 'Use apenas SidartaERPConsultaPedidosBot neste laboratorio'}
 $token=Read-Host 'Token do NOVO bot (oculto)' -MaskInput
 if($token -notmatch '^\d+:[\w-]+$'){throw 'Formato de token invalido'}
 if((BotCall getMe @{}).username -ne $bot){throw 'Bot divergente'}
 if((BotCall getWebhookInfo @{}).url){throw 'Bot ja tem webhook. Nenhuma configuracao alterada.'}
 $code=[guid]::NewGuid().ToString('N').Substring(0,16)
 Write-Host "Envie no privado a @$bot em ate 3 minutos: /start $code"
 $offset=0
 $uid=0L
 $limit=(Get-Date).AddMinutes(3)
 while(!$engine.HasExited){
  if(!$uid -and (Get-Date) -gt $limit){throw 'Codigo expirado'}
  foreach($u in (BotCall getUpdates @{timeout=12;offset=$offset;allowed_updates=@('message')})){
   $offset=[long]$u.update_id+1
   $m=$u.message
   if(!$m -or $m.chat.type -ne 'private' -or $m.from.is_bot -or $m.from.id -ne $m.chat.id){continue}
   if(!$uid){
    if((Get-Date) -gt $limit){throw 'Codigo expirado'}
    if($m.text -cne "/start $code"){continue}
    $uid=[long]$m.from.id
    if($uid -le 0){throw 'ID invalido'}
    $db=& "$PSScriptRoot\teste-firebird.ps1" -Isql "$fb\isql.exe"
    "DELETE FROM POC3_TELEGRAM; INSERT INTO POC3_TELEGRAM VALUES ($uid,1,1); COMMIT;" | & "$fb\isql.exe" -b -q -user SYSDBA -password masterkey $db | Out-Null
    if($LASTEXITCODE){throw 'Vinculo nao cadastrado'}
    $a=[Diagnostics.ProcessStartInfo]::new("$lab\Pedidos.exe")
    $a.UseShellExecute=$false
    $a.CreateNoWindow=$true
    $a.Environment['POC3_TOKEN']=$key
    $a.Environment['POC3_DB']=$db
    $a.Environment['POC3_FBCLIENT']="$fb\fbclient.dll"
    $a.Environment['POC3_USER']='SYSDBA'
    $a.Environment['POC3_PASSWORD']='masterkey'
    $api=[Diagnostics.Process]::Start($a)
    Start-Sleep 2
    if($api.HasExited){throw 'API encerrou'}
    $order=Invoke-RestMethod 'http://127.0.0.1:18303/api/v1/pedidos/125/status' -Headers @{Authorization="Bearer $key";'X-Telegram-User-Id'="$uid"}
    if($order.pedido -ne 125){throw 'Falha na consulta'}
    Write-Host 'Vinculo pronto. Envie /pedido 125. Ctrl+C encerra o laboratorio.'
    continue
   }
   if($uid -eq $m.from.id -and $m.text -match '^/pedido( |$)'){
    Invoke-RestMethod $url -Method Post -Headers $headers -Body ($u|ConvertTo-Json -Depth 20 -Compress) -ContentType 'application/json; charset=utf-8'|Out-Null
    Write-Host 'Consulta encaminhada ao n8n. Confira a resposta no Telegram.'
   }
  }
 }
}finally{
 if($UsarAtivo){$engine=$null}
 Clear-PocClipboard
 foreach($p in $api,$engine){if($p){if(!$p.HasExited){$p.Kill($true);$p.WaitForExit()};$p.Dispose()}}
}
