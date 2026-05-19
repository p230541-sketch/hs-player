-- ============================================================
-- View All Data in HS Player Database
-- ============================================================
-- Run this in Supabase SQL Editor to see all your data
-- ============================================================

-- 1. View all users
SELECT 
  '=== USERS ===' as section,
  id,
  email,
  created_at,
  last_sign_in_at
FROM auth.users
ORDER BY created_at DESC;

-- 2. View all profiles
SELECT 
  '=== PROFILES ===' as section,
  id,
  username,
  avatar_url,
  created_at
FROM public.profiles
ORDER BY created_at DESC;

-- 3. View all liked songs
SELECT 
  '=== LIKED SONGS ===' as section,
  user_id,
  song_title,
  artist,
  duration,
  liked_at
FROM public.liked_songs
ORDER BY liked_at DESC
LIMIT 50;

-- 4. View all albums
SELECT 
  '=== ALBUMS ===' as section,
  id,
  user_id,
  name,
  description,
  created_at
FROM public.albums
ORDER BY created_at DESC;

-- 5. View all album tracks
SELECT 
  '=== ALBUM TRACKS ===' as section,
  album_id,
  song_title,
  artist,
  track_number,
  added_at
FROM public.album_tracks
ORDER BY album_id, track_number;

-- 6. View queue
SELECT 
  '=== QUEUE ===' as section,
  user_id,
  song_title,
  artist,
  position,
  added_at
FROM public.queue
ORDER BY user_id, position;

-- 7. View followed artists
SELECT 
  '=== FOLLOWED ARTISTS ===' as section,
  user_id,
  artist_name,
  followed_at
FROM public.followed_artists
ORDER BY followed_at DESC;

-- ============================================================
-- Summary Statistics
-- ============================================================

SELECT 
  '=== STATISTICS ===' as section,
  (SELECT COUNT(*) FROM auth.users) as total_users,
  (SELECT COUNT(*) FROM public.profiles) as total_profiles,
  (SELECT COUNT(*) FROM public.liked_songs) as total_liked_songs,
  (SELECT COUNT(*) FROM public.albums) as total_albums,
  (SELECT COUNT(*) FROM public.album_tracks) as total_album_tracks,
  (SELECT COUNT(*) FROM public.queue) as total_queue_items,
  (SELECT COUNT(*) FROM public.followed_artists) as total_followed_artists;

-- ============================================================
-- User Activity Summary
-- ============================================================

SELECT 
  '=== USER ACTIVITY ===' as section,
  u.email,
  p.username,
  (SELECT COUNT(*) FROM public.liked_songs WHERE user_id = u.id) as liked_songs_count,
  (SELECT COUNT(*) FROM public.albums WHERE user_id = u.id) as albums_count,
  (SELECT COUNT(*) FROM public.queue WHERE user_id = u.id) as queue_items_count,
  u.created_at as joined_at,
  u.last_sign_in_at
FROM auth.users u
LEFT JOIN public.profiles p ON u.id = p.id
ORDER BY u.created_at DESC;
