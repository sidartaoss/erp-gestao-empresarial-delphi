$ErrorActionPreference='Stop'
$root=Resolve-Path "$PSScriptRoot\.."
$fb="$root\Tests\Win64\Firebird"
$id=(Get-Content "$fb\ambiente.txt" -First 1).Trim()
if($id -notmatch '^[a-f0-9]{32}$'){throw 'PrepararIntegracao.ps1'}
$motor="$fb\Engine-$id"
$db="$fb\Check-$([guid]::NewGuid()).fdb"
Copy-Item "$fb\MODELO-$id.FDB" $db
$prev=$env:FIREBIRD
$env:FIREBIRD=$motor
function ExecutarSQL([string]$sql){
 $result=@("connect '$db' user 'SYSDBA';","set list on;", $sql,"quit;") | & "$motor\isql.exe" -q -b -ch UTF8 2>&1
 if($LASTEXITCODE){throw ($result -join ' ')}
 $result
}
try {
 $null=ExecutarSQL (Get-Content "$root\Data\Migrations\18_OUTBOX_DEMO.sql" -Raw)
 $null=ExecutarSQL "insert into pedidos_venda(cliente_id) select first 1 id from pessoas where tipo='C'; commit;"
 $insert="insert into fiscal_testes(pedido_id,emitente_id,tipo,codigo,detalhe) select first 1 id,cliente_id,'SIMULACAO',539,'teste' from pedidos_venda;"
 $out=ExecutarSQL "$insert rollback; insert into fiscal_testes(pedido_id,emitente_id,tipo,detalhe) select first 1 id,cliente_id,'PDF_DEMO','teste' from pedidos_venda; commit; select count(*) as total from integracao_eventos;"
 if(!($out -match '^TOTAL\s+0$')){throw 'Rollback ou filtro PDF'}
 'OK rollback e filtro PDF'
 $url='http://127.0.0.1:5678/webhook/poc2-fiscal'
 $headers=@{'X-PoC2-Key'=(Get-Content "$env:LOCALAPPDATA\PoC2-n8n\chave-local.txt" -Raw).Trim()}
 function Enviar($json,$auth=$headers){
   Invoke-WebRequest -Uri $url -Method Post -ContentType application/json -Body $json -Headers $auth -SkipHttpErrorCheck -MaximumRedirection 0 -TimeoutSec 30
 }
 foreach($codigo in 203,204,539){
  $stmt=$insert.Replace('539',"$codigo")
  $out=ExecutarSQL "$stmt commit; select payload_json from integracao_eventos where status='PENDENTE';"
  $json=($out -match '^PAYLOAD_JSON\s+') -replace '^PAYLOAD_JSON\s+',''
  if(@($json).Count -ne 1){throw 'Fila divergente'}
  $json=[string]$json
  $e=$json|ConvertFrom-Json
  $u=[guid]::Parse($e.eventoId).ToString().ToUpperInvariant()
  if($codigo -eq 203){
   $s=(Enviar $json @{}).StatusCode
   if($s -notin 401,403){throw "Sem chave HTTP $s"}
   "OK sem chave HTTP $s"
   if((Enviar $json.Replace('203}','999}')).StatusCode -ne 400){throw 'Codigo inesperado'}
   'OK rejeita codigo invalido'
  }
  foreach($dup in $false,$true){
    $r=Enviar $json
    $a=$r.Content|ConvertFrom-Json
    if($r.StatusCode -ne 200 -or $a.eventoId -ne $u -or $a.duplicado -ne $dup -or $a.mensagem -notmatch "$codigo"){throw "Resposta divergente $($r.StatusCode) $($r.Content)"}
    "OK $codigo HTTP 200 duplicado=$dup"
    Start-Sleep -Milliseconds 600
  }
  $out=ExecutarSQL "execute procedure POC2_RESULTADO('$u',''); commit; select status from integracao_eventos where evento_id='$u';"
  if(!($out -match '^STATUS\s+ENVIADO')){throw 'ACK'}
 }
 $out=ExecutarSQL "$insert commit; select evento_id from integracao_eventos where status='PENDENTE';"
 $u=[guid]::Parse([string](($out -match '^EVENTO_ID\s+') -replace '^EVENTO_ID\s+','')).ToString().ToUpperInvariant()
 $sql=("execute procedure POC2_RESULTADO('$u','HTTP 503'); " * 5)
 $out=ExecutarSQL "$sql commit; select count(*) as falhas from integracao_eventos where status='ERRO' and tentativas=5 and proxima_tentativa is null;"
 if(!($out -match '^FALHAS\s+1')){throw 'Limite'}
 'OK limite de 5 falhas simuladas'
} finally {
 $env:FIREBIRD=$prev
 Remove-Item -LiteralPath $db
}
