param([Parameter(Mandatory)][string]$Firebird)
$ErrorActionPreference='Stop'
$lab=Join-Path $PSScriptRoot '..\.lab'
if(!(Test-Path "$lab\Pedidos.exe")){throw 'Compile Pedidos.dproj (Win32)'}
if(Get-NetTCPConnection -LocalPort 18303 -State Listen -ErrorAction SilentlyContinue){throw 'Porta 18303 ocupada'}
$db=& "$PSScriptRoot\teste-firebird.ps1" -Isql "$Firebird\isql.exe"
$info=[Diagnostics.ProcessStartInfo]::new((Resolve-Path "$lab\Pedidos.exe").Path)
$info.UseShellExecute=$false
$info.CreateNoWindow=$true
$key=[guid]::NewGuid().ToString('N')
$info.EnvironmentVariables['POC3_TOKEN']=$key
$info.EnvironmentVariables['POC3_DB']=$db
$info.EnvironmentVariables['POC3_FBCLIENT']=(Resolve-Path "$Firebird\fbclient.dll").Path
$info.EnvironmentVariables['POC3_USER']='SYSDBA'
$info.EnvironmentVariables['POC3_PASSWORD']='masterkey'
$p=[Diagnostics.Process]::Start($info)
try{
 for($i=0;$i -lt 40;$i++){
  if($p.HasExited){throw 'API encerrou'}
  if(Get-NetTCPConnection -LocalPort 18303 -OwningProcess $p.Id -LocalAddress 127.0.0.1 -State Listen -ErrorAction SilentlyContinue){break}
  Start-Sleep -Milliseconds 250
 }
 if($i -eq 40){throw 'API nao iniciou'}
 foreach($case in @(@(125,'7000000001',200),@(125,'7000000002',404),@(125,'7000000003',404),@(126,'7000000001',404),@(0,'7000000001',400),@(125,'abc',400),@(125,'7000000001',401))){
  $id,$user,$expected=$case
  $headers=@{'X-Telegram-User-Id'=$user}
  if($expected -ne 401){$headers.Authorization="Bearer $key"}
  $r=Invoke-WebRequest "http://127.0.0.1:18303/api/v1/pedidos/$id/status" -Headers $headers -SkipHttpErrorCheck
  if($r.StatusCode -ne $expected){throw "Esperado $expected, obtido $($r.StatusCode)"}
  if($expected -eq 200){
   $body=$r.Content | ConvertFrom-Json
   if($body.pedido -ne 125 -or $body.situacao -ne 'CONFIRMADO' -or $body.total -ne 1500 -or $body.emissao -ne '2026-12-21'){throw 'Resposta divergente'}
  }
 }
 'API OK'
}finally{if(!$p.HasExited){$p.Kill()};$p.Dispose()}
