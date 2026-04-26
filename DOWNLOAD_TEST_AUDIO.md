# How to Add Test Audio Files

## Quick Start

To test local audio playback, you need to add MP3 files to the `assets/music/` folder.

---

## Option 1: Download Free Music (Recommended)

### Free Music Sources:
1. **Free Music Archive** - https://freemusicarchive.org/
2. **Incompetech** - https://incompetech.com/music/royalty-free/
3. **Bensound** - https://www.bensound.com/
4. **YouTube Audio Library** - https://www.youtube.com/audiolibrary

### Steps:
1. Download an MP3 file from any source above
2. Rename it to something simple like `test_song.mp3`
3. Copy it to: `haseeb/assets/music/test_song.mp3`

---

## Option 2: Use Your Own Music

1. Find any MP3 file on your computer
2. Copy it to: `haseeb/assets/music/`
3. You can add multiple files!

**Supported formats:**
- MP3 (recommended)
- AAC
- WAV
- M4A
- OGG

---

## Option 3: Quick Test with Sample Audio

If you just want to test quickly, you can use any short audio file:

```bash
# Navigate to assets folder
cd haseeb/assets/music/

# Download a free test audio (example using curl)
curl -o test_song.mp3 "https://www.soundhelix.com/examples/mp3/SoundHelix-Song-1.mp3"
```

---

## Verify Files Are Added

```bash
# List files in music folder
ls haseeb/assets/music/

# Should show your MP3 files
```

---

## Update App to Use Your Audio

After adding files, the app will automatically include them in the build.

To manually add a track to the app:

1. Open `haseeb/lib/data.dart`
2. Add your track to the `popularTracks` list:

```dart
Track(
  title: 'My Test Song',
  artist: 'Test Artist',
  duration: '3:45',
  plays: '1K',
  coverColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  audioUrl: 'assets/music/test_song.mp3',  // Your file path
),
```

3. Save and restart the app

---

## Important Notes

- ⚠️ **File size**: Keep files under 10MB for faster app loading
- ⚠️ **Copyright**: Only use music you have rights to use
- ⚠️ **Format**: MP3 is most compatible across all platforms
- ⚠️ **Naming**: Use simple names without spaces (use underscores)

---

## Testing Without Local Files

If you don't want to add local files, the app will:
1. Use YouTube integration to stream music
2. Fall back to simulated playback for demo purposes

Both work fine for testing!

---

## Example File Structure

```
haseeb/
├── assets/
│   └── music/
│       ├── test_song.mp3
│       ├── another_song.mp3
│       └── cool_track.mp3
├── lib/
└── pubspec.yaml
```

---

## Troubleshooting

### "Audio file not found"
- Check file is in `assets/music/` folder
- Check filename matches exactly (case-sensitive)
- Run `flutter clean && flutter pub get`

### "Audio won't play"
- Check file format is supported
- Check file isn't corrupted
- Try a different MP3 file
- Check phone volume is up

### "App won't build"
- Make sure `pubspec.yaml` has:
  ```yaml
  flutter:
    assets:
      - assets/music/
  ```
- Run `flutter clean && flutter pub get`

---

## Quick Commands

```bash
# Clean and rebuild
flutter clean
flutter pub get
flutter run

# Check if assets are included
flutter build apk --debug
# Then check the APK size (should be larger with audio files)
```

---

Happy Testing! 🎵
