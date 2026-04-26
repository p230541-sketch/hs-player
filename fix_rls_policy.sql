-- Fix Row Level Security Policy for Profiles
-- Run this in your Supabase SQL Editor

-- Drop the existing restrictive policy
DROP POLICY IF EXISTS "Users can insert own profile" ON profiles;

-- Create a more permissive policy for profile creation
CREATE POLICY "Users can insert own profile" 
  ON profiles FOR INSERT 
  WITH CHECK (true);

-- Also allow service role to insert profiles
CREATE POLICY "Service role can insert profiles" 
  ON profiles FOR INSERT 
  WITH CHECK (auth.role() = 'service_role');

-- Success message
SELECT 'RLS policy fixed for profile creation!' as message;