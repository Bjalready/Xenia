@echo off
title Xenia Canary 3D - Launcher
cd /d "%~dp0"

:: Prefer PowerShell 7 (pwsh) if installed for optimal ANSI 24-bit rendering, fallback to Windows PowerShell
where pwsh >nul 2>&1
if %errorlevel%==0 (
    pwsh -NoProfile -ExecutionPolicy Bypass -File "%~dp0xenia_canary.ps1"
) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0xenia_canary.ps1"
)

if %errorlevel% neq 0 (
    echo.
    echo [ERREUR] Le script PowerShell s'est ferme avec un code d'erreur (%errorlevel%).
    pause
)
