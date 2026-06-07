# HS Player 🎵

A modern, cross-platform music streaming application built with Flutter and Supabase.

> **👋 New here?** Start with **[START_HERE.md](START_HERE.md)** for a guided tour!

![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)
![License](https://img.shields.io/badge/license-MIT-green.svg)

## ✨ Features

### 🎵 Music Streaming & Playback
- Stream music from Jamendo's extensive library
- Background audio with lock-screen / notification media controls (Android, iOS, macOS)
- Shuffle and 3-state repeat (off / all / one)
- Playback speed (0.5×–2×) and volume control
- Sleep timer
- Scrollable lyrics (where available)
- Gapless, reliable playback via `just_audio`

### 🔎 Search & Discovery
- Search across **tracks, artists, and albums** with result tabs
- Browse by genre
- "Made for you" mix seeded from what you like and play
- Recently played history
- Explore public playlists shared by the community

### 📚 Library Management
- Create, **edit, and delete** albums (name, description, cover color, visibility)
- Add / **remove** tracks and **drag-to-reorder**
- Like songs and build your collection
- Queue management with drag-and-drop
- Local music file playback

### ⬇️ Offline Downloads
- Download tracks for offline playback (audio + cached album art)
- Dedicated **Downloads** tab; playback transparently uses local copies

### 🔐 Account & Profile
- Secure email/password authentication
- Password reset with OTP verification
- Session persistence across devices (with stale-session recovery)
- Full profile screen: listening stats, editable display name, change password, **photo upload**

### 🎨 Modern UI
- Beautiful dark and light themes
- Real album artwork with graceful fallbacks
- Smooth animations and transitions
- Responsive design for all screen sizes

### ☁️ Cloud Sync
- Sync your library across devices via Supabase
- Row Level Security on all user data
- Public album sharing & discovery
- Avatar storage bucket

## 🚀 Quick Start

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- A Supabase account (free tier available)
- Jamendo API Client ID (free)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd haseeb
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Supabase**
   - Create a project at [supabase.com](https://supabase.com)
   - Copy `lib/config/supabase_config.dart.example` to `lib/config/supabase_config.dart`
   - Update with your credentials from Supabase Dashboard → Settings → API
   - Run the migrations in order from `supabase/migrations/`:
     - `001_initial_schema.sql`
     - `002_disable_trigger.sql`
     - `003_public_albums.sql` (public playlist discovery)
     - `004_avatars.sql` (profile photo storage bucket)

4. **Configure Jamendo**
   - Get your API key from [Jamendo Developer Portal](https://developer.jamendo.com)
   - Copy `lib/config/jamendo_config.dart.example` to `lib/config/jamendo_config.dart`
   - Update with your Client ID

   > ⚠️ **Security Note**: Never commit your actual config files! See [SECURITY.md](SECURITY.md) for details.

5. **Run the app**
   ```bash
   flutter run
   ```

For detailed setup instructions, see [docs/SETUP_GUIDE.md](docs/SETUP_GUIDE.md)

## 📖 Documentation

### Getting Started
- **[Start Here](START_HERE.md)** 👋 - New to the project? Start here!
- **[Setup Guide](docs/SETUP_GUIDE.md)** - Detailed installation and configuration
- **[Quick Setup Checklist](docs/QUICK_SETUP_CHECKLIST.md)** - Fast setup for experienced users

### Technical Documentation
- **[Technologies Used](TECHNOLOGIES_USED.md)** ⭐ - Complete list of all technologies and packages
- **[Architecture Diagram](ARCHITECTURE_DIAGRAM.md)** ⭐ - Visual architecture and data flow

### Configuration
- **[Jamendo Setup](docs/JAMENDO_CLIENT_ID_SETUP.md)** - Get your Jamendo API key
- **[Supabase Setup](docs/SUPABASE_ENABLE_EMAIL_OTP.md)** - Configure email authentication

### Additional Resources
- **[Documentation Index](docs/INDEX.md)** - Complete documentation overview
- **[Archive](docs/ARCHIVE/)** - Historical development documentation

## 🏗️ Project Structure

```
lib/
├── config/           # Configuration files (Supabase, Jamendo)
├── models.dart       # Data models
├── screens/          # UI screens
├── services/         # Business logic and API services
├── widgets/          # Reusable UI components
├── theme.dart        # App theming
├── controller.dart   # State management
└── main.dart         # App entry point

supabase/
├── migrations/       # Database schema migrations
└── diagnostics/      # Database diagnostic scripts

docs/                 # Documentation
└── ARCHIVE/          # Historical development docs
```

## 🛠️ Built With

- **[Flutter](https://flutter.dev)** - UI framework
- **[Supabase](https://supabase.com)** - Backend and authentication
- **[Jamendo](https://www.jamendo.com)** - Music streaming API
- **[just_audio](https://pub.dev/packages/just_audio)** - Audio playback
- **[file_picker](https://pub.dev/packages/file_picker)** - Local file selection

## 🎯 Key Features Implementation

### Audio Playback
- Powered by `just_audio` for reliable cross-platform playback
- Background audio support
- Gapless playback
- Audio focus management

### State Management
- Custom `AppController` for centralized state
- Reactive UI updates with `ChangeNotifier`
- Persistent state across app restarts

### Database
- PostgreSQL via Supabase
- Row Level Security (RLS) for data protection
- Real-time subscriptions
- Automatic profile creation

## 🔧 Configuration Files

### Supabase (`lib/config/supabase_config.dart`)
```dart
static const String supabaseUrl = 'YOUR_SUPABASE_URL';
static const String supabaseAnonKey = 'YOUR_ANON_KEY';
```

### Jamendo (`lib/config/jamendo_config.dart`)
```dart
static const String clientId = 'YOUR_CLIENT_ID';
```

## 🐛 Troubleshooting

### Common Issues

**Signup Errors**
- Run `supabase/migrations/002_disable_trigger.sql` in Supabase SQL Editor
- Ensure all migrations (001–004) have been applied

**Audio Playback Issues**
- Check internet connection for streaming
- Verify Jamendo API credentials
- For local files, ensure proper file permissions

**Build Issues**
```bash
flutter clean
flutter pub get
flutter run
```

**Database Issues**
- Verify Supabase credentials in `lib/config/supabase_config.dart`
- Check that migrations have been run
- Ensure RLS policies are enabled

## 📱 Platform Support

- ✅ Windows
- ✅ macOS
- ✅ Linux
- ✅ Android
- ✅ iOS
- ✅ Web

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 🔐 Security

This project uses API keys and credentials that should not be committed to version control. See [SECURITY.md](SECURITY.md) for:
- Setup instructions for configuration files
- Security best practices
- What to do if credentials are leaked

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Music provided by [Jamendo](https://www.jamendo.com)
- Backend powered by [Supabase](https://supabase.com)
- Built with [Flutter](https://flutter.dev)

## 📧 Contact

For questions or support, please open an issue on GitHub.

---

**Note**: This is a demonstration project. Ensure you comply with Jamendo's terms of service and API usage guidelines when using this application.
