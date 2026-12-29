# Requer Build Demo Win32 da branch atual.
param([switch]$Validar)
$ErrorActionPreference='Stop'
$root=Resolve-Path "$PSScriptRoot\.."
$dest="$root\Bin\PoC2"
$exe="$root\Source\Win32\Demo\ERPFinanceiro.exe"
if(!(Test-Path "$dest\Data\ERP_DEMO.FDB")){throw 'Execute PrepararDemo.ps1 -PoC2'}
if((Get-Item $exe).LastWriteTime -lt (Get-Item "$root\Source\Services\uNotificacaoFiscal.pas").LastWriteTime){throw 'Recompile Demo Win32 no Delphi.'}
# O Windows pode virtualizar LocalAppData para o Codex instalado via MSIX.
$local=[Environment]::GetFolderPath('LocalApplicationData')
$relative='PoC2-n8n\chave-local.txt'
$keyPath=Join-Path $local "Packages\OpenAI.Codex_2p2nqsd0c76g0\LocalCache\Local\$relative"
$origem='cache local do Codex'
if (![IO.File]::Exists($keyPath)) {
    $keyPath=Join-Path $local $relative
    $origem='LocalAppData'
}
if (![IO.File]::Exists($keyPath)) {
    throw 'Chave do webhook ausente no cache do Codex e em LocalAppData.'
}
$chave=[IO.File]::ReadAllText($keyPath).Trim()
if($chave -notmatch '^[0-9a-f]{64}$'){throw 'Chave local invalida'}
if ($Validar) { Write-Output "Base, executavel e formato da chave OK ($origem)"; return }
Copy-Item $exe "$dest\ERPFinanceiro.exe"
$psi=[Diagnostics.ProcessStartInfo]::new("$dest\ERPFinanceiro.exe")
$psi.WorkingDirectory=$dest
$psi.UseShellExecute=$false
$psi.EnvironmentVariables['ERP_POC2_KEY']=$chave
[Diagnostics.Process]::Start($psi) | Select-Object Id
