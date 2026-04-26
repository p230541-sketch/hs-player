# Download Music Guide

## Quick Solution - Get Audio Working Now!

Your app is running perfectly, but there's **no sound** because the audio files are missing. Here are your options:

---

## 🎵 Option 1: Use YouTube (EASIEST - No Downloads!)

**Your app already has YouTube integration built-in!** This is the fastest way to get audio working:

### Steps:
1. ✅ App is already running on Windows
2. Click the **Search tab** in the app
3. Use the search bar to find any song/artist
4. Click on any search result to play
5. **Audio will stream directly from YouTube!**

**No files needed!** The app uses `youtube_explode_dart` to extract and play audio.

---

## 🎵 Option 2: Download Free Music Files

If you want to use local MP3 files, here's how:

### Step 1: Download Royalty-Free Music

Visit these sites for free, legal music:

#### 🎼 Free Music Archive
- Website: https://freemusicarchive.org/
- License: Various Creative Commons licenses
- Quality: High-quality MP3s
- Genres: All genres available

#### 🎹 Incompetech
- Website: https://incompetech.com/music/
- License: Creative Commons (attribution required)
- Quality: Professional quality
- Genres: Huge variety

#### 📺 YouTube Audio Library
- Website: https://www.youtube.com/audiolibrary
- License: Free to use
- Quality: High-quality
- Genres: Many options

#### 🎵 Bensound
- Website: https://www.bensound.com/
- License: Free with attribution
- Quality: Professional
- Genres: Various

#### 🎸 Purple Planet Music
- Website: https://www.purple-planet.com/
- License: Free for non-commercial
- Quality: Good
- Genres: Many styles

### Step 2: Rename Files

Download 12 songs and rename them to match these exact names:

```
midnight_echoes.mp3
crystal_skies.mp3
electric_heartbeat.mp3
stardust_memories.mp3
neon_rain.mp3
ghost_machine.mp3
starlight_echoes.mp3
urban_rain.mp3
midnight_highway.mp3
parallel_universe.mp3
drifting_lights.mp3
hollow_tides.mp3
```

### Step 3: Place Files

1. Navigate to: `haseeb/assets/music/`
2. Copy all 12 MP3 files into this folder
3. Verify the files are there

### Step 4: Restart App

In the terminal where Flutter is running:
1. Press `q` to quit
2. Run: `flutter run -d windows`
3. Or press `R` for hot restart (capital R)

---

## 🎵 Option 3: Use Your Own Music

### If You Have MP3 Files:

1. **Copy 12 of your favorite MP3s** to `haseeb/assets/music/`
2. **Rename them** to match the names above
3. **Restart the app**

### If You Want to Keep Original Names:

Edit `haseeb/lib/data.dart` and update the `audioUrl` fields:

```dart
const popularTracks = <Track>[
  Track(
    title: 'Your Song Title',
    artist: 'Your Artist Name',
    duration: '3:42',
    plays: '45,123,002',
    coverColors: [Color(0xFFD4B896), Color(0xFF8B6F47)],
    audioUrl: 'assets/music/your_actual_filename.mp3', // Change this
  ),
  // ... update all tracks
];
```

---

## 🎵 Option 4: Quick Test with One File

To quickly test if audio works:

1. **Download just ONE MP3 file** from any source
2. **Rename it** to `midnight_echoes.mp3`
3. **Place it** in `haseeb/assets/music/`
4. **Restart the app**
5. **Play the first track** ("Midnight Echoes" by Luna Ethereal)

If you hear sound, it's working! Then add the rest of the files.

---

## 📁 File Structure

Your `assets/music/` folder should look like this:

```
haseeb/
└── assets/
    └── music/
        ├── midnight_echoes.mp3
        ├── crystal_skies.mp3
        ├── electric_heartbeat.mp3
        ├── stardust_memories.mp3
        ├── neon_rain.mp3
        ├── ghost_machine.mp3
        ├── starlight_echoes.mp3
        ├── urban_rain.mp3
        ├── midnight_highway.mp3
        ├── parallel_universe.mp3
        ├── drifting_lights.mp3
        └── hollow_tides.mp3
```

---

## 🔧 Troubleshooting

### Still No Sound After Adding Files?

1. **Check Windows Volume:**
   - Right-click speaker icon in taskbar
   - Open "Volume Mixer"
   - Make sure "vibestream.exe" is not muted
   - Turn up the volume

2. **Check File Names:**
   - Must be **exact** (lowercase, underscores)
   - Must be `.mp3` format
   - No spaces in filenames

3. **Check File Location:**
   - Files must be in `haseeb/assets/music/`
   - Not in a subfolder

4. **Restart App Properly:**
   - Press `q` in terminal to quit
   - Run `flutter run -d windows` again
   - Or press `R` (capital R) for hot restart

5. **Check Flutter Console:**
   - Look for messages like:
     - ✅ `Playing local audio: assets/music/midnight_echoes.mp3`
     - ❌ `No audio URL, simulating playback` (means file not found)

### File Format Issues?

- **Only MP3 is supported** by default
- If you have other formats (WAV, FLAC, M4A):
  - Convert to MP3 using:
    - [Online Audio Converter](https://online-audio-converter.com/)
    - [CloudConvert](https://cloudconvert.com/mp3-converter)
    - VLC Media Player (File → Convert/Save)

---

## 🎯 Recommended Approach

**For Development/Testing:**
→ Use **Option 1 (YouTube)** - No setup required!

**For Production/Offline Use:**
→ Use **Option 2 (Download Free Music)** - Legal and free

**For Personal Use:**
→ Use **Option 3 (Your Own Music)** - Your favorite songs

---

## 📝 Legal Notes

- **YouTube streaming:** Respects YouTube's terms of service
- **Free music sites:** Check individual licenses
- **Your own music:** Ensure you have rights to use
- **Commercial use:** May require different licenses

---

## ✅ Verification

After adding music files, verify they work:

1. **Run the app**
2. **Click on a track**
3. **Check the Flutter console** for:
   ```
   Playing local audio: assets/music/midnight_echoes.mp3
   ```
4. **Listen for sound!** 🎵

---

## 🆘 Still Need Help?

Check these files:
- `AUDIO_FIX_GUIDE.md` - Detailed troubleshooting
- `README.md` - General setup
- `YOUTUBE_INTEGRATION.md` - YouTube streaming guide

Or check the Flutter console output for specific error messages.

---

**Remember:** The easiest way is to just use the YouTube search feature - it's already working! 🎉
