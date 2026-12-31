param([switch]$SomenteDependencias)
$ErrorActionPreference='Stop'
$lab=Join-Path $PSScriptRoot '..\.lab'
$rad='C:\Program Files (x86)\Embarcadero\Studio\37.0'
$pin='aa8f0d07cf464efdc1724bc7342a82ea20483733'
New-Item -Force -ItemType Directory $lab | Out-Null
if (!(Test-Path "$lab\horse")) {git clone https://github.com/HashLoad/horse.git "$lab\horse"; git -C "$lab\horse" checkout --detach $pin}
if ((git -C "$lab\horse" rev-parse HEAD) -ne $pin) {throw 'Revisao Horse incorreta'}
if($SomenteDependencias){return}
& "$rad\bin\dcc32.exe" -Q -B "-E$lab" "-N0$lab" "-U$lab\horse\src;$rad\lib\win32\release" "-NSSystem;System.Win;Winapi;Data;Web;Xml;Vcl;Vcl.Imaging;Datasnap" "$PSScriptRoot\Pedidos.dpr"
if($LASTEXITCODE){throw 'Erro de compilacao'}
