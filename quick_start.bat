@echo off
setlocal enabledelayedexpansion

echo.
echo ========================================
echo    Flexlink Quick Start (Windows)
echo ========================================
echo.

REM Check if PowerShell execution policy allows scripts
powershell -Command "Get-ExecutionPolicy" > temp_policy.txt
set /p current_policy=<temp_policy.txt
del temp_policy.txt

if "%current_policy%"=="Restricted" (
    echo WARNING: PowerShell execution policy is Restricted.
    echo This might prevent the testing script from running.
    echo.
    echo To fix this, run PowerShell as Administrator and execute:
    echo Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
    echo.
    pause
)

echo Choose your testing option:
echo.
echo 1. Test everything (Backend + React + Flutter)
echo 2. Test React web app only
echo 3. Test Flutter mobile app only
echo 4. Test backend API only
echo 5. Install Flutter SDK
echo 6. Run tests only
echo.

set /p choice="Enter your choice (1-6): "

if "%choice%"=="1" (
    echo Starting all applications...
    powershell -ExecutionPolicy Bypass -File "test_local_apps.ps1" -Mode "all"
) else if "%choice%"=="2" (
    echo Starting React web app...
    powershell -ExecutionPolicy Bypass -File "test_local_apps.ps1" -Mode "react"
) else if "%choice%"=="3" (
    echo Starting Flutter mobile app...
    powershell -ExecutionPolicy Bypass -File "test_local_apps.ps1" -Mode "flutter"
) else if "%choice%"=="4" (
    echo Starting backend API...
    powershell -ExecutionPolicy Bypass -File "test_local_apps.ps1" -Mode "backend"
) else if "%choice%"=="5" (
    echo Installing Flutter SDK...
    powershell -ExecutionPolicy Bypass -Command "& { Invoke-WebRequest -Uri 'https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip' -OutFile 'flutter.zip'; Expand-Archive -Path 'flutter.zip' -DestinationPath '%USERPROFILE%'; Remove-Item 'flutter.zip' }"
    echo Flutter SDK installed to %USERPROFILE%\flutter
    echo Add %USERPROFILE%\flutter\bin to your PATH environment variable
    pause
) else if "%choice%"=="6" (
    echo Running tests...
    powershell -ExecutionPolicy Bypass -File "test_local_apps.ps1" -Mode "backend" --test
) else (
    echo Invalid choice. Please run the script again.
    pause
    exit /b 1
)

echo.
echo Script execution completed.
pause