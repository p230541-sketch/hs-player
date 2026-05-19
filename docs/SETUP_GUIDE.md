# HS Player - Setup Guide

## Quick Start

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Setup Supabase Database

**Important:** You must run the database migration before using the app!

#### Option A: Via Supabase Dashboard (Recommended)
1. Go to your Supabase project dashboard
2. Navigate to **SQL Editor**
3. Click **New Query**
4. Open `supabase/migrations/001_initial_schema.sql`
5. Copy the entire content
6. Paste into the SQL Editor
7. Click **Run**

You should see: "Success. No rows returned"

#### Option B: Via Supabase CLI
```bash
supabase db push
```

### 3. Configure Jamendo API (Optional but Recommended)

The app uses Jamendo for music streaming. The current Client ID may be rate-limited.

#### Get Your Own Free Client ID:
1. Go to https://devportal.jamendo.com/
2. Sign up for free
3. Create an application
4. Copy your Client ID
5. Update `lib/services/jamendo_service.dart`:
   ```dart
   static const String _clientId = 'YOUR_CLIENT_ID_HERE';
   ```

**Rate Limits:**
- Free tier: 10,000 requests/day
- No credit card required
- Commercial use allowed

### 4. Run the App
```bash
flutter run
```

---

## Verify Setup

### Check Supabase Tables
Run this query in Supabase SQL Editor:
```sql
SELECT table_name 
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;
```

**Expected tables:**
- album_tracks
- albums
- followed_artists
- liked_songs
- profiles
- queue ← **Important!**

### Test Jamendo API
```bash
curl "https://api.jamendo.com/v3.0/tracks/?client_id=95e6c4e8&format=json&limit=5&search=jazz"
```

Should return JSON with track results.

---

## Common Issues

### Issue 1: "Could not find table 'public.queue'"

**Solution:** Run the Supabase migration (Step 2 above)

### Issue 2: "Jamendo Api Suspended Application Error"

**Solution:** Get your own Client ID (Step 3 above)

### Issue 3: No search results

**Possible causes:**
- No internet connection
- Jamendo API rate limit reached
- Client ID suspended

**Solution:**
- Check internet connection
- Get your own Client ID
- Try again later

---

## Features

### Music Sources
- ✅ **Jamendo** - Legal streaming from independent artists
- ✅ **Local Files** - Play your own music files
- ✅ **Direct URLs** - Play from any HTTP/HTTPS URL

### User Features
- ✅ Search for music
- ✅ Create playlists
- ✅ Like songs
- ✅ Follow artists
- ✅ Create albums
- ✅ Cloud sync (via Supabase)

### Playback
- ✅ Play/Pause/Seek
- ✅ Next/Previous
- ✅ Shuffle
- ✅ Repeat
- ✅ Queue management
- ✅ Background playback

---

## Development

### Run Tests
```bash
flutter test
```

### Build APK
```bash
flutter build apk --release
```

### Build for iOS
```bash
flutter build ios --release
```

---

## Tech Stack

- **Framework:** Flutter
- **Audio:** just_audio
- **Backend:** Supabase
- **Music API:** Jamendo
- **State Management:** ChangeNotifier

---

## Support

### Documentation
- [Flutter Docs](https://docs.flutter.dev/)
- [Supabase Docs](https://supabase.com/docs)
- [Jamendo API Docs](https://developer.jamendo.com/v3.0)
- [just_audio Docs](https://pub.dev/packages/just_audio)

### Issues
If you encounter issues:
1. Check this setup guide
2. Check `.kiro/specs/jamendo-integration/ERRORS_AND_FIXES.md`
3. Check debug logs
4. Open an issue on GitHub

---

## License

This project uses:
- Jamendo music (Creative Commons licensed)
- Open source packages (see pubspec.yaml)

---

**Happy Coding! 🎵**
