# Enable Email OTP in Supabase Dashboard - Step by Step Guide

## 🎯 Goal
Enable Email OTP (One-Time Password) in Supabase so users can reset their password using a 6-digit code sent to their email.

## ⚠️ Important Note
Supabase's Email OTP feature is designed for **passwordless login**, not password reset. However, we use it as a workaround:
1. User requests password reset → We send OTP via `signInWithOtp()`
2. User enters OTP → They get signed in
3. User sets new password → They update their password while signed in

This achieves the same goal: user proves identity with OTP, then changes password.

## 📋 Prerequisites
- Supabase account (you already have this)
- Your project: `YOUR_PROJECT_ID`
- Dashboard URL: https://supabase.com/dashboard/project/YOUR_PROJECT_ID

---

## 🚀 Step-by-Step Instructions

### Step 1: Open Supabase Dashboard

1. Go to: **https://supabase.com/dashboard**
2. Sign in with your account
3. You should see your project: **YOUR_PROJECT_ID**
4. Click on your project to open it

**Direct link to your project:**
```
https://supabase.com/dashboard/project/YOUR_PROJECT_ID
```

---

### Step 2: Navigate to Authentication Settings

1. In the left sidebar, look for **"Authentication"** (🔐 icon)
2. Click on **"Authentication"**
3. You'll see several sub-menu items:
   - Users
   - Policies
   - **Providers** ← Click this one
   - Email Templates
   - URL Configuration
   - Rate Limits

4. Click on **"Providers"**

**Direct link:**
```
https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/providers
```

---

### Step 3: Configure Email Provider

1. On the Providers page, you'll see a list of authentication providers
2. Look for **"Email"** in the list (should be at the top)
3. Click on **"Email"** to expand its settings

You should see several options:
- ✅ Enable Email provider (should already be checked)
- ✅ Confirm email (may be checked)
- ⬜ **Enable Email OTP** ← This is what we need!

---

### Step 4: Enable Email OTP

1. Find the checkbox labeled **"Enable Email OTP"**
2. **Check this box** ✅
3. You'll see additional settings appear:

   **OTP Expiry Time:**
   - Default: 3600 seconds (1 hour)
   - **Recommended: 600 seconds (10 minutes)**
   - Change this to `600`

   **OTP Length:**
   - Default: 6 digits
   - Keep this as `6`

4. Click **"Save"** button at the bottom

---

### Step 5: Verify Settings

After saving, verify these settings are correct:

```
✅ Enable Email provider: CHECKED
✅ Enable Email OTP: CHECKED
✅ OTP Expiry: 600 seconds
✅ OTP Length: 6 digits
```

---

### Step 6: Configure Email Templates (Optional but Recommended)

1. In the left sidebar under Authentication, click **"Email Templates"**
2. You'll see several templates:
   - Confirm signup
   - Invite user
   - **Magic Link** ← This is used for OTP emails
   - Change Email Address
   - Reset Password

3. Click on **"Magic Link"** template
4. You can customize the email that users receive

**Recommended Email Template:**

```html
<h2>Password Reset Code</h2>
<p>Hi there,</p>
<p>You requested to reset your password for HS Player.</p>
<p>Your verification code is:</p>
<h1 style="font-size: 32px; letter-spacing: 5px; font-family: monospace;">{{ .Token }}</h1>
<p><strong>This code will expire in 10 minutes.</strong></p>
<p>If you didn't request this, please ignore this email.</p>
<br>
<p>Thanks,<br>HS Player Team</p>
```

5. Click **"Save"** after editing

**Direct link:**
```
https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/templates
```

---

### Step 7: Test Email Delivery (Optional)

1. Go to **Authentication → Users**
2. Find your test user or create one
3. Click on the user
4. Click **"Send Magic Link"** to test email delivery
5. Check your email inbox to verify emails are being delivered

**Direct link:**
```
https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/users
```

---

## ✅ Verification Checklist

After completing the steps above, verify:

- [ ] Email OTP is enabled
- [ ] OTP expiry is set to 600 seconds (10 minutes)
- [ ] OTP length is 6 digits
- [ ] Email template is customized (optional)
- [ ] Test email was received (optional)

---

## 🧪 Test the OTP Flow in Your App

1. **Run your app**
   ```bash
   flutter run -d windows
   ```

2. **Go to login screen**

3. **Click "Forgot Password?"**

4. **Enter your email** (use the email you registered with)

5. **Click "Send Code"**

6. **Check your email inbox**
   - Look for email from Supabase
   - Subject: "Password Reset Code" or "Magic Link"
   - You should see a 6-digit code (e.g., "123456")

7. **Enter the code in the app**
   - Type the 6 digits in the boxes
   - Should auto-focus to next box

8. **Set new password**
   - Enter new password
   - Confirm password
   - Click "Update Password"

9. **Sign in with new password**
   - Should work! ✅

---

## 🔧 Troubleshooting

### Issue: "Enable Email OTP" option not visible

**Solution:**
- Make sure you're on the **Providers** page, not the main Authentication page
- Click on "Email" to expand its settings
- Scroll down to see all options

### Issue: Email not received

**Solutions:**
1. **Check spam/junk folder**
2. **Wait 1-2 minutes** (email delivery can be delayed)
3. **Verify email settings:**
   - Go to: Authentication → Email Templates
   - Check if "Magic Link" template is enabled
4. **Check Supabase email quota:**
   - Free tier: 3 emails per hour per user
   - If exceeded, wait 1 hour

### Issue: "Rate limit exceeded"

**Solution:**
- Go to: Authentication → Rate Limits
- Check "Email OTP" rate limit
- Default: 3 attempts per hour
- For testing, you can temporarily increase this

### Issue: OTP code doesn't work

**Solutions:**
1. **Check if code expired** (10 minutes)
2. **Make sure you're using the latest code** (if you clicked "Resend")
3. **Check for typos** (code is case-sensitive)
4. **Try requesting a new code**

---

## 📸 Visual Guide

### What You're Looking For:

**Authentication → Providers → Email:**
```
┌─────────────────────────────────────────┐
│ Email Provider Settings                 │
├─────────────────────────────────────────┤
│ ✅ Enable Email provider                │
│ ✅ Confirm email                         │
│ ✅ Enable Email OTP  ← CHECK THIS!      │
│                                         │
│ OTP Expiry: [600] seconds               │
│ OTP Length: [6] digits                  │
│                                         │
│ [ Save ]                                │
└─────────────────────────────────────────┘
```

---

## 🎯 Quick Links

| Page | URL |
|------|-----|
| **Project Dashboard** | https://supabase.com/dashboard/project/YOUR_PROJECT_ID |
| **Auth Providers** | https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/providers |
| **Email Templates** | https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/templates |
| **Users** | https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/users |
| **Rate Limits** | https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/rate-limits |

---

## 📝 Summary

**What you need to do:**
1. ✅ Go to Supabase Dashboard
2. ✅ Navigate to: Authentication → Providers → Email
3. ✅ Check "Enable Email OTP"
4. ✅ Set OTP Expiry to 600 seconds
5. ✅ Click Save
6. ✅ Test in your app

**That's it!** Once Email OTP is enabled, your app's password reset flow will work perfectly! 🎉

---

## 🆘 Need More Help?

If you're still having trouble:

1. **Take a screenshot** of your Supabase Authentication → Providers → Email page
2. **Check the browser console** for any errors
3. **Check your app logs** when testing OTP flow
4. **Verify your Supabase project URL** matches your project ID

The most common issue is simply forgetting to check the "Enable Email OTP" checkbox. Make sure it's checked and saved! ✅
