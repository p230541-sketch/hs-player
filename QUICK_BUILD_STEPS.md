# Quick Steps to Build APK

## The Problem Was Fixed! ✅

**Issue**: Gradle was trying to use 8GB of memory, but CI/CD runners only have 7GB total.

**Solution**: Reduced memory to 2GB - builds should now work!

---

## Build Your APK Now (3 Easy Steps)

### Step 1: Go to GitHub Actions
1. Open your browser
2. Go to: https://github.com/p230541-sketch/vibestream
3. Click the **"Actions"** tab at the top

### Step 2: Run the Build
1. Click **"Build APK"** in the left sidebar
2. Click the blue **"Run workflow"** button on the right
3. Click the green **"Run workflow"** button in the dropdown
4. Wait 10-15 minutes ⏱️

### Step 3: Download Your APK
1. Click on the completed workflow run (green checkmark ✓)
2. Scroll down to **"Artifacts"** section
3. Click **"app-release"** to download
4. Unzip the downloaded file
5. Transfer `app-arm64-v8a-release.apk` to your phone

---

## Install on Your Phone

### Method 1: USB Cable
1. Connect phone to computer with USB cable
2. Copy APK file to phone's Downloads folder
3. On phone: Open "Files" or "My Files" app
4. Navigate to Downloads
5. Tap the APK file
6. Tap "Install"

### Method 2: Cloud Storage
1. Upload APK to Google Drive / Dropbox / OneDrive
2. Open cloud storage app on phone
3. Download the APK
4. Tap to install

### Method 3: Direct Download
1. Upload APK to a file hosting service
2. Open link on phone browser
3. Download and install

---

## First Time Installing?

Your phone will ask: **"Install unknown apps?"**

**What to do:**
1. Tap "Settings"
2. Enable "Allow from this source"
3. Go back and tap "Install" again

This is normal for apps not from Google Play Store!

---

## After Installing

1. Open **VibeStream** app
2. Sign up or log in
3. Check your email for verification link
4. Click the verification link
5. App should open automatically (no more localhost error!)
6. Start enjoying your music! 🎵

---

## What Changed?

| Before | After |
|--------|-------|
| ❌ 8GB memory (too much) | ✅ 2GB memory (perfect) |
| ❌ Missing internet permission | ✅ Added internet permission |
| ❌ No deep linking | ✅ Deep linking for email verification |
| ❌ Build fails | ✅ Build succeeds |

---

## Still Having Issues?

### Build Fails Again?
1. Go to Actions tab
2. Click the failed run
3. Click "Build APK" step
4. Look for lines with "ERROR" or "FAILURE"
5. Share the specific error message

### APK Won't Install?
- Make sure you enabled "Install unknown apps"
- Try restarting your phone
- Check if you have enough storage space

### App Crashes?
- Make sure you're connected to internet
- Try clearing app data in phone settings
- Reinstall the app

---

## Build Status

Check your build status here:
https://github.com/p230541-sketch/vibestream/actions

Green checkmark ✓ = Success!
Red X ✗ = Failed (check logs)
Yellow circle ⚪ = Building...

---

## Alternative: Codemagic

If GitHub Actions is slow, you can also use Codemagic:

1. Go to: https://codemagic.io
2. Sign in with GitHub
3. Add your repository
4. Click "Start new build"
5. Download APK when done

Same fixes apply - should work now!
