@echo off
echo ========================================
echo VibeStream Mobile Deployment
echo ========================================
echo.

echo Checking for connected devices...
flutter devices
echo.

echo ========================================
echo Choose deployment method:
echo ========================================
echo 1. Run on connected phone (fastest)
echo 2. Build APK only
echo 3. Build APK and open folder
echo 4. Check phone connection
echo 5. Exit
echo.

set /p choice="Enter your choice (1-5): "

if "%choice%"=="1" goto run_phone
if "%choice%"=="2" goto build_apk
if "%choice%"=="3" goto build_and_open
if "%choice%"=="4" goto check_connection
if "%choice%"=="5" goto end

:run_phone
echo.
echo ========================================
echo Running on connected phone...
echo ========================================
echo This will take 2-5 minutes...
echo.
flutter run --release
goto end

:build_apk
echo.
echo ========================================
echo Building APK...
echo ========================================
echo This will take 2-5 minutes...
echo.
flutter build apk --release
echo.
echo ========================================
echo APK built successfully!
echo ========================================
echo Location: build\app\outputs\flutter-apk\app-release.apk
echo.
echo Transfer this file to your phone and install it.
echo.
pause
goto end

:build_and_open
echo.
echo ========================================
echo Building APK...
echo ========================================
echo This will take 2-5 minutes...
echo.
flutter build apk --release
echo.
echo ========================================
echo APK built successfully!
echo ========================================
echo Opening folder...
echo.
start "" "%~dp0build\app\outputs\flutter-apk"
echo.
echo Transfer app-release.apk to your phone and install it.
echo.
pause
goto end

:check_connection
echo.
echo ========================================
echo Checking ADB connection...
echo ========================================
adb devices
echo.
echo If your phone is not listed:
echo 1. Make sure USB debugging is enabled
echo 2. Check USB cable is connected
echo 3. Allow USB debugging on phone
echo 4. Try: adb kill-server then adb start-server
echo.
pause
goto end

:end
echo.
echo Done!
