# 📱 Install Android Emulator - Step by Step Guide

## Step 1: Download Android Studio

1. **Open your web browser**
2. **Go to:** https://developer.android.com/studio
3. **Click the big green "Download Android Studio" button**
4. **Accept the terms and conditions**
5. **Download will start** (~1GB file)
6. **Wait for download to complete**

---

## Step 2: Install Android Studio

1. **Find the downloaded file** (usually in Downloads folder)
   - File name: `android-studio-<version>-windows.exe`

2. **Double-click to run the installer**

3. **Click "Next"** on the welcome screen

4. **Choose components:**
   - ✅ Android Studio
   - ✅ Android Virtual Device
   - Click "Next"

5. **Choose install location:**
   - Default is fine: `C:\Program Files\Android\Android Studio`
   - Click "Next"

6. **Choose Start Menu folder:**
   - Default is fine
   - Click "Install"

7. **Wait for installation** (5-10 minutes)

8. **Click "Finish"**

---

## Step 3: First-Time Setup

1. **Android Studio will open**

2. **"Import Android Studio Settings":**
   - Choose "Do not import settings"
   - Click "OK"

3. **"Welcome to Android Studio":**
   - Click "Next"

4. **"Install Type":**
   - Choose **"Standard"** (recommended)
   - Click "Next"

5. **"Select UI Theme":**
   - Choose "Darcula" (dark) or "Light"
   - Click "Next"

6. **"Verify Settings":**
   - Review what will be downloaded:
     - Android SDK
     - Android SDK Platform
     - Android Virtual Device
     - Total: ~3-5GB
   - Click "Finish"

7. **"Downloading Components":**
   - This will take 15-30 minutes depending on internet speed
   - ☕ Take a break!
   - **DO NOT close the window**

8. **When complete:**
   - Click "Finish"

---

## Step 4: Accept Android Licenses

1. **Open Command Prompt or PowerShell**

2. **Run this command:**
   ```bash
   flutter doctor --android-licenses
   ```

3. **You'll see license agreements**
   - Press `y` and Enter for each license
   - There are about 7-8 licenses
   - Keep pressing `y` until done

4. **Verify setup:**
   ```bash
   flutter doctor -v
   ```
   
   You should now see:
   ```
   ✅ Android toolchain - develop for Android devices
   ```

---

## Step 5: Create Android Virtual Device (Emulator)

1. **Open Android Studio** (if not already open)

2. **On the welcome screen:**
   - Click **"More Actions"** (three dots)
   - Select **"Virtual Device Manager"**

3. **In Device Manager:**
   - Click **"Create Device"** button (+ icon)

4. **Select Hardware:**
   - Category: **Phone**
   - Choose: **Pixel 5** (recommended)
     - Or **Pixel 6** or **Pixel 7**
   - Click **"Next"**

5. **Select System Image:**
   - Click on **"Tiramisu"** tab (Android 13)
     - Or **"UpsideDownCake"** (Android 14)
   - Click **"Download"** next to the system image
   - Wait for download (1-2GB)
   - Click **"Finish"** when download completes
   - Click **"Next"**

6. **Verify Configuration:**
   - AVD Name: `Pixel_5_API_33` (or similar)
   - Click **"Finish"**

7. **Emulator is created!** ✅

---

## Step 6: Start the Emulator

1. **In Device Manager:**
   - Find your created device (e.g., "Pixel 5 API 33")
   - Click the **▶️ Play button** (triangle icon)

2. **Emulator will start:**
   - First boot takes 2-3 minutes
   - You'll see Android boot animation
   - Then the Android home screen

3. **Emulator is running!** 📱

---

## Step 7: Verify Flutter Can See Emulator

1. **Open Command Prompt or PowerShell**

2. **Check devices:**
   ```bash
   flutter devices
   ```

3. **You should see:**
   ```
   Found 4 connected devices:
     sdk gphone64 x86 64 (mobile) • emulator-5554 • android-x64 • Android 13 (API 33)
     Windows (desktop)            • windows       • windows-x64 • Microsoft Windows
     Chrome (web)                 • chrome        • web-javascript • Google Chrome
     Edge (web)                   • edge          • web-javascript • Microsoft Edge
   ```

4. **If you see the emulator listed, you're ready!** ✅

---

## Step 8: Run Your App on Emulator

1. **Make sure emulator is running** (you should see the Android screen)

2. **Open Command Prompt or PowerShell**

3. **Navigate to your project:**
   ```bash
   cd "C:\Users\haseeb\flutter PROJECT1\haseeb"
   ```

4. **Run the app:**
   ```bash
   flutter run
   ```

5. **Flutter will:**
   - Detect the emulator
   - Build the app
   - Install it on the emulator
   - Launch it

6. **Wait 1-2 minutes for first build**

7. **Your app will appear on the emulator!** 🎉

---

## Step 9: Test Audio

1. **On the emulator, in your app:**
   - Login with demo credentials
   - Go to Search tab
   - Search for "Imagine Dragons"
   - Tap any result
   - **🎵 Audio should play!**

2. **Adjust emulator volume:**
   - Click the **"..."** (more) button on emulator toolbar
   - Go to **Settings** → **Sound**
   - Turn up volume

---

## 🎯 Quick Reference

### Start Emulator:
```bash
# From Android Studio:
# Tools → Device Manager → Click ▶️ Play

# Or from command line:
flutter emulators
flutter emulators --launch <emulator_name>
```

### Run App:
```bash
cd haseeb
flutter run
```

### Stop App:
- Press `q` in the terminal

### Hot Reload (after code changes):
- Press `r` in the terminal

### Hot Restart:
- Press `R` (capital R) in the terminal

---

## 🔧 Troubleshooting

### "Emulator is slow"
**Solution:**
1. Close emulator
2. In Device Manager, click ✏️ (edit) next to your device
3. Click "Show Advanced Settings"
4. Increase RAM to 2048 MB or 4096 MB
5. Enable "Hardware - GLES 2.0"
6. Click "Finish"

### "Emulator won't start"
**Solution:**
1. Enable Virtualization in BIOS:
   - Restart computer
   - Enter BIOS (usually F2, F10, or Del key)
   - Find "Virtualization Technology" or "Intel VT-x" or "AMD-V"
   - Enable it
   - Save and exit

2. Enable Windows Hypervisor:
   - Open PowerShell as Administrator
   - Run: `bcdedit /set hypervisorlaunchtype auto`
   - Restart computer

### "Flutter doesn't see emulator"
**Solution:**
```bash
# Restart ADB
adb kill-server
adb start-server
flutter devices
```

### "Build failed"
**Solution:**
```bash
flutter clean
flutter pub get
flutter run
```

---

## ✅ Success Checklist

After setup, you should have:
- ✅ Android Studio installed
- ✅ Android SDK installed
- ✅ Android emulator created
- ✅ Emulator running (Android screen visible)
- ✅ Flutter detects emulator (`flutter devices`)
- ✅ App runs on emulator (`flutter run`)
- ✅ Audio works in app

---

## 📊 Time Estimates

| Step | Time |
|------|------|
| Download Android Studio | 5-10 min |
| Install Android Studio | 5-10 min |
| Download SDK components | 15-30 min |
| Accept licenses | 2 min |
| Create emulator | 5 min |
| Download system image | 5-10 min |
| Start emulator (first time) | 2-3 min |
| Build and run app (first time) | 2-3 min |
| **Total** | **45-75 minutes** |

---

## 🎉 What's Next?

After your app is running on the emulator:

1. **Test all features:**
   - Login
   - Browse music
   - Search YouTube
   - Play audio
   - Test controls

2. **Make changes:**
   - Edit code in VS Code
   - Press `r` in terminal for hot reload
   - See changes instantly!

3. **Debug:**
   - Check console for errors
   - Use Flutter DevTools
   - Test different scenarios

---

**Ready to start? Open your browser and go to:**
https://developer.android.com/studio

**Download Android Studio and follow the steps above!** 📱✨
