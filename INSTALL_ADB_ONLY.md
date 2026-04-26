# Install ADB Only - Quick Method (5 Minutes)

## What You Need

To connect your phone, you need **Android SDK Platform Tools** (includes ADB).

You have 2 options:

---

## Option A: Install Platform Tools Only (Faster)

### Step 1: Download Platform Tools

1. **Go to:** https://developer.android.com/tools/releases/platform-tools
2. **Click:** "Download SDK Platform-Tools for Windows"
3. **Save the ZIP file** (~10MB)

### Step 2: Extract and Setup

1. **Extract the ZIP file** to: `C:\platform-tools`
2. **Add to PATH:**
   - Press `Win + X` → Select "System"
   - Click "Advanced system settings"
   - Click "Environment Variables"
   - Under "System variables", find "Path"
   - Click "Edit"
   - Click "New"
   - Add: `C:\platform-tools`
   - Click "OK" on all windows

### Step 3: Verify

1. **Close and reopen PowerShell**
2. **Run:**
   ```bash
   adb version
   ```
3. **Should show ADB version** ✅

### Step 4: Connect Phone

1. **Connect phone via USB**
2. **Run:**
   ```bash
   adb devices
   ```
3. **Check phone for "Allow USB debugging?" popup**
4. **Tap "OK"**
5. **Run again:**
   ```bash
   adb devices
   ```
6. **Should show your phone!** ✅

---

## Option B: Install Android Studio (Complete Solution)

This gives you everything (ADB + Emulator + SDK):

1. **Download:** https://developer.android.com/studio
2. **Install with "Standard" setup**
3. **Wait for SDK download** (20-30 minutes)
4. **Run:**
   ```bash
   flutter doctor --android-licenses
   ```
5. **Press 'y' for each license**

---

## Which Option Should You Choose?

### Choose Option A (Platform Tools Only) if:
- ✅ You only want to use your physical phone
- ✅ You want the fastest setup (5 minutes)
- ✅ You don't need an emulator

### Choose Option B (Android Studio) if:
- ✅ You might want an emulator later
- ✅ You want the complete Android development setup
- ✅ You don't mind waiting 30-60 minutes

---

## After Setup

Once ADB is working:

```bash
# Check phone is connected
adb devices

# Run your app
cd haseeb
flutter run
```

Your app will install and run on your phone! 🎉

---

## Troubleshooting

### "adb is not recognized"
- Make sure you added `C:\platform-tools` to PATH
- Close and reopen PowerShell
- Try: `C:\platform-tools\adb.exe devices`

### "No devices found"
- Make sure USB debugging is enabled on phone
- Check phone screen for popup
- Try different USB cable/port
- Run: `adb kill-server` then `adb start-server`

---

**Recommendation:** Use Option A (Platform Tools) - it's much faster! ⚡
