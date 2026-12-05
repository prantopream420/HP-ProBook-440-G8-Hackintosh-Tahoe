@echo off
title Prepare macOS 26 Tahoe Hackintosh USB (HP ProBook 440 G8)

net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please right-click Prepare-USB.bat and select "Run as administrator".
    pause
    exit /b 1
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Prepare-USB.ps1"
