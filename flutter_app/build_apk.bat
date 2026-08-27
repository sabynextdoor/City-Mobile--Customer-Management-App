@echo off
echo ============================================
echo  CITY MOBILE SERVICE - Flutter Build Setup
echo ============================================
echo.

where flutter >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo ERROR: Flutter is not installed or not in PATH.
    echo Download from: https://docs.flutter.dev/get-started/install
    pause
    exit /b 1
)

echo Step 1: Getting dependencies...
call flutter pub get
if %ERRORLEVEL% neq 0 (
    echo ERROR: Failed to get dependencies.
    pause
    exit /b 1
)

echo.
echo Step 2: Checking Android toolchain...
call flutter doctor -v
echo.

echo Step 3: Building APK...
echo This may take a few minutes on first build.
echo.
call flutter build apk --release
if %ERRORLEVEL% neq 0 (
    echo.
    echo Build failed. Trying debug build...
    call flutter build apk --debug
)

if %ERRORLEVEL% equ 0 (
    echo.
    echo ============================================
    echo  BUILD SUCCESSFUL!
    echo ============================================
    echo  APK location: build\app\outputs\flutter-apk\app-release.apk
    echo ============================================
)

pause
