# Mobile Testing Guide for VibeStream

## Overview
This guide will help you test the VibeStream app on a real mobile device, including:
- ✅ Animated splash screen (replaces login)
- ✅ Local audio playback
- ✅ YouTube integration
- ✅ Audio controls

---

## Prerequisites

### 1. Enable Developer Mode on Your Phone

**For Android:**
1. Go to **Settings** → **About Phone**
2. Tap **Build Number** 7 times
3. Developer mode is now enabled!
4. Go to **Settings** → **Developer Options**
5. Enable **USB Debugging**

### 2. Connect Your Phone to Computer
1. Connect phone via USB cable
2. On phone, allow USB debugging when prompted
3. Select **File Transfer** mode (not just charging)

### 3. Verify Connection
```bash
# Check if device is connected
flutter devices
```

You should see your phone listed!

---

## Testing Steps

### Step 1: Add a Test Audio File

1. **Download a test MP3 file** (or use any MP3 you have)
2. **Place it in the assets folder:**
   ```
   haseeb/assets/music/test_song.mp3
   ```

3. **Verify the file is there:**
   ```bash
   ls assets/music/
   ```

### Step 2: Run the App on Your Phone

```bash
# Navigate to project directory
cd haseeb

# Run on connected device
flutter run
```

**What to expect:**
- App will build and install on your phone
- You'll see the animated VibeStream logo splash screen
- After ~3 seconds, the main app will load
- No login screen! 🎉

### Step 3: Test Local Audio Playback

1. **Open the app on your phone**
2. **Go to Home screen** (should be default)
3. **Tap on any song** in the "Popular Right Now" section
4. **Check the mini player** at the bottom
5. **Verify:**
   - ✅ Song title and artist display
   - ✅ Play/pause button works
   - ✅ Progress bar moves
   - ✅ Audio plays through phone speakers

### Step 4: Test YouTube Integration

1. **Tap the Search icon** (magnifying glass) at bottom
2. **Search for a song** (e.g., "Blinding Lights")
3. **Wait for results** to load
4. **Tap on a result** to play
5. **Verify:**
   - ✅ YouTube search returns results
   - ✅ Thumbnails load
   - ✅ Tapping a result starts playback
   - ✅ Audio streams from YouTube
   - ✅ Controls work (play/pause/skip)

### Step 5: Test Full Player Screen

1. **While a song is playing**, tap the **mini player** at bottom
2. **Full screen player** should open
3. **Test all controls:**
   - ✅ Play/Pause button
   - ✅ Previous/Next buttons
   - ✅ Seek bar (drag to change position)
   - ✅ Shuffle button
   - ✅ Repeat button
   - ✅ Like button (heart icon)
   - ✅ Volume control

### Step 6: Test Audio in Background

1. **Start playing a song**
2. **Press home button** on phone
3. **Verify:**
   - ✅ Music continues playing
   - ✅ Notification shows playback controls
   - ✅ Can control from notification

---

## Common Issues & Solutions

### Issue 1: No Device Found
**Solution:**
```bash
# Check ADB connection
adb devices

# If no devices, try:
adb kill-server
adb start-server
flutter devices
```

### Issue 2: App Won't Install
**Solution:**
- Uninstall old version from phone
- Try: `flutter clean && flutter pub get`
- Rebuild: `flutter run`

### Issue 3: Audio Not Playing
**Solution:**
- Check phone volume is up
- Check app has audio permissions
- Try restarting the app
- Check if audio file exists in assets/music/

### Issue 4: YouTube Search Not Working
**Solution:**
- Ensure phone has internet connection
- Check if YouTube is accessible in your region
- Try searching for different songs
- App will fall back to simulated playback if YouTube fails

### Issue 5: Splash Screen Doesn't Show
**Solution:**
- Do a hot restart (press 'R' in terminal)
- Or full restart: `flutter run`

---

## Performance Checklist

Test these on your phone:

- [ ] Splash animation is smooth (no lag)
- [ ] App loads within 3-5 seconds
- [ ] Scrolling is smooth
- [ ] Transitions are fluid
- [ ] No crashes or freezes
- [ ] Audio plays without stuttering
- [ ] Search results load quickly
- [ ] Images/thumbnails load properly
- [ ] Battery usage is reasonable
- [ ] App responds to phone controls (volume buttons)

---

## Testing Different Scenarios

### Scenario 1: Offline Mode
1. Turn off WiFi and mobile data
2. Open app
3. Try playing local songs (should work)
4. Try YouTube search (should show error)

### Scenario 2: Phone Call Interruption
1. Start playing music
2. Receive or make a phone call
3. After call ends, music should resume

### Scenario 3: Headphone Connection
1. Play music through phone speakers
2. Connect headphones
3. Audio should switch to headphones
4. Disconnect headphones
5. Audio should switch back to speakers

### Scenario 4: Low Battery
1. Test app when battery is below 20%
2. Verify no excessive battery drain
3. Check if audio quality remains good

---

## Debug Mode

To see detailed logs while testing:

```bash
# Run with verbose logging
flutter run -v

# Or watch logs in real-time
flutter logs
```

Look for these log messages:
- `Playing local audio: assets/music/...`
- `Getting YouTube audio stream for: ...`
- `Playing YouTube audio from: ...`
- `Error playing audio: ...` (if issues occur)

---

## Expected Results

### ✅ Splash Screen
- Animated logo appears
- Logo scales up with elastic effect
- Logo rotates smoothly
- Pulsing glow effect
- Fades out after ~3 seconds
- Transitions to main app

### ✅ Local Audio
- Plays MP3 files from assets
- Shows correct duration
- Progress bar updates smoothly
- All controls work
- No lag or stuttering

### ✅ YouTube Integration
- Search returns real results
- Thumbnails load
- Can play YouTube audio
- Streams without downloading
- Falls back gracefully if fails

### ✅ Mobile Specific
- Works on Android (tested)
- Works on iOS (should work)
- Responds to hardware buttons
- Shows in notification tray
- Continues in background
- Handles interruptions

---

## Quick Test Commands

```bash
# Clean build
flutter clean && flutter pub get && flutter run

# Run tests
flutter test

# Run audio tests specifically
flutter test test/audio_test.dart

# Check for issues
flutter doctor

# Build release APK (for final testing)
flutter build apk --release

# Install release APK
flutter install
```

---

## Reporting Issues

If you find bugs, note:
1. Phone model and Android/iOS version
2. What you were doing when it happened
3. Error messages (check `flutter logs`)
4. Steps to reproduce
5. Screenshots/screen recordings if possible

---

## Success Criteria

The app is ready for production when:
- ✅ Splash screen shows on every launch
- ✅ No login required
- ✅ Local audio plays perfectly
- ✅ YouTube search and playback work
- ✅ All controls respond correctly
- ✅ No crashes or freezes
- ✅ Smooth performance on real device
- ✅ Works in background
- ✅ Handles interruptions gracefully

---

## Next Steps

After testing:
1. Add more local songs to assets/music/
2. Test with different audio formats (MP3, AAC, etc.)
3. Test on different phone models
4. Test on iOS device
5. Optimize performance if needed
6. Build release version
7. Deploy to Play Store / App Store

---

## Need Help?

Check these files for more info:
- `TESTING_GUIDE.md` - General testing guide
- `AUDIO_FIX_GUIDE.md` - Audio troubleshooting
- `YOUTUBE_INTEGRATION.md` - YouTube setup
- `MOBILE_AUDIO_SOLUTION.md` - Mobile audio details

Happy Testing! 🎵📱
