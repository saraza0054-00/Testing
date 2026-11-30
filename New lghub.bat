@echo off
setlocal
title LGHUB Repair

set "LGDIR=C:\Program Files\LGHUB"
set "DISABLED=%LGDIR%\lghub_updater.exe.disabled"
set "ENABLED=%LGDIR%\lghub_updater.exe"

:: --- Require admin (Program Files needs it) ---
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo Requesting administrator rights...
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

:: --- Scan for LGHUB folder ---
if not exist "%LGDIR%\" (
    echo LGHUB folder not found at "%LGDIR%".
    pause
    exit /b 1
)

:: --- Rename updater first ---
if exist "%ENABLED%" (
    echo Renaming lghub_updater.exe...
    ren "%ENABLED%" "lghub_updater.exe.disabled"
)

:: --- Look for the disabled updater ---
if not exist "%DISABLED%" (
    echo lghub_updater.exe.disabled not found in "%LGDIR%".
    pause
    exit /b 1
)

echo Found lghub_updater.exe.disabled

:: --- Kill all LGHUB processes ---
echo Stopping LGHUB processes...
taskkill /f /im lghub.exe >nul 2>&1
taskkill /f /im lghub_agent.exe >nul 2>&1
taskkill /f /im lghub_updater.exe >nul 2>&1
taskkill /f /im lghub_system_tray.exe >nul 2>&1
timeout /t 2 /nobreak >nul

:: --- Re-enable the updater ---
if exist "%ENABLED%" del /f /q "%ENABLED%"
ren "%DISABLED%" "lghub_updater.exe"
if not exist "%ENABLED%" (
    echo Failed to rename lghub_updater.exe.disabled
    pause
    exit /b 1
)
echo Renamed to lghub_updater.exe

:: --- Launch LGHUB and the agent ---
echo Starting LGHUB...
start "" "%LGDIR%\lghub.exe"
start "" "%LGDIR%\lghub_agent.exe"

:: Give it a moment to start up before disabling the updater again
timeout /t 10 /nobreak >nul

:: --- Disable the updater again ---
taskkill /f /im lghub_updater.exe >nul 2>&1
timeout /t 1 /nobreak >nul
ren "%ENABLED%" "lghub_updater.exe.disabled"
if exist "%DISABLED%" (
    echo Renamed back to lghub_updater.exe.disabled
) else (
    echo Warning: could not rename updater back to .disabled
    pause
    exit /b 1
)

echo.
echo Complete
timeout /t 3 /nobreak >nul
exit