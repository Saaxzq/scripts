@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo Primeiro, uma previa do que vai ser movido:
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Organizar-Arquivos.ps1" -Simular
echo.
set /p RESP=Quer organizar de verdade? (S/N):
if /I "%RESP%"=="S" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Organizar-Arquivos.ps1"
) else (
    echo Nada foi movido.
)
echo.
pause
