# Login Troubleshooting Guide

## "Invalid login credentials" Error

This error appears when you try to log in with `seebafidi956@gmail.com`. Here's why and how to fix it:

---

## Most Likely Causes:

### 1. ✉️ Email Not Verified (Most Common)

**Problem:** Supabase requires email verification before you can log in.

**Solution:**
1. Check your email inbox for `seebafidi956@gmail.com`
2. Look for an email from Supabase (check spam folder too!)
3. Click the verification link in the email
4. **Then** try logging in again

**Note:** On mobile, the verification link will open your app automatically. On desktop, it might open a browser.

---

### 2. 🆕 Account Doesn't Exist Yet

**Problem:** You're trying to log in but haven't signed up yet.

**Solution:**
1. Click "Don't have an account? Sign up"
2. Enter your email, password, and username
3. Click "Sign Up"
4. Check your email for verification
5. Click the verification link
6. Now you can log in!

---

### 3. 🔑 Wrong Password

**Problem:** The password you entered doesn't match.

**Solution:**
1. Make sure Caps Lock is off
2. Try typing the password carefully
3. If you forgot it, click "Forgot your password?"
4. Follow the password reset instructions

---

## How to Test Right Now:

### Option A: Sign Up with a New Account
1. Click "Don't have an account? Sign up"
2. Use email: `seebafidi956@gmail.com`
3. Create a password (at least 6 characters)
4. Enter a username
5. Click "Sign Up"
6. **Check your email** and verify

### Option B: Use Google Sign In
1. Click "Continue with Google"
2. Select your Google account
3. No email verification needed!
4. You're logged in instantly ✨

---

## Checking Email Verification Status

### In Supabase Dashboard:
1. Go to: https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/auth/users
2. Find your email in the users list
3. Check the "Email Confirmed" column
4. If it says "No" or is empty, you need to verify your email

---

## Email Verification Not Working?

### If you didn't receive the email:

1. **Check spam folder** - Supabase emails sometimes go to spam
2. **Wait a few minutes** - Emails can take 2-5 minutes to arrive
3. **Resend verification** - Sign up again (it will resend the email)

### If the verification link doesn't work:

**On Desktop (Windows):**
- The link might open a browser showing an error
- This is normal - the verification still worked
- Just close the browser and try logging in

**On Mobile:**
- The link should open your app automatically
- If it says "localhost can't be reached", that's the old issue
- Make sure you added the redirect URL to Supabase dashboard:
  - Go to: https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/auth/url-configuration
  - Add: `io.supabase.vibestream://login-callback`
  - Save and try again

---

## Quick Fix: Disable Email Verification (Testing Only)

⚠️ **Not recommended for production, but useful for testing:**

1. Go to: https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/auth/providers
2. Click on "Email" provider
3. Uncheck "Confirm email"
4. Save
5. Now you can sign up and log in immediately without email verification

**Remember to re-enable this later for security!**

---

## Testing Checklist:

- [ ] I clicked "Sign up" (not "Sign in")
- [ ] I entered a valid email address
- [ ] I created a password (at least 6 characters)
- [ ] I entered a username
- [ ] I checked my email inbox (and spam folder)
- [ ] I clicked the verification link in the email
- [ ] I waited for the verification to complete
- [ ] Now I'm trying to log in with the same email/password

---

## Alternative: Use Google Sign In

The easiest way to test right now:

1. Click "Continue with Google"
2. Select your Google account
3. Done! No email verification needed

**Note:** Google Sign In requires configuration in Supabase dashboard. If it doesn't work, follow the setup guide in `SUPABASE_AUTH_UI_SETUP.md`.

---

## Still Having Issues?

Check the Flutter console logs:
```bash
# Look for error messages in the terminal where you ran "flutter run"
```

Common error messages:
- `Invalid login credentials` = Email not verified or wrong password
- `Email not confirmed` = You need to verify your email
- `User already registered` = Account exists, try logging in instead
- `Network error` = Check your internet connection

---

## Summary

**The most common issue is:** You're trying to log in before verifying your email.

**Quick solution:**
1. Check your email for the verification link
2. Click it
3. Try logging in again

Or just use Google Sign In for instant access! 🚀
