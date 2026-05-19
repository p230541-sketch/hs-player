-- ============================================================
-- Database Diagnostics - Run this in Supabase SQL Editor
-- ============================================================

-- 1. Check if profiles table exists
SELECT 'Profiles table exists' as check_name, 
       EXISTS (
         SELECT FROM information_schema.tables 
         WHERE table_schema = 'public' 
         AND table_name = 'profiles'
       ) as result;

-- 2. Check if handle_new_user function exists
SELECT 'Function exists' as check_name,
       EXISTS (
         SELECT FROM pg_proc 
         WHERE proname = 'handle_new_user'
       ) as result;

-- 3. Check if trigger exists
SELECT 'Trigger exists' as check_name,
       EXISTS (
         SELECT FROM pg_trigger 
         WHERE tgname = 'on_auth_user_created'
       ) as result;

-- 4. List all public tables
SELECT 'Public tables' as info, table_name 
FROM information_schema.tables 
WHERE table_schema = 'public'
ORDER BY table_name;

-- 5. Check function definition (look for syntax errors)
SELECT 'Function definition' as info, 
       proname as function_name,
       pg_get_functiondef(oid) as definition
FROM pg_proc 
WHERE proname = 'handle_new_user';

-- 6. Check trigger details
SELECT 'Trigger details' as info,
       tgname as trigger_name,
       tgrelid::regclass as table_name,
       tgenabled as enabled
FROM pg_trigger 
WHERE tgname = 'on_auth_user_created';

-- 7. Count existing profiles
SELECT 'Profile count' as info, COUNT(*) as count 
FROM public.profiles;

-- 8. Check RLS policies on profiles
SELECT 'RLS Policies' as info,
       schemaname,
       tablename,
       policyname,
       permissive,
       roles,
       cmd
FROM pg_policies
WHERE tablename = 'profiles';
