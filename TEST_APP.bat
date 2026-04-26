@echo off
echo ========================================
echo VibeStream Mobile Testing Script
echo ========================================
echo.

echo [1/6] Checking Flutter installation...
flutter --version
if %errorlevel% neq 0 (
    echo ERROR: Flutter not found!
    pause
    exit /b 1
)
echo ✓ Flutter is installed
echo.

echo [2/6] Checking connected devices...
flutter devices
if %errorlevel% neq 0 (
    echo ERROR: No devices found!
    echo Please connect your phone via USB and enable USB debugging.
    pause
    exit /b 1
)
echo ✓ Device(s) found
echo.

echo [3/6] Cleaning previous build...
cd /d "%~dp0"
flutter clean
echo ✓ Clean complete
echo.

echo [4/6] Getting dependencies...
flutter pub get
if %errorlevel% neq 0 (
    echo ERROR: Failed to get dependencies!
    pause
    exit /b 1
)
echo ✓ Dependencies installed
echo.

echo [5/6] Running tests...
flutter test test/audio_test.dart
if %errorlevel% neq 0 (
    echo WARNING: Some tests failed, but continuing...
)
echo ✓ Tests complete
echo.

echo [6/6] Building and running on device...
echo This will take a few minutes...
echo.
flutter run
if %errorlevel% neq 0 (
    echo ERROR: Failed to run app!
    pause
    exit /b 1
)

echo.
echo ========================================
echo Testing complete!
echo ========================================
echo.
echo What to test:
echo 1. Splash screen animation
echo 2. No login screen
echo 3. Search for songs on YouTube
echo 4. Play local and YouTube audio
echo 5. Test all player controls
echo.
echo See MOBILE_TESTING_GUIDE.md for detailed testing steps.
echo.
pause
