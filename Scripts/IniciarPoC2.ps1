# Requer Build Demo Win32 da branch atual.
$ErrorActionPreference='Stop'
$root=Resolve-Path "$PSScriptRoot\.."
$dest="$root\Bin\PoC2"
$exe="$root\Source\Win32\Demo\ERPFinanceiro.exe"
if(!(Test-Path "$dest\Data\ERP_DEMO.FDB")){throw 'Execute PrepararDemo.ps1 -PoC2'}
if((Get-Item $exe).LastWriteTime -lt (Get-Item "$root\Source\Services\uNotificacaoFiscal.pas").LastWriteTime){throw 'Recompile Demo Win32 no Delphi.'}
$chave=(Get-Content "$env:LOCALAPPDATA\PoC2-n8n\chave-local.txt" -Raw).Trim()
if($chave -notmatch '^[0-9a-f]{64}$'){throw 'Chave local invalida'}
Copy-Item $exe "$dest\ERPFinanceiro.exe"
$psi=[Diagnostics.ProcessStartInfo]::new("$dest\ERPFinanceiro.exe")
$psi.WorkingDirectory=$dest
$psi.UseShellExecute=$false
$psi.EnvironmentVariables['ERP_POC2_KEY']=$chave
[Diagnostics.Process]::Start($psi) | Select-Object Id
