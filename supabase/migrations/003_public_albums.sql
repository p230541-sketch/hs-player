-- ════════════════════════════════════════════════════════════════════
-- HS Player — Migration 003: Public album discovery
--
-- Adds read-only Row Level Security policies so any signed-in user can
-- browse albums that their owner marked as public (is_public = true),
-- read those albums' tracks, and see the owner's username.
--
-- These are ADDITIVE SELECT policies. Postgres RLS combines multiple
-- permissive policies with OR, so the existing "owner access" policies
-- continue to grant owners full read/write on their own rows.
--
-- Run this in the Supabase SQL Editor after 001_initial_schema.sql.
-- ════════════════════════════════════════════════════════════════════

-- ── Public albums are readable by everyone signed in ─────────────────
drop policy if exists "albums: public read" on public.albums;
create policy "albums: public read"
  on public.albums
  for select
  to authenticated
  using (is_public = true);

-- ── Tracks of public albums are readable by everyone signed in ───────
drop policy if exists "album_tracks: public read" on public.album_tracks;
create policy "album_tracks: public read"
  on public.album_tracks
  for select
  to authenticated
  using (
    album_id in (
      select id from public.albums where is_public = true
    )
  );

-- ── Profiles are readable by everyone (username/avatar only matter) ──
-- Needed to display "playlist by <username>" on the Explore feed.
drop policy if exists "profiles: public read" on public.profiles;
create policy "profiles: public read"
  on public.profiles
  for select
  to authenticated
  using (true);

-- Helpful index for the discovery query (newest public albums first).
create index if not exists albums_public_idx
  on public.albums (is_public, created_at desc);
