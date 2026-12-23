@echo off
setlocal

if not exist "%~dp0scripts\generate-report.ps1" (
    echo BatteryHealthApp error: scripts\generate-report.ps1 was not found.
    echo Please extract the entire ZIP archive before running BatteryHealth.bat.
    echo.
    pause
    exit /b 1
)

set "PS_EXE=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS_EXE%" set "PS_EXE=powershell.exe"

rem Launch report generator hidden in the background and exit immediately
start "" /MIN "%PS_EXE%" -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0scripts\generate-report.ps1" -BaseDir "%~dp0."
exit /b 0
