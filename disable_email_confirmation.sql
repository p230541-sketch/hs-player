-- Temporarily disable email confirmation for development
-- Run this in your Supabase SQL Editor

-- This allows users to sign up and log in immediately without email verification
-- WARNING: Only use this for development, not production!

-- You can run this SQL to disable email confirmation:
-- Go to Authentication → Settings in Supabase Dashboard
-- Or run this to check current settings:

SELECT 
  name,
  value
FROM 
  auth.config 
WHERE 
  name IN ('DISABLE_SIGNUP', 'ENABLE_EMAIL_CONFIRMATIONS');

-- To disable email confirmations, go to:
-- Supabase Dashboard → Authentication → Settings → Email Confirmations → Disable

SELECT 'Check Authentication Settings in Supabase Dashboard to disable email confirmations for development' as message;