@echo off
cd /d "%~dp0"
setlocal
set "PWSH=pwsh.exe"
where pwsh.exe >nul 2>&1 || set "PWSH=%USERPROFILE%\.cache\codex-runtimes\codex-primary-runtime\dependencies\native\powershell\pwsh.exe"
"%PWSH%" -NoProfile -File "%~dp0teste-falha.ps1" %1
if /I not "%~1"=="-Verificar" pause
