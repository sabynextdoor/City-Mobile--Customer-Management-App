@echo off
echo ============================================
echo  CITY MOBILE SERVICE - Project Setup
echo ============================================
echo.
echo This script initializes the Flutter project
echo with all required boilerplate files.
echo.
echo IMPORTANT: Run this ONCE before building.
echo.

where flutter >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo ERROR: Flutter is not installed or not in PATH.
    echo Download Flutter SDK from:
    echo   https://docs.flutter.dev/get-started/install
    echo.
    pause
    exit /b 1
)

echo Step 1: Generating Flutter project boilerplate...
echo (This creates gradle-wrapper.jar and other required files)
echo.
call flutter create --project-name city_mobile_service --org com.citymobile .
if %ERRORLEVEL% neq 0 (
    echo.
    echo WARNING: flutter create had issues. Trying alternative...
    call flutter create .
)

echo.
echo Step 2: Getting dependencies...
call flutter pub get
if %ERRORLEVEL% neq 0 (
    echo ERROR: pub get failed. Check pubspec.yaml.
    pause
    exit /b 1
)

echo.
echo ============================================
echo  SETUP COMPLETE!
echo ============================================
echo.
echo  Next steps:
echo    1. Build APK:    build_apk.bat
echo    2. Or run:       flutter build apk
echo    3. Or run on device: flutter run
echo.
echo  APK output: build\app\outputs\flutter-apk\app-release.apk
echo ============================================
pause
