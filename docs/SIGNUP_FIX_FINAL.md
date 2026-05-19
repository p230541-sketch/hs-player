# Final Fix for Signup Error

## Problem
The database trigger that creates user profiles is broken, causing signup to fail with:
```
"Database error saving new user", statusCode: 500
```

## Solution
We've changed the approach - the app now creates profiles directly instead of relying on the database trigger.

## Steps to Fix

### Step 1: Disable the Broken Trigger

1. Go to Supabase Dashboard: https://supabase.com/dashboard/project/YOUR_PROJECT_ID
2. Click **SQL Editor** in the left sidebar
3. Click **New query**
4. Copy and paste the contents of `supabase/migrations/003_disable_trigger.sql`
5. Click **Run** (or press Ctrl+Enter)

You should see:
- ✅ "Trigger disabled: true"
- ✅ "Profiles table ready: true"

### Step 2: Restart Your App

The code has been updated to handle profile creation manually. Just restart your Flutter app:

```bash
# Stop the app (Ctrl+C if running)
# Then restart it
flutter run
```

### Step 3: Test Signup

1. Try signing up with a new email address
2. It should work now! ✅
3. The profile will be created automatically by the app code

## What Changed

### Before (broken):
- Supabase trigger tried to create profile → **FAILED**
- Signup failed with 500 error

### After (fixed):
- App creates user account
- App immediately creates profile row
- If profile creation fails, it retries on first login
- Signup succeeds! ✅

## Code Changes

The `signUp()` method in `lib/services/supabase_service.dart` now:
1. Creates the user account
2. Manually inserts the profile row
3. Handles errors gracefully (profile will be created on login if it fails)

## Troubleshooting

### If signup still fails:

1. **Check if you ran the SQL migration:**
   ```sql
   -- Run this in SQL Editor to verify
   SELECT EXISTS (
     SELECT FROM pg_trigger 
     WHERE tgname = 'on_auth_user_created'
   ) as trigger_still_exists;
   ```
   Should return `false`

2. **Check if profiles table exists:**
   ```sql
   SELECT * FROM public.profiles LIMIT 1;
   ```
   Should not error

3. **Check app logs:**
   Look for these messages in your Flutter console:
   - ✅ "Sign-up response: user=..."
   - ✅ "Profile created manually for ..."

4. **Try a different email:**
   If you've tried signing up multiple times, the email might be rate-limited. Wait 60 minutes or use a different email.

### If you see "Profile creation failed":

This is OK! The warning means:
- ✅ User account was created successfully
- ⚠️ Profile creation failed (will retry on login)
- The profile will be created automatically when you sign in

## Manual Profile Creation (if needed)

If you have users without profiles, run this in SQL Editor:

```sql
-- Create profiles for all users who don't have one
INSERT INTO public.profiles (id, username, created_at)
SELECT 
  id, 
  COALESCE(raw_user_meta_data->>'username', split_part(email, '@', 1), 'user'),
  created_at
FROM auth.users
WHERE id NOT IN (SELECT id FROM public.profiles)
ON CONFLICT (id) DO NOTHING;
```

## Why This Approach is Better

1. **More reliable**: App code is easier to debug than database triggers
2. **Better error handling**: We can catch and handle errors gracefully
3. **Automatic retry**: If profile creation fails, it retries on login
4. **No database dependencies**: Works even if trigger is broken

## Next Steps

Once signup is working, you can optionally fix the trigger properly later. But for now, the app-based approach is more reliable.
