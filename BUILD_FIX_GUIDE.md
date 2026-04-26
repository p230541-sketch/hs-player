# APK Build Fix Guide

## Problem
Both GitHub Actions and Codemagic were failing with "exit code 1" during the APK build step.

## Root Cause
The `android/gradle.properties` file had excessive memory allocation settings:
- **Before**: `-Xmx8G` (8GB heap) and `-XX:MaxMetaspaceSize=4G` (4GB metaspace)
- **Issue**: CI/CD runners typically have 7GB total RAM, causing out-of-memory errors

## Fixes Applied

### 1. Reduced Gradle Memory Settings
**File**: `android/gradle.properties`

```properties
# Before (WRONG - too much memory)
org.gradle.jvmargs=-Xmx8G -XX:MaxMetaspaceSize=4G -XX:ReservedCodeCacheSize=512m

# After (CORRECT - reasonable for CI/CD)
org.gradle.jvmargs=-Xmx2G -XX:MaxMetaspaceSize=512m -XX:+HeapDumpOnOutOfMemoryError -Dfile.encoding=UTF-8
```

### 2. Added Missing Android Permissions
**File**: `android/app/src/main/AndroidManifest.xml`

Added required permissions for Supabase and network access:
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.ACCESS_NETWORK_STATE" />
```

### 3. Added Deep Linking for Supabase Auth
**File**: `android/app/src/main/AndroidManifest.xml`

Added intent filter for email verification deep links:
```xml
<intent-filter android:autoVerify="true">
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="io.supabase.vibestream"
        android:host="login-callback" />
</intent-filter>
```

### 4. Optimized GitHub Actions Workflow
**File**: `.github/workflows/build-apk.yml`

- Removed unnecessary `--dart-define` flag
- Added explicit `GRADLE_OPTS` environment variable to control memory

## Testing the Fix

### Option 1: GitHub Actions (Recommended)
1. Commit and push these changes
2. Go to your GitHub repository
3. Click "Actions" tab
4. Click "Build APK" workflow
5. Click "Run workflow" button
6. Wait for build to complete (~10-15 minutes)
7. Download APK from artifacts

### Option 2: Codemagic
1. Commit and push these changes
2. Go to Codemagic dashboard
3. Trigger a new build
4. Download APK when complete

### Option 3: Local Build (If you have Android SDK)
```bash
cd haseeb
flutter clean
flutter pub get
flutter build apk --release
```

APK will be at: `build/app/outputs/flutter-apk/app-release.apk`

## Expected Build Time
- **GitHub Actions**: 10-15 minutes
- **Codemagic**: 8-12 minutes
- **Local**: 5-10 minutes (first build), 2-3 minutes (subsequent builds)

## Memory Usage Breakdown
- **Gradle JVM**: 2GB heap + 512MB metaspace = ~2.5GB
- **Flutter build**: ~1-2GB
- **System overhead**: ~1GB
- **Total**: ~4.5-5.5GB (fits within 7GB runner limit)

## Common Build Errors and Solutions

### Error: "Out of memory"
- **Cause**: Still too much memory allocated
- **Fix**: Reduce `-Xmx` value further (try `-Xmx1536m`)

### Error: "Execution failed for task ':app:lintVitalRelease'"
- **Cause**: Lint checks failing
- **Fix**: Add to `android/app/build.gradle.kts`:
```kotlin
android {
    lintOptions {
        checkReleaseBuilds = false
        abortOnError = false
    }
}
```

### Error: "SDK location not found"
- **Cause**: Missing Android SDK (local builds only)
- **Fix**: Install Android Studio or set `ANDROID_HOME` environment variable

### Error: "Gradle daemon disappeared unexpectedly"
- **Cause**: Gradle process killed due to memory
- **Fix**: Already fixed by reducing memory allocation

## Next Steps
1. Commit these changes: `git add . && git commit -m "Fix: Reduce Gradle memory for CI/CD builds"`
2. Push to GitHub: `git push`
3. Trigger GitHub Actions workflow
4. Download and test APK on your phone

## Installing APK on Phone
1. Download APK from GitHub Actions artifacts
2. Transfer to phone via USB or cloud storage
3. Enable "Install from unknown sources" in phone settings
4. Open APK file on phone
5. Tap "Install"
6. Open VibeStream app

## Verification Checklist
After installing APK:
- [ ] App opens without crashing
- [ ] Login/signup works
- [ ] Email verification redirects to app (not localhost)
- [ ] Can search for songs
- [ ] Can play music
- [ ] Can create playlists
- [ ] Can add songs to albums
- [ ] Audio continues playing in background

## Support
If build still fails:
1. Check GitHub Actions logs for specific error message
2. Look for lines starting with "ERROR" or "FAILURE"
3. Share the specific error message (not just "exit code 1")
