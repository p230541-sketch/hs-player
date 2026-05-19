# 🏗️ HS Player Architecture

Visual representation of the application architecture and data flow.

---

## 📊 High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                        HS Player App                         │
│                      (Flutter/Dart)                          │
└─────────────────────────────────────────────────────────────┘
                              │
                              │
        ┌─────────────────────┼─────────────────────┐
        │                     │                     │
        ▼                     ▼                     ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│   Supabase   │    │   Jamendo    │    │    Local     │
│   Backend    │    │     API      │    │   Storage    │
└──────────────┘    └──────────────┘    └──────────────┘
        │                     │                     │
        │                     │                     │
        ▼                     ▼                     ▼
┌──────────────┐    ┌──────────────┐    ┌──────────────┐
│  PostgreSQL  │    │    Music     │    │  Audio Files │
│   Database   │    │   Streams    │    │   & Prefs    │
└──────────────┘    └──────────────┘    └──────────────┘
```

---

## 🎯 Application Layers

```
┌─────────────────────────────────────────────────────────────┐
│                      Presentation Layer                      │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌──────────┐   │
│  │  Login   │  │   Home   │  │  Album   │  │  Queue   │   │
│  │  Screen  │  │  Screen  │  │  Screen  │  │  Screen  │   │
│  └──────────┘  └──────────┘  └──────────┘  └──────────┘   │
│                                                              │
│  ┌──────────────────────────────────────────────────────┐  │
│  │              Reusable Widgets                         │  │
│  │  (Sidebar, PlayerBar, TrackCard, etc.)              │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    State Management Layer                    │
│  ┌──────────────────────────────────────────────────────┐  │
│  │                   AppController                       │  │
│  │  • Audio playback state                              │  │
│  │  • User data (liked songs, albums, queue)           │  │
│  │  • Theme mode                                        │  │
│  │  • Current track & playlist                         │  │
│  └──────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      Service Layer                           │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Supabase   │  │   Jamendo    │  │  LocalMusic  │     │
│  │   Service    │  │   Service    │  │   Service    │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                       Data Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Supabase    │  │   Jamendo    │  │    Local     │     │
│  │   Client     │  │   HTTP API   │  │  File System │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔄 Data Flow

### 1. User Authentication Flow

```
User Input (Email/Password)
        │
        ▼
┌──────────────────┐
│  Login Screen    │
└──────────────────┘
        │
        ▼
┌──────────────────┐
│ Supabase Service │ ──► signUp() / signIn()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│ Supabase Client  │ ──► HTTP POST to Supabase Auth API
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Supabase Auth   │ ──► Validates credentials
└──────────────────┘
        │
        ▼
┌──────────────────┐
│   JWT Token      │ ──► Stored in secure storage
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Create Profile  │ ──► Insert into profiles table
└──────────────────┘
        │
        ▼
┌──────────────────┐
│   App Shell      │ ──► User logged in, show main app
└──────────────────┘
```

### 2. Music Playback Flow

```
User Searches for Music
        │
        ▼
┌──────────────────┐
│   Home Screen    │
└──────────────────┘
        │
        ▼
┌──────────────────┐
│ Jamendo Service  │ ──► searchTracks()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  HTTP Request    │ ──► GET https://api.jamendo.com/v3.0/tracks
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  JSON Response   │ ──► Parse track data
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Track Models    │ ──► Convert to Track objects
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Display Tracks  │ ──► Show in UI
└──────────────────┘
        │
        │ User clicks play
        ▼
┌──────────────────┐
│  AppController   │ ──► playTrack()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│   just_audio     │ ──► Load audio URL
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Audio Stream    │ ──► Stream from Jamendo CDN
└──────────────────┘
        │
        ▼
┌──────────────────┐
│   Playback       │ ──► Audio plays through speakers
└──────────────────┘
```

### 3. Like Song Flow

```
User Clicks Like Button
        │
        ▼
┌──────────────────┐
│  AppController   │ ──► toggleLike()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│ Supabase Service │ ──► likeSong()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  PostgreSQL      │ ──► INSERT INTO liked_songs
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  RLS Check       │ ──► Verify user_id = auth.uid()
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Success         │ ──► Song added to liked_songs
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  Update UI       │ ──► Heart icon turns red
└──────────────────┘
```

---

## 🗄️ Database Schema

```
┌─────────────────────────────────────────────────────────────┐
│                      auth.users (Supabase)                   │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK)                                     │     │
│  │  email (text)                                      │     │
│  │  encrypted_password (text)                         │     │
│  │  created_at (timestamp)                            │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ (1:1)
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      public.profiles                         │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK, FK → auth.users.id)                │     │
│  │  username (text)                                   │     │
│  │  avatar_url (text)                                 │     │
│  │  created_at (timestamp)                            │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ (1:Many)
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                     public.liked_songs                       │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK)                                     │     │
│  │  user_id (uuid, FK → auth.users.id)               │     │
│  │  song_title (text)                                 │     │
│  │  artist (text)                                     │     │
│  │  audio_url (text)                                  │     │
│  │  thumbnail_url (text)                              │     │
│  │  liked_at (timestamp)                              │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                       public.albums                          │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK)                                     │     │
│  │  user_id (uuid, FK → auth.users.id)               │     │
│  │  name (text)                                       │     │
│  │  description (text)                                │     │
│  │  cover_color_1 (text)                              │     │
│  │  cover_color_2 (text)                              │     │
│  │  created_at (timestamp)                            │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ (1:Many)
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    public.album_tracks                       │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK)                                     │     │
│  │  album_id (uuid, FK → albums.id)                   │     │
│  │  song_title (text)                                 │     │
│  │  artist (text)                                     │     │
│  │  track_number (int)                                │     │
│  │  added_at (timestamp)                              │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────┐
│                       public.queue                           │
│  ┌────────────────────────────────────────────────────┐     │
│  │  id (uuid, PK)                                     │     │
│  │  user_id (uuid, FK → auth.users.id)               │     │
│  │  song_title (text)                                 │     │
│  │  position (int)                                    │     │
│  │  added_at (timestamp)                              │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

---

## 🔐 Security Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Client (Flutter App)                    │
└─────────────────────────────────────────────────────────────┘
                              │
                              │ HTTPS Only
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Supabase API Gateway                      │
│  ┌────────────────────────────────────────────────────┐     │
│  │  1. Verify JWT Token                              │     │
│  │  2. Extract user_id from token                    │     │
│  │  3. Set auth.uid() context                        │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                    Row Level Security (RLS)                  │
│  ┌────────────────────────────────────────────────────┐     │
│  │  Policy: "profiles: owner access"                 │     │
│  │  USING (id = auth.uid())                          │     │
│  │                                                    │     │
│  │  Policy: "liked_songs: owner access"              │     │
│  │  USING (user_id = auth.uid())                     │     │
│  │                                                    │     │
│  │  Policy: "albums: owner access"                   │     │
│  │  USING (user_id = auth.uid())                     │     │
│  └────────────────────────────────────────────────────┘     │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│                      PostgreSQL Database                     │
│  • Users can only read/write their own data                 │
│  • Database enforces security (not just app)                │
│  • No way to bypass security policies                       │
└─────────────────────────────────────────────────────────────┘
```

---

## 📱 Component Hierarchy

```
MaterialApp
  └── AppScope (provides AppController)
      └── AuthGate (handles auth state)
          ├── LoginScreen (if not logged in)
          │   ├── Email TextField
          │   ├── Password TextField
          │   └── Login Button
          │
          └── AppShell (if logged in)
              ├── Sidebar
              │   ├── Logo
              │   ├── Navigation Items
              │   └── Theme Toggle
              │
              ├── Main Content Area
              │   ├── HomeScreen
              │   │   ├── Search Bar
              │   │   ├── Track List
              │   │   └── Track Cards
              │   │
              │   ├── AlbumScreen
              │   │   ├── Album Header
              │   │   ├── Track List
              │   │   └── Add Track Button
              │   │
              │   └── QueueScreen
              │       ├── Queue Header
              │       └── Draggable Track List
              │
              └── PlayerBar
                  ├── Track Info
                  ├── Playback Controls
                  ├── Progress Bar
                  └── Volume Control
```

---

## 🎵 Audio Pipeline

```
Audio Source
    │
    ├─► Jamendo API ──► HTTP Stream ──┐
    │                                  │
    ├─► Local Files ──► File Path ────┤
    │                                  │
    └─► Queue ──► Track URL ──────────┘
                                       │
                                       ▼
                            ┌──────────────────┐
                            │   just_audio     │
                            │   AudioPlayer    │
                            └──────────────────┘
                                       │
                                       ▼
                            ┌──────────────────┐
                            │  Audio Session   │
                            │   Management     │
                            └──────────────────┘
                                       │
                                       ▼
                            ┌──────────────────┐
                            │  Platform Audio  │
                            │     Backend      │
                            └──────────────────┘
                                       │
                                       ▼
                            ┌──────────────────┐
                            │   Speakers /     │
                            │   Headphones     │
                            └──────────────────┘
```

---

## 🔄 State Management Flow

```
User Action (e.g., click play button)
        │
        ▼
┌──────────────────┐
│   UI Widget      │ ──► Calls controller method
└──────────────────┘
        │
        ▼
┌──────────────────┐
│  AppController   │ ──► Updates internal state
└──────────────────┘
        │
        ├─► Calls service (if needed)
        │   │
        │   ▼
        │   ┌──────────────────┐
        │   │  Service Layer   │ ──► API call / DB operation
        │   └──────────────────┘
        │
        ├─► Updates audio player
        │   │
        │   ▼
        │   ┌──────────────────┐
        │   │   just_audio     │ ──► Starts playback
        │   └──────────────────┘
        │
        └─► Calls notifyListeners()
            │
            ▼
┌──────────────────┐
│  All Listening   │ ──► Rebuild with new state
│    Widgets       │
└──────────────────┘
```

---

This architecture ensures:
- ✅ **Separation of Concerns**: UI, logic, and data are separate
- ✅ **Scalability**: Easy to add new features
- ✅ **Testability**: Each layer can be tested independently
- ✅ **Maintainability**: Clear structure and responsibilities
- ✅ **Security**: Multiple layers of protection
- ✅ **Performance**: Efficient data flow and state updates
