# 🚀 Supabase Integration Setup Guide

## Step 1: Create Supabase Project

1. Go to [https://supabase.com](https://supabase.com)
2. Sign up or log in
3. Click "New Project"
4. Fill in:
   - **Project Name:** VibeStream
   - **Database Password:** (create a strong password)
   - **Region:** Choose closest to you
5. Click "Create new project"
6. Wait for project to be ready (~2 minutes)

## Step 2: Get Your Supabase Credentials

1. In your Supabase project dashboard
2. Go to **Settings** → **API**
3. Copy these values:
   - **Project URL** (looks like: `https://xxxxx.supabase.co`)
   - **anon public key** (long string starting with `eyJ...`)

## Step 3: Create Database Tables

Go to **SQL Editor** in Supabase and run these SQL commands:

### 1. Users Profile Table
```sql
-- Create profiles table
CREATE TABLE profiles (
  id UUID REFERENCES auth.users PRIMARY KEY,
  email TEXT UNIQUE NOT NULL,
  username TEXT,
  avatar_url TEXT,
  premium_status TEXT DEFAULT 'free',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;

-- Create policy for users to read their own profile
CREATE POLICY "Users can view own profile" 
  ON profiles FOR SELECT 
  USING (auth.uid() = id);

-- Create policy for users to update their own profile
CREATE POLICY "Users can update own profile" 
  ON profiles FOR UPDATE 
  USING (auth.uid() = id);
```

### 2. Liked Songs Table
```sql
-- Create liked_songs table
CREATE TABLE liked_songs (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  song_title TEXT NOT NULL,
  artist TEXT NOT NULL,
  duration TEXT,
  audio_url TEXT,
  thumbnail_url TEXT,
  liked_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE liked_songs ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view own liked songs" 
  ON liked_songs FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own liked songs" 
  ON liked_songs FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own liked songs" 
  ON liked_songs FOR DELETE 
  USING (auth.uid() = user_id);

-- Create index for faster queries
CREATE INDEX liked_songs_user_id_idx ON liked_songs(user_id);
```

### 3. Queue Table
```sql
-- Create queue table
CREATE TABLE queue (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  song_title TEXT NOT NULL,
  artist TEXT NOT NULL,
  duration TEXT,
  audio_url TEXT,
  thumbnail_url TEXT,
  position INTEGER NOT NULL,
  added_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE queue ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view own queue" 
  ON queue FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own queue" 
  ON queue FOR ALL 
  USING (auth.uid() = user_id);

-- Create index
CREATE INDEX queue_user_id_idx ON queue(user_id);
CREATE INDEX queue_position_idx ON queue(position);
```

### 4. Albums Table
```sql
-- Create albums table
CREATE TABLE albums (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  name TEXT NOT NULL,
  description TEXT,
  cover_color_1 TEXT DEFAULT '#8B5CF6',
  cover_color_2 TEXT DEFAULT '#6D28D9',
  is_public BOOLEAN DEFAULT false,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE albums ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view own albums" 
  ON albums FOR SELECT 
  USING (auth.uid() = user_id OR is_public = true);

CREATE POLICY "Users can manage own albums" 
  ON albums FOR ALL 
  USING (auth.uid() = user_id);

-- Create index
CREATE INDEX albums_user_id_idx ON albums(user_id);
```

### 5. Album Tracks Table
```sql
-- Create album_tracks table
CREATE TABLE album_tracks (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  album_id UUID REFERENCES albums ON DELETE CASCADE NOT NULL,
  song_title TEXT NOT NULL,
  artist TEXT NOT NULL,
  duration TEXT,
  audio_url TEXT,
  thumbnail_url TEXT,
  track_number INTEGER NOT NULL,
  added_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Enable Row Level Security
ALTER TABLE album_tracks ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view tracks of accessible albums" 
  ON album_tracks FOR SELECT 
  USING (
    EXISTS (
      SELECT 1 FROM albums 
      WHERE albums.id = album_tracks.album_id 
      AND (albums.user_id = auth.uid() OR albums.is_public = true)
    )
  );

CREATE POLICY "Users can manage tracks of own albums" 
  ON album_tracks FOR ALL 
  USING (
    EXISTS (
      SELECT 1 FROM albums 
      WHERE albums.id = album_tracks.album_id 
      AND albums.user_id = auth.uid()
    )
  );

-- Create index
CREATE INDEX album_tracks_album_id_idx ON album_tracks(album_id);
```

### 6. Followed Artists Table
```sql
-- Create followed_artists table
CREATE TABLE followed_artists (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  artist_name TEXT NOT NULL,
  followed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, artist_name)
);

-- Enable Row Level Security
ALTER TABLE followed_artists ENABLE ROW LEVEL SECURITY;

-- Create policies
CREATE POLICY "Users can view own followed artists" 
  ON followed_artists FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own followed artists" 
  ON followed_artists FOR ALL 
  USING (auth.uid() = user_id);

-- Create index
CREATE INDEX followed_artists_user_id_idx ON followed_artists(user_id);
```

## Step 4: Configure App

Create a file `lib/config/supabase_config.dart`:

```dart
class SupabaseConfig {
  static const String supabaseUrl = 'YOUR_SUPABASE_URL_HERE';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_ANON_KEY_HERE';
}
```

Replace:
- `YOUR_SUPABASE_URL_HERE` with your Project URL
- `YOUR_SUPABASE_ANON_KEY_HERE` with your anon public key

## Step 5: Test Connection

Run the app and try to:
1. Sign up with email/password
2. Log in
3. Like a song
4. Create an album

## 🎉 You're Done!

Your app now has:
- ✅ Real authentication
- ✅ Persistent liked songs
- ✅ Queue management
- ✅ Album creation
- ✅ Artist following
- ✅ Cloud sync across devices

## Troubleshooting

### Error: "Invalid API key"
- Check your supabase_config.dart has correct credentials
- Make sure you copied the **anon public** key, not the service key

### Error: "Row Level Security"
- Make sure you ran all the SQL commands
- Check policies are created for each table

### Error: "Connection failed"
- Check your internet connection
- Verify Supabase project is active
- Check Project URL is correct

## Next Steps

1. Test authentication
2. Test liking songs
3. Create an album
4. Test queue functionality
5. Deploy to production!
