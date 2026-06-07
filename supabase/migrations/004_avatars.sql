-- ════════════════════════════════════════════════════════════════════
-- HS Player — Migration 004: Profile photo (avatar) storage
--
-- Creates a public "avatars" storage bucket and RLS policies so each user
-- can upload/replace/delete their own avatar (files are namespaced under a
-- folder named after their user id), while everyone can read them.
--
-- Run in the Supabase SQL Editor after the earlier migrations.
-- ════════════════════════════════════════════════════════════════════

-- Public bucket so avatar URLs can be served directly.
insert into storage.buckets (id, name, public)
values ('avatars', 'avatars', true)
on conflict (id) do nothing;

-- Anyone signed in (or public, since bucket is public) can read avatars.
drop policy if exists "avatars: public read" on storage.objects;
create policy "avatars: public read"
  on storage.objects
  for select
  using (bucket_id = 'avatars');

-- A user may upload only into their own folder: avatars/<uid>/...
drop policy if exists "avatars: insert own" on storage.objects;
create policy "avatars: insert own"
  on storage.objects
  for insert
  to authenticated
  with check (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- A user may overwrite their own avatar.
drop policy if exists "avatars: update own" on storage.objects;
create policy "avatars: update own"
  on storage.objects
  for update
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- A user may delete their own avatar.
drop policy if exists "avatars: delete own" on storage.objects;
create policy "avatars: delete own"
  on storage.objects
  for delete
  to authenticated
  using (
    bucket_id = 'avatars'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
