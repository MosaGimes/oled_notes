@echo off
setlocal enabledelayedexpansion

echo ============================================
echo   OLED Notes - Windows EXE & Setup Builder
echo ============================================

where flutter >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Flutter SDK not found in PATH.
    echo Install Flutter: https://docs.flutter.dev/get-started/install/windows
    pause
    exit /b 1
)

if not exist "windows\runner\main.cpp" (
    echo [1/4] Generating missing Windows runner boilerplate...
    call flutter create --platforms=windows --org com.example .
) else (
    echo [1/4] Windows runner already present.
)

echo [2/4] Fetching Flutter dependencies...
call flutter pub get
if errorlevel 1 (
    echo [ERROR] flutter pub get failed.
    pause
    exit /b 1
)

echo [3/4] Compiling Release Windows EXE...
call flutter build windows --release
if errorlevel 1 (
    echo [ERROR] Release build failed. Ensure Visual Studio 2022
    echo         "Desktop development with C++" workload is installed.
    pause
    exit /b 1
)

echo.
echo [SUCCESS] Portable executable ready at:
echo   build\windows\x64\runner\Release\oled_notes.exe
echo.

where iscc >nul 2>nul
if errorlevel 1 (
    echo [4/4] Inno Setup (iscc.exe) not found. Skipping installer creation.
    echo       To build OLED_Notes_Setup.exe, install Inno Setup 6 and run:
    echo         iscc installer\oled_notes.iss
) else (
    echo [4/4] Building OLED_Notes_Setup.exe with Inno Setup...
    iscc installer\oled_notes.iss
    echo [SUCCESS] Setup installer ready at:
    echo   dist\OLED_Notes_Setup.exe
)

pause
