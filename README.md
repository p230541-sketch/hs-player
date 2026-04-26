# VibeStream 🎵

A modern music streaming app built with Flutter and Supabase.

## Features

✨ **Music Streaming**
- Search and play songs from YouTube
- High-quality audio playback
- Beautiful player interface with album art

🎵 **Library Management**
- Like songs and save to your library
- Create custom playlists
- Organize music into albums
- Follow your favorite artists

☁️ **Cloud Sync**
- Powered by Supabase
- Sync your library across devices
- Secure authentication
- Real-time updates

🔐 **Authentication**
- Email/Password sign up
- Google Sign In
- Apple Sign In (coming soon)
- Email verification with deep linking

📱 **Cross-Platform**
- Android
- iOS (coming soon)
- Windows Desktop
- Web (coming soon)

## Download

### Android APK

Download the latest APK from [Releases](../../releases) or [Actions](../../actions) (Artifacts section).

### Build from Source

```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/vibestream.git
cd vibestream

# Install dependencies
flutter pub get

# Run on connected device
flutter run --release

# Or build APK
flutter build apk --release
```

## Setup

### Prerequisites

- Flutter SDK 3.24.0 or higher
- Dart 3.0 or higher
- Android Studio (for Android builds)
- Xcode (for iOS builds, macOS only)

### Supabase Configuration

1. Create a Supabase project at https://supabase.com
2. Copy your project URL and anon key
3. Update `lib/config/supabase_config.dart`:

```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
```

4. Set up the database tables (run the SQL in `supabase_setup_fixed.sql`)
5. Configure authentication providers in Supabase dashboard

### Deep Linking Setup (for Email Verification)

Add these redirect URLs in Supabase dashboard:

```
https://YOUR_PROJECT.supabase.co/auth/v1/callback
io.supabase.vibestream://login-callback
```

## Tech Stack

- **Framework:** Flutter 3.24.0
- **Backend:** Supabase (PostgreSQL, Auth, Storage)
- **Audio:** audioplayers package
- **YouTube:** youtube_explode_dart
- **State Management:** Provider pattern
- **UI:** Material Design 3

## Project Structure

```
lib/
├── config/          # Configuration files
├── models/          # Data models
├── screens/         # UI screens
├── services/        # Business logic & API calls
├── widgets/         # Reusable widgets
└── theme.dart       # App theme & colors
```

## Features in Detail

### Music Playback
- Stream audio from YouTube
- Play/pause, skip, shuffle, repeat
- Background playback
- Lock screen controls
- Queue management

### Library
- Browse all your music
- Filter by songs, albums, artists
- Search functionality
- Sort options

### Playlists
- Create unlimited playlists
- Add/remove songs
- Reorder tracks
- Share playlists (coming soon)

### Cloud Sync
- Automatic sync with Supabase
- Works offline with local cache
- Conflict resolution
- Real-time updates

## Screenshots

(Add screenshots here)

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Acknowledgments

- Flutter team for the amazing framework
- Supabase for the backend infrastructure
- youtube_explode_dart for YouTube integration
- All open source contributors

## Support

For issues and questions:
- Open an issue on GitHub
- Email: seebafidi956@gmail.com

## Roadmap

- [ ] iOS support
- [ ] Offline mode improvements
- [ ] Lyrics display
- [ ] Social features (share, follow friends)
- [ ] Podcast support
- [ ] Desktop apps (macOS, Linux)
- [ ] Web app
- [ ] Smart recommendations
- [ ] Equalizer
- [ ] Sleep timer

---

Made with ❤️ using Flutter and Supabase
