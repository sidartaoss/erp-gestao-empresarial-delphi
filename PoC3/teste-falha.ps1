#requires -Version 7.2
param([switch]$Verificar)
$ErrorActionPreference='Stop'
$lab=(Resolve-Path "$PSScriptRoot\..\.lab").Path
$proc=Get-Process -Id (Get-NetTCPConnection -State Listen -LocalAddress 127.0.0.1 -LocalPort 18303).OwningProcess
if($proc.Path -ne "$lab\Pedidos.exe"){throw 'API incorreta'}
$candidatos=@(Get-ChildItem $lab -Filter 'teste-*.fdb' | Where-Object {
 $delta=($proc.StartTime-$_.CreationTime).TotalSeconds
 $delta -ge 0 -and $delta -lt 15
})
if($candidatos.Count -ne 1){throw 'Nao foi possivel identificar a base ativa com seguranca.'}
$tempo=0
if(!$Verificar){
 Read-Host 'Abra o bot. Pressione Enter para iniciar 60 segundos de falha controlada'
 $tempo=60
}
& "$PSScriptRoot\homologar.ps1" -Arquivo $candidatos[0].Name -JanelaTelegram $tempo
if(!$Verificar){Write-Host 'Agora envie /pedido 125 novamente para confirmar a recuperacao.'}
