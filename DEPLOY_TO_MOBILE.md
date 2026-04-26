# Deploy VibeStream to Mobile Phone

## Prerequisites

### 1. Enable USB Debugging on Your Phone

**For Android:**
1. Go to **Settings** → **About Phone**
2. Tap **"Build Number"** 7 times (you'll see "You are now a developer!")
3. Go back to **Settings** → **System** → **Developer Options**
4. Enable **"USB Debugging"**
5. Enable **"Install via USB"** (if available)

### 2. Connect Your Phone

1. Connect your phone to your computer via USB cable
2. On your phone, you'll see a popup: **"Allow USB debugging?"**
3. Check **"Always allow from this computer"**
4. Tap **"Allow"**

---

## Method 1: Direct Install (Fastest)

### Step 1: Check Connected Devices

```bash
cd haseeb
flutter devices
```

You should see your phone listed. Example:
```
SM G991B (mobile) • 1234567890ABCDEF • android-arm64 • Android 13 (API 33)
```

### Step 2: Run on Your Phone

```bash
flutter run --release
```

This will:
- Build the app
- Install it on your phone
- Launch it automatically
- ✅ Takes 2-5 minutes

**Note:** Use `--release` mode for better performance!

---

## Method 2: Build APK and Install Manually

### Step 1: Build APK

```bash
cd haseeb
flutter build apk --release
```

This creates an APK file at:
```
haseeb/build/app/outputs/flutter-apk/app-release.apk
```

### Step 2: Transfer APK to Phone

**Option A: Via USB**
1. Copy `app-release.apk` to your phone's Downloads folder
2. On your phone, open **Files** app
3. Go to **Downloads**
4. Tap **app-release.apk**
5. Tap **"Install"**
6. If prompted, allow installation from unknown sources

**Option B: Via Email/Cloud**
1. Email the APK to yourself
2. Open email on your phone
3. Download the APK
4. Tap to install

**Option C: Via ADB**
```bash
adb install haseeb/build/app/outputs/flutter-apk/app-release.apk
```

---

## Method 3: Build App Bundle (For Play Store)

If you want to publish to Google Play Store:

```bash
cd haseeb
flutter build appbundle --release
```

This creates:
```
haseeb/build/app/outputs/bundle/release/app-release.aab
```

---

## Troubleshooting

### "Device not found"

**Check connection:**
```bash
adb devices
```

If empty:
1. Reconnect USB cable
2. Try a different USB port
3. Try a different USB cable
4. Make sure USB debugging is enabled
5. Revoke USB debugging authorizations and try again

**Revoke and retry:**
1. Settings → Developer Options → Revoke USB debugging authorizations
2. Disconnect and reconnect phone
3. Allow USB debugging again

### "Waiting for another flutter command to release the startup lock"

```bash
# Kill any running Flutter processes
taskkill /F /IM dart.exe
taskkill /F /IM flutter.exe

# Or delete the lock file
rm haseeb/.dart_tool/flutter_build/
```

### "Gradle build failed"

```bash
cd haseeb/android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### "Insufficient storage"

Free up space on your phone (need at least 500MB free)

### "App not installed"

1. Uninstall any existing version of the app
2. Enable "Install unknown apps" for your file manager
3. Try installing again

---

## Testing on Mobile

Once installed, test these features:

### 1. Email Verification (Deep Linking)
1. Sign up with a new email
2. Check email on your phone
3. Click the verification link
4. **App should open automatically!** ✅
5. You're logged in!

### 2. Google Sign In
1. Click "Continue with Google"
2. Select your Google account
3. **Instant login!** ✅

### 3. Music Playback
1. Search for a song
2. Play it
3. Test controls (play, pause, skip)
4. Test volume

### 4. Cloud Sync
1. Like some songs
2. Create a playlist
3. Check if they sync to Supabase

---

## Build Commands Reference

### Debug Build (Faster, larger file)
```bash
flutter build apk --debug
```

### Release Build (Optimized, smaller file)
```bash
flutter build apk --release
```

### Split APKs by Architecture (Smaller files)
```bash
flutter build apk --split-per-abi --release
```

This creates 3 APKs:
- `app-armeabi-v7a-release.apk` (32-bit ARM)
- `app-arm64-v8a-release.apk` (64-bit ARM) ← Most phones use this
- `app-x86_64-release.apk` (Intel/AMD)

Install the one that matches your phone's architecture.

---

## Performance Tips

### For Better Performance:
1. Always use `--release` mode
2. Enable R8 code shrinking (already enabled in your project)
3. Use split APKs for smaller file size

### For Faster Builds:
1. Use `flutter run` instead of building APK
2. Use hot reload during development
3. Only build APK when you need to share it

---

## File Sizes

**Typical sizes:**
- Debug APK: ~50-80 MB
- Release APK: ~20-40 MB
- Split APK (arm64): ~15-25 MB

---

## Next Steps After Installation

1. **Test Email Verification:**
   - Make sure you added redirect URLs to Supabase
   - Sign up with a new email
   - Click verification link from phone
   - App should open automatically

2. **Test All Features:**
   - Music playback
   - Search
   - Liked songs
   - Playlists
   - Albums
   - Cloud sync

3. **Check Performance:**
   - App should be smooth and responsive
   - No lag when scrolling
   - Music plays without stuttering

---

## Common Issues on Mobile

### Deep Linking Not Working
- Make sure you added `io.supabase.vibestream://login-callback` to Supabase redirect URLs
- Rebuild the app after adding the intent filter

### Google Sign In Not Working
- Configure Google OAuth in Supabase dashboard
- Add SHA-1 fingerprint to Google Cloud Console

### Music Not Playing
- Check internet connection
- Make sure YouTube URLs are accessible
- Check app permissions

---

## Uninstall App

If you need to uninstall:

**On Phone:**
1. Long press app icon
2. Tap "Uninstall"

**Via ADB:**
```bash
adb uninstall io.flutter.vibestream
```

---

## Summary

**Fastest way to test on mobile:**

```bash
cd haseeb
flutter run --release
```

**Or build APK and install manually:**

```bash
cd haseeb
flutter build apk --release
# Then transfer app-release.apk to your phone and install
```

Let me know if you encounter any issues! 🚀
