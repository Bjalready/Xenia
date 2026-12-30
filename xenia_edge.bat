@echo off
title Xenia Edge 3D - Mode Performance
cd /d "%~dp0"

:: Active le mode Performances elevees de Windows
powercfg /setactive 8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c >nul 2>&1

:: Force le mode portable de Xenia
if not exist "%~dp0portable.txt" type nul > "%~dp0portable.txt"

:: Lance PowerShell directement dans cette fenetre en priorite haute
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0xenia_edge.ps1"
