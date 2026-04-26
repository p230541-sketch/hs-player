@echo off
echo ========================================
echo    VibeStream - Release Build Script
echo ========================================
echo.

echo [1/4] Cleaning previous builds...
flutter clean
echo.

echo [2/4] Getting dependencies...
flutter pub get
echo.

echo [3/4] Building release APK...
flutter build apk --release
echo.

echo [4/4] Build complete!
echo.
echo ========================================
echo    Build Results:
echo ========================================
echo APK Location: build\app\outputs\flutter-apk\app-release.apk
echo APK Size: 
dir build\app\outputs\flutter-apk\app-release.apk | findstr "app-release.apk"
echo.
echo ========================================
echo    Ready for deployment! 🚀
echo ========================================
echo.
echo Next steps:
echo 1. Test the APK on an Android device
echo 2. Upload to Google Play Store
echo 3. Share with users
echo.
pause