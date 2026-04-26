@echo off
echo ========================================
echo Push VibeStream to GitHub
echo ========================================
echo.

echo This will push your code to GitHub so it can build the APK automatically.
echo.

set /p username="Enter your GitHub username: "
echo.

echo ========================================
echo Setting up Git repository...
echo ========================================
echo.

git init
git add .
git commit -m "Initial commit - VibeStream music app"
git branch -M main
git remote add origin https://github.com/%username%/vibestream.git

echo.
echo ========================================
echo Pushing to GitHub...
echo ========================================
echo.
echo You may be asked to log in to GitHub.
echo.

git push -u origin main

echo.
echo ========================================
echo Done!
echo ========================================
echo.
echo Your code is now on GitHub!
echo.
echo Next steps:
echo 1. Go to: https://github.com/%username%/vibestream/actions
echo 2. Wait for the build to complete (5-10 minutes)
echo 3. Download the APK from Artifacts
echo 4. Install on your phone
echo.
echo Or use GitHub Mobile app to download directly on phone!
echo.
pause
