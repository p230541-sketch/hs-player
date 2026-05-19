# Quick Setup Checklist - Enable Email OTP

## 🎯 5-Minute Setup

### Step 1: Open Supabase Dashboard
```
🔗 https://supabase.com/dashboard/project/YOUR_PROJECT_ID
```
- [ ] Logged in to Supabase
- [ ] Project opened

### Step 2: Navigate to Email Settings
```
Left Sidebar → Authentication → Providers → Email
```
- [ ] Clicked "Authentication"
- [ ] Clicked "Providers"
- [ ] Clicked "Email" to expand

### Step 3: Enable Email OTP
```
☑️ Enable Email OTP
```
- [ ] Checked "Enable Email OTP" checkbox
- [ ] Set OTP Expiry: `600` seconds
- [ ] OTP Length: `6` digits (default)
- [ ] Clicked "Save" button

### Step 4: Test in App
```
flutter run -d windows
```
- [ ] App running
- [ ] Clicked "Forgot Password?"
- [ ] Entered email
- [ ] Received 6-digit code in email
- [ ] Entered code in app
- [ ] Set new password
- [ ] Signed in successfully

## ✅ Done!

If all checkboxes are checked, your OTP password reset is working! 🎉

---

## 🚨 Common Issues

### ❌ "Enable Email OTP" not visible
**Fix:** Make sure you clicked on "Email" to expand its settings

### ❌ Email not received
**Fix:** Check spam folder, wait 1-2 minutes

### ❌ Code doesn't work
**Fix:** Code expires in 10 minutes, request new one

---

## 📞 Quick Links

- **Providers Page:** https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/providers
- **Email Templates:** https://supabase.com/dashboard/project/YOUR_PROJECT_ID/auth/templates
- **Full Guide:** See `SUPABASE_ENABLE_EMAIL_OTP.md`
