-- VibeStream Database Setup (Simplified & Fixed)
-- Run this in your Supabase SQL Editor

-- First, drop any existing trigger to avoid conflicts
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS handle_new_user();

-- 1. Create profiles table
CREATE TABLE IF NOT EXISTS profiles (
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

-- Drop existing policies to avoid conflicts
DROP POLICY IF EXISTS "Users can view own profile" ON profiles;
DROP POLICY IF EXISTS "Users can update own profile" ON profiles;
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;

-- Create policies for profiles
CREATE POLICY "Users can view own profile" 
  ON profiles FOR SELECT 
  USING (auth.uid() = id);

CREATE POLICY "Users can update own profile" 
  ON profiles FOR UPDATE 
  USING (auth.uid() = id);

CREATE POLICY "Users can insert own profile" 
  ON profiles FOR INSERT 
  WITH CHECK (auth.uid() = id);

-- 2. Create liked_songs table
CREATE TABLE IF NOT EXISTS liked_songs (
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

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view own liked songs" ON liked_songs;
DROP POLICY IF EXISTS "Users can insert own liked songs" ON liked_songs;
DROP POLICY IF EXISTS "Users can delete own liked songs" ON liked_songs;

-- Create policies for liked_songs
CREATE POLICY "Users can view own liked songs" 
  ON liked_songs FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert own liked songs" 
  ON liked_songs FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete own liked songs" 
  ON liked_songs FOR DELETE 
  USING (auth.uid() = user_id);

-- 3. Create albums table
CREATE TABLE IF NOT EXISTS albums (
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

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view own albums" ON albums;
DROP POLICY IF EXISTS "Users can manage own albums" ON albums;

-- Create policies for albums
CREATE POLICY "Users can view own albums" 
  ON albums FOR SELECT 
  USING (auth.uid() = user_id OR is_public = true);

CREATE POLICY "Users can manage own albums" 
  ON albums FOR ALL 
  USING (auth.uid() = user_id);

-- 4. Create album_tracks table
CREATE TABLE IF NOT EXISTS album_tracks (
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

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view tracks of accessible albums" ON album_tracks;
DROP POLICY IF EXISTS "Users can manage tracks of own albums" ON album_tracks;

-- Create policies for album_tracks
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

-- 5. Create followed_artists table
CREATE TABLE IF NOT EXISTS followed_artists (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  user_id UUID REFERENCES auth.users NOT NULL,
  artist_name TEXT NOT NULL,
  followed_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(user_id, artist_name)
);

-- Enable Row Level Security
ALTER TABLE followed_artists ENABLE ROW LEVEL SECURITY;

-- Drop existing policies
DROP POLICY IF EXISTS "Users can view own followed artists" ON followed_artists;
DROP POLICY IF EXISTS "Users can manage own followed artists" ON followed_artists;

-- Create policies for followed_artists
CREATE POLICY "Users can view own followed artists" 
  ON followed_artists FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage own followed artists" 
  ON followed_artists FOR ALL 
  USING (auth.uid() = user_id);

-- Create indexes for better performance
CREATE INDEX IF NOT EXISTS liked_songs_user_id_idx ON liked_songs(user_id);
CREATE INDEX IF NOT EXISTS albums_user_id_idx ON albums(user_id);
CREATE INDEX IF NOT EXISTS album_tracks_album_id_idx ON album_tracks(album_id);
CREATE INDEX IF NOT EXISTS followed_artists_user_id_idx ON followed_artists(user_id);

-- Success message
SELECT 'Database setup completed successfully! Tables created without triggers.' as message;