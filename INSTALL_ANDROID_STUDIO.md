# Install Android Studio - Step by Step

## 🎯 What This Does

Android Studio will create a **virtual Android phone** on your computer so you can see and test your mobile app.

---

## 📥 Step 1: Download Android Studio

1. **Go to:** https://developer.android.com/studio
2. **Click:** "Download Android Studio"
3. **File size:** ~1GB download, ~5GB after installation
4. **Save** the installer file

---

## 💿 Step 2: Install Android Studio

1. **Run** the downloaded installer
2. **Click "Next"** through the setup
3. **Choose "Standard" installation** (recommended)
4. **Accept** all licenses
5. **Click "Finish"**

**Wait for SDK components to download** (~3-5GB, takes 10-30 minutes depending on internet speed)

---

## 📱 Step 3: Create Virtual Phone (Emulator)

After Android Studio opens:

1. **Click** "More Actions" button (three dots)
2. **Select** "Virtual Device Manager"
3. **Click** "Create Device" button
4. **Choose a phone:**
   - Recommended: **Pixel 5** or **Pixel 6**
   - Click "Next"

5. **Download system image:**
   - Select **"Tiramisu" (Android 13)** or **"UpsideDownCake" (Android 14)**
   - Click **"Download"** next to it
   - Wait for download (~1-2GB)
   - Click "Next"

6. **Name your emulator:**
   - Keep default name or choose your own
   - Click "Finish"

---

## ▶️ Step 4: Start the Virtual Phone

1. **In Device Manager**, find your emulator
2. **Click the ▶️ Play button**
3. **Wait 1-2 minutes** for virtual phone to boot
4. You'll see an **Android phone screen** appear!

---

## 🔧 Step 5: Configure Flutter

Open PowerShell or Command Prompt:

```bash
# Accept Android licenses
flutter doctor --android-licenses

# Press 'y' for each license (about 7 times)

# Verify setup
flutter doctor -v
```

You should see:
```
✅ Android toolchain - develop for Android devices
```

---

## 🚀 Step 6: Run Your App

```bash
# Make sure emulator is running (you see the phone screen)

# Navigate to your project
cd haseeb

# Check if emulator is detected
flutter devices

# You should see something like:
# emulator-5554 • sdk gphone64 arm64 • android-arm64 • Android 13 (API 33)

# Run your app
flutter run
```

**Your app will appear on the virtual phone!** 🎉

---

## 🎮 Using the Virtual Phone

### Controls:
- **Click** to tap
- **Click and drag** to swipe
- **Scroll wheel** to scroll
- **Power button** on the side to lock/unlock
- **Volume buttons** to adjust volume

### Keyboard Shortcuts:
- `Ctrl + M` - Open menu
- `Ctrl + H` - Home button
- `Ctrl + B` - Back button
- `Ctrl + O` - Recent apps

---

## ⚡ Tips for Better Performance

### If Emulator is Slow:

1. **Enable Hardware Acceleration:**
   - Android Studio → Tools → SDK Manager
   - SDK Tools tab
   - Check "Intel x86 Emulator Accelerator (HAXM)"
   - Click "Apply"

2. **Allocate More RAM:**
   - Device Manager → Edit emulator (pencil icon)
   - Advanced Settings
   - RAM: 2048 MB or more

3. **Use a Lighter System Image:**
   - Create new emulator
   - Choose system image **without** Google Play
   - These are faster

---

## 🐛 Troubleshooting

### "SDK not found"
```bash
flutter config --android-sdk "C:\Users\YourUsername\AppData\Local\Android\Sdk"
```

### "Emulator won't start"
- Make sure Hyper-V is disabled (Windows Features)
- Enable Virtualization in BIOS
- Try creating a new emulator with different settings

### "App won't install"
```bash
flutter clean
flutter pub get
flutter run
```

### "Emulator is too slow"
- Close other programs
- Allocate more RAM to emulator
- Or use a physical phone instead (much faster!)

---

## 📊 Installation Checklist

- [ ] Downloaded Android Studio (~1GB)
- [ ] Installed Android Studio (~5GB)
- [ ] Downloaded SDK components (~3GB)
- [ ] Created virtual device (emulator)
- [ ] Downloaded system image (~1-2GB)
- [ ] Started emulator (see phone screen)
- [ ] Ran `flutter doctor --android-licenses`
- [ ] Verified with `flutter doctor -v`
- [ ] Ran `flutter devices` (see emulator listed)
- [ ] Ran `flutter run` (app appears on virtual phone!)

---

## ⏱️ Time Estimates

| Step | Time |
|------|------|
| Download Android Studio | 5-15 min |
| Install Android Studio | 5-10 min |
| Download SDK components | 10-30 min |
| Create emulator | 5 min |
| Download system image | 5-15 min |
| First emulator boot | 2-3 min |
| **Total** | **30-80 minutes** |

*Times vary based on internet speed and computer performance*

---

## ✅ Success!

When everything is working, you'll see:

1. **Virtual phone screen** on your computer
2. **Your app running** on the virtual phone
3. **Full functionality** - you can tap, swipe, test everything
4. **Audio works!** - YouTube streaming, local files, all working

---

## 🎯 Next Steps After Installation

1. **Start emulator** (if not running)
2. **Run app:**
   ```bash
   cd haseeb
   flutter run
   ```
3. **Test features:**
   - Login
   - Browse music
   - Search YouTube
   - Play songs - **audio works!** 🎵

---

## 🆘 Need Help?

- **Android Studio docs:** https://developer.android.com/studio/intro
- **Flutter Android setup:** https://flutter.dev/docs/get-started/install/windows#android-setup
- **Emulator guide:** https://developer.android.com/studio/run/emulator

---

**After installation, your mobile app will display on the virtual phone screen!** 📱
