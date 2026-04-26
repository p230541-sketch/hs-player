-- Manually Verify Email Account in Supabase
-- Run this in Supabase SQL Editor: https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/editor

-- Option 1: Verify existing account by email
UPDATE auth.users
SET email_confirmed_at = NOW(),
    confirmed_at = NOW()
WHERE email = 'seebafidi956@gmail.com';

-- Option 2: If you want to create a new verified account with a simple password
-- (Uncomment the lines below if you want to use this option)

/*
-- First, delete the old unverified account if it exists
DELETE FROM auth.users WHERE email = 'seebafidi956@gmail.com';

-- Create a new verified account
-- Password will be: Test123456
INSERT INTO auth.users (
    instance_id,
    id,
    aud,
    role,
    email,
    encrypted_password,
    email_confirmed_at,
    confirmed_at,
    created_at,
    updated_at,
    raw_app_meta_data,
    raw_user_meta_data
) VALUES (
    '00000000-0000-0000-0000-000000000000',
    gen_random_uuid(),
    'authenticated',
    'authenticated',
    'seebafidi956@gmail.com',
    crypt('Test123456', gen_salt('bf')),
    NOW(),
    NOW(),
    NOW(),
    NOW(),
    '{"provider":"email","providers":["email"]}',
    '{"username":"seebafidi"}'
);

-- Create profile for the new user
INSERT INTO public.profiles (id, email, username, premium_status)
SELECT id, email, raw_user_meta_data->>'username', 'free'
FROM auth.users
WHERE email = 'seebafidi956@gmail.com';
*/

-- Check if the account is now verified
SELECT 
    email,
    email_confirmed_at,
    confirmed_at,
    created_at,
    CASE 
        WHEN email_confirmed_at IS NOT NULL THEN '✅ Verified'
        ELSE '❌ Not Verified'
    END as status
FROM auth.users
WHERE email = 'seebafidi956@gmail.com';
