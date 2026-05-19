-- ============================================================
-- Disable Broken Trigger (App handles profile creation instead)
-- ============================================================
-- Run this in Supabase SQL Editor to disable the trigger
-- The app will create profiles manually during signup
-- ============================================================

-- Disable the trigger (don't delete it, just disable)
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Keep the function but don't use it
-- (We might fix and re-enable it later)

-- Verify trigger is gone
SELECT 'Trigger disabled' as status, 
       NOT EXISTS (
         SELECT FROM pg_trigger 
         WHERE tgname = 'on_auth_user_created'
       ) as success;

-- Make sure profiles table exists with correct structure
CREATE TABLE IF NOT EXISTS public.profiles (
  id          uuid primary key references auth.users(id) on delete cascade,
  username    text,
  avatar_url  text,
  created_at  timestamptz not null default now()
);

-- Enable RLS
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;

-- Drop and recreate the policy
DROP POLICY IF EXISTS "profiles: owner access" ON public.profiles;
CREATE POLICY "profiles: owner access"
  ON public.profiles
  FOR ALL
  USING (id = auth.uid())
  WITH CHECK (id = auth.uid());

-- Verify table exists
SELECT 'Profiles table ready' as status, 
       EXISTS (
         SELECT FROM information_schema.tables 
         WHERE table_schema = 'public' 
         AND table_name = 'profiles'
       ) as success;
