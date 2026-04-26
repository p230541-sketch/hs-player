# VibeStream Setup Guide 🚀

This guide will help you get VibeStream running on your machine.

## Step 1: Install Flutter SDK

### Windows Installation

1. **Download Flutter SDK**
   - Visit: https://docs.flutter.dev/get-started/install/windows
   - Download the latest stable release (ZIP file)
   - Extract to `C:\src\flutter` (or your preferred location)

2. **Add Flutter to PATH**
   ```powershell
   # Open PowerShell as Administrator
   # Add Flutter to your PATH permanently
   [System.Environment]::SetEnvironmentVariable(
       "Path",
       [System.Environment]::GetEnvironmentVariable("Path", "User") + ";C:\src\flutter\bin",
       "User"
   )
   ```

3. **Restart Terminal**
   - Close and reopen your terminal/PowerShell
   - Verify installation:
   ```bash
   flutter --version
   ```

### Alternative: Use Chocolatey (Windows Package Manager)

```powershell
# Install Chocolatey first (if not installed)
# Then install Flutter
choco install flutter
```

## Step 2: Install Required Tools

### Android Studio (for Android development)

1. Download from: https://developer.android.com/studio
2. Install Android Studio
3. Open Android Studio → SDK Manager
4. Install:
   - Android SDK Platform-Tools
   - Android SDK Build-Tools
   - Android Emulator

### VS Code (Recommended Editor)

1. Download from: https://code.visualstudio.com/
2. Install Flutter extension
3. Install Dart extension

## Step 3: Run Flutter Doctor

```bash
flutter doctor
```

This will check your environment and show what needs to be installed.

**Expected Output:**
```
Doctor summary (to see all details, run flutter doctor -v):
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices
[✓] Chrome - develop for the web
[✓] Visual Studio Code (version x.x.x)
[✓] Connected device (1 available)
```

**Fix any issues** shown by flutter doctor before proceeding.

## Step 4: Setup Your Project

```bash
# Navigate to project directory
cd "C:\Users\haseeb\flutter PROJECT1\haseeb"

# Get dependencies
flutter pub get

# Verify no issues
flutter analyze
```

## Step 5: Run the App

### Option A: Run on Chrome (Easiest)

```bash
flutter run -d chrome
```

### Option B: Run on Android Emulator

1. **Create an emulator:**
   ```bash
   # List available emulators
   flutter emulators
   
   # Create new emulator (if none exist)
   flutter emulators --create
   ```

2. **Start emulator:**
   ```bash
   # Start the emulator
   flutter emulators --launch <emulator_id>
   ```

3. **Run app:**
   ```bash
   flutter run
   ```

### Option C: Run on Physical Device

1. **Enable Developer Options** on your Android device:
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → Developer Options
   - Enable "USB Debugging"

2. **Connect device via USB**

3. **Verify connection:**
   ```bash
   flutter devices
   ```

4. **Run app:**
   ```bash
   flutter run
   ```

## Step 6: Development Tips

### Hot Reload
- Press `r` in terminal while app is running
- Or save files in VS Code (auto hot reload)

### Hot Restart
- Press `R` in terminal
- Restarts the entire app

### Debug Mode
```bash
flutter run --debug
```

### Release Mode (faster)
```bash
flutter run --release
```

### Build APK (Android)
```bash
flutter build apk --release
```

## Common Issues & Solutions

### Issue: "flutter: command not found"
**Solution:** Flutter is not in your PATH. Re-add it:
```powershell
$env:Path += ";C:\src\flutter\bin"
```

### Issue: "Android licenses not accepted"
**Solution:**
```bash
flutter doctor --android-licenses
```
Accept all licenses by typing 'y'

### Issue: "No devices found"
**Solution:**
- For web: Install Chrome
- For Android: Create/start an emulator
- For physical device: Enable USB debugging

### Issue: "Gradle build failed"
**Solution:**
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter run
```

### Issue: "SDK version mismatch"
**Solution:** Update pubspec.yaml:
```yaml
environment:
  sdk: '>=3.0.0 <4.0.0'
```

## Project Structure Quick Reference

```
haseeb/
├── lib/                    # Dart source code
│   ├── main.dart          # Entry point
│   ├── screens/           # UI screens
│   └── widgets/           # Reusable widgets
├── android/               # Android-specific code
├── ios/                   # iOS-specific code
├── web/                   # Web-specific code
├── test/                  # Unit tests
├── pubspec.yaml          # Dependencies
└── README.md             # Documentation
```

## Next Steps After Setup

1. **Explore the App**
   - Login with any email/password (4+ chars)
   - Browse different screens
   - Try playback controls
   - Like tracks and follow artists

2. **Customize**
   - Modify colors in `lib/theme.dart`
   - Add your own mock data in `lib/data.dart`
   - Customize screens in `lib/screens/`

3. **Add Real Features**
   - Integrate audio playback (see README.md)
   - Connect to backend API
   - Add authentication
   - Implement persistence

## Useful Commands

```bash
# Check Flutter version
flutter --version

# Update Flutter
flutter upgrade

# Clean build files
flutter clean

# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Run tests
flutter test

# Analyze code
flutter analyze

# Format code
flutter format .

# Build for production
flutter build apk          # Android
flutter build ios          # iOS
flutter build web          # Web
```

## Resources

- **Flutter Docs**: https://docs.flutter.dev/
- **Dart Docs**: https://dart.dev/guides
- **Flutter Packages**: https://pub.dev/
- **Flutter Community**: https://flutter.dev/community

## Getting Help

If you encounter issues:

1. Check `flutter doctor` output
2. Read error messages carefully
3. Search on Stack Overflow
4. Check Flutter GitHub issues
5. Ask in Flutter Discord/Reddit

---

**Happy Coding! 🎵**

Once you have Flutter running, your VibeStream app will work perfectly!
