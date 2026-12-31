@echo off
chcp 65001 >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Desfazer-Organizacao.ps1"
echo.
pause
