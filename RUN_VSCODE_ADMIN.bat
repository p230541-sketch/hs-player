@echo off
echo ========================================
echo  VibeStream - Run VS Code as Admin
echo ========================================
echo.
echo This will open VS Code with Administrator privileges
echo to fix Windows audio permission issues.
echo.
echo Press any key to continue...
pause >nul

echo.
echo Opening VS Code as Administrator...
echo.

REM Try to find VS Code in common locations
if exist "C:\Users\%USERNAME%\AppData\Local\Programs\Microsoft VS Code\Code.exe" (
    powershell -Command "Start-Process 'C:\Users\%USERNAME%\AppData\Local\Programs\Microsoft VS Code\Code.exe' -ArgumentList '%CD%' -Verb RunAs"
) else if exist "C:\Program Files\Microsoft VS Code\Code.exe" (
    powershell -Command "Start-Process 'C:\Program Files\Microsoft VS Code\Code.exe' -ArgumentList '%CD%' -Verb RunAs"
) else (
    echo ERROR: VS Code not found in common locations.
    echo Please run VS Code manually as Administrator:
    echo 1. Right-click VS Code icon
    echo 2. Select "Run as administrator"
    echo 3. Open this folder: %CD%
    echo.
    pause
    exit /b 1
)

echo.
echo VS Code should open with Administrator privileges.
echo Now you can run: flutter run -d windows
echo.
pause
