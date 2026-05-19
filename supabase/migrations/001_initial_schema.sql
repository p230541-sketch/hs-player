-- ============================================================
-- HS Player — Complete Database Schema (FIXED)
-- ============================================================
-- HOW TO RUN:
--   Supabase Dashboard → SQL Editor → New query → paste → Run
-- This script is fully idempotent — safe to run multiple times.
-- ============================================================


-- ── 1. profiles ──────────────────────────────────────────────
-- One row per user, auto-created by trigger on signup.
create table if not exists public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  username    text,
  avatar_url  text,
  created_at  timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Users can read and write only their own profile row.
drop policy if exists "profiles: owner access" on public.profiles;
create policy "profiles: owner access"
  on public.profiles
  for all
  using  (id = auth.uid())
  with check (id = auth.uid());


-- ── 2. liked_songs ───────────────────────────────────────────
create table if not exists public.liked_songs (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  song_title    text not null,
  artist        text,
  duration      text,
  audio_url     text,
  thumbnail_url text,
  liked_at      timestamptz not null default now()
);

alter table public.liked_songs enable row level security;

drop policy if exists "liked_songs: owner access" on public.liked_songs;
create policy "liked_songs: owner access"
  on public.liked_songs
  for all
  using  (user_id = auth.uid())
  with check (user_id = auth.uid());

-- Speed up per-user queries
create index if not exists liked_songs_user_id_idx
  on public.liked_songs (user_id, liked_at desc);


-- ── 3. queue ─────────────────────────────────────────────────
create table if not exists public.queue (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  song_title    text not null,
  artist        text,
  duration      text,
  audio_url     text,
  thumbnail_url text,
  position      integer not null default 0,
  added_at      timestamptz not null default now()
);

alter table public.queue enable row level security;

drop policy if exists "queue: owner access" on public.queue;
create policy "queue: owner access"
  on public.queue
  for all
  using  (user_id = auth.uid())
  with check (user_id = auth.uid());

create index if not exists queue_user_id_idx
  on public.queue (user_id, position asc);


-- ── 4. albums ────────────────────────────────────────────────
create table if not exists public.albums (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users(id) on delete cascade,
  name          text not null,
  description   text,
  cover_color_1 text not null default '#8B5CF6',
  cover_color_2 text not null default '#6D28D9',
  is_public     boolean not null default false,
  created_at    timestamptz not null default now()
);

alter table public.albums enable row level security;

drop policy if exists "albums: owner access" on public.albums;
create policy "albums: owner access"
  on public.albums
  for all
  using  (user_id = auth.uid())
  with check (user_id = auth.uid());

create index if not exists albums_user_id_idx
  on public.albums (user_id, created_at desc);


-- ── 5. album_tracks ──────────────────────────────────────────
create table if not exists public.album_tracks (
  id            uuid primary key default gen_random_uuid(),
  album_id      uuid not null references public.albums(id) on delete cascade,
  song_title    text not null,
  artist        text,
  duration      text,
  audio_url     text,
  thumbnail_url text,
  track_number  integer not null default 1,
  added_at      timestamptz not null default now()
);

alter table public.album_tracks enable row level security;

-- Users can access album_tracks only for albums they own.
drop policy if exists "album_tracks: owner access" on public.album_tracks;
create policy "album_tracks: owner access"
  on public.album_tracks
  for all
  using (
    album_id in (
      select id from public.albums where user_id = auth.uid()
    )
  )
  with check (
    album_id in (
      select id from public.albums where user_id = auth.uid()
    )
  );

create index if not exists album_tracks_album_id_idx
  on public.album_tracks (album_id, track_number asc);


-- ── 6. followed_artists ──────────────────────────────────────
create table if not exists public.followed_artists (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users(id) on delete cascade,
  artist_name text not null,
  followed_at timestamptz not null default now(),
  unique (user_id, artist_name)
);

alter table public.followed_artists enable row level security;

drop policy if exists "followed_artists: owner access" on public.followed_artists;
create policy "followed_artists: owner access"
  on public.followed_artists
  for all
  using  (user_id = auth.uid())
  with check (user_id = auth.uid());

create index if not exists followed_artists_user_id_idx
  on public.followed_artists (user_id);


-- ── 7. Auto-create profile on signup ─────────────────────────
-- This trigger fires whenever a new row is inserted into auth.users
-- (i.e. every time someone signs up). It creates the matching profile row.
-- Using security definer so it runs with elevated privileges.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  insert into public.profiles (id, username)
  values (
    new.id,
    coalesce(
      new.raw_user_meta_data ->> 'username',
      split_part(new.email, '@', 1)
    )
  )
  on conflict (id) do nothing;
  return new;
end;
$$;

-- Drop and recreate the trigger so this script is idempotent.
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row
  execute procedure public.handle_new_user();


-- ── Done ─────────────────────────────────────────────────────
-- Tables created:
--   public.profiles
--   public.liked_songs
--   public.queue
--   public.albums
--   public.album_tracks
--   public.followed_artists
--
-- RLS enabled on all tables with per-user policies.
-- Trigger: on_auth_user_created → auto-creates profile on signup.
