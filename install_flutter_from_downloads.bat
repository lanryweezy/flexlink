@echo off
echo.
echo ==========================================
echo    Installing Flutter from Downloads
echo ==========================================
echo.

echo Searching for Flutter in Downloads folder...
set DOWNLOADS_DIR=C:\Users\lanry\Downloads
set FLUTTER_INSTALL_DIR=C:\flutter

echo Looking for Flutter zip files in %DOWNLOADS_DIR%...

REM Look for Flutter zip file
for %%f in ("%DOWNLOADS_DIR%\*flutter*.zip") do (
    echo Found Flutter file: %%f
    set FLUTTER_ZIP=%%f
    goto :found
)

echo No Flutter zip file found in Downloads folder.
echo Please make sure you have downloaded Flutter SDK to your Downloads folder.
echo Download from: https://docs.flutter.dev/get-started/install/windows
pause
exit /b 1

:found
echo.
echo Found Flutter zip: %FLUTTER_ZIP%
echo Installing Flutter to: %FLUTTER_INSTALL_DIR%
echo.

REM Create Flutter directory
if exist "%FLUTTER_INSTALL_DIR%" (
    echo Removing existing Flutter installation...
    rmdir /s /q "%FLUTTER_INSTALL_DIR%"
)

echo Creating Flutter directory...
mkdir "%FLUTTER_INSTALL_DIR%"

echo Extracting Flutter SDK...
powershell -Command "Expand-Archive -Path '%FLUTTER_ZIP%' -DestinationPath 'C:\' -Force"

if not exist "%FLUTTER_INSTALL_DIR%\bin\flutter.bat" (
    echo Flutter extraction failed!
    echo Please extract manually:
    echo 1. Right-click on %FLUTTER_ZIP%
    echo 2. Select "Extract All"
    echo 3. Extract to C:\ (not C:\flutter)
    pause
    exit /b 1
)

echo.
echo Flutter extracted successfully!
echo.

REM Add Flutter to PATH
echo Adding Flutter to system PATH...
powershell -Command "& {$currentPath = [Environment]::GetEnvironmentVariable('PATH', 'User'); if ($currentPath -notlike '*C:\flutter\bin*') {[Environment]::SetEnvironmentVariable('PATH', $currentPath + ';C:\flutter\bin', 'User')}}"

REM Also add to current session PATH
set PATH=C:\flutter\bin;%PATH%

echo.
echo Running Flutter doctor...
C:\flutter\bin\flutter.bat doctor

echo.
echo ==========================================
echo Flutter Installation Complete!
echo ==========================================
echo.
echo Flutter is installed at: C:\flutter
echo Flutter has been added to your PATH
echo.
echo IMPORTANT: Close and reopen your terminal for PATH changes to take effect.
echo.
echo To test Flutter in your project:
echo 1. Close this terminal
echo 2. Open a new terminal
echo 3. cd "c:\Users\lanry\Desktop\flexlink"
echo 4. flutter pub get
echo 5. flutter run
echo.

pause