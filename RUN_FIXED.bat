@echo off
echo ========================================
echo VibeStream - Running Fixed Version
echo ========================================
echo.
echo Errors have been fixed!
echo Running your app now...
echo.

cd /d "%~dp0"

echo Cleaning previous build...
flutter clean

echo Getting dependencies...
flutter pub get

echo.
echo Starting app in Chrome...
echo This may take 1-2 minutes on first run...
echo.

flutter run -d chrome

pause
