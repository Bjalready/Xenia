@echo off
title Xenia Edge 3D - Mode Performance

:: Active le mode Performances elevees de Windows
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1

:: Se place dans le dossier du script
cd /d "%~dp0"

:: Lance PowerShell en priorite haute pour accelerer le processus enfant (Xenia)
start /high /wait powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Xenia_edge.ps1"

if %errorlevel% neq 0 (
    echo.
    echo [ERREUR] Code d'erreur : %errorlevel%
    pause
)
