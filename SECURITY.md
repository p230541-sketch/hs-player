# 🔐 Security Guidelines

## ⚠️ Important: Configuration Files

This project uses **sensitive API keys and credentials** that should **NOT** be committed to GitHub.

---

## 🚨 Files That Should NEVER Be Committed

### Already Ignored (in `.gitignore`)
- ✅ `lib/config/supabase_config.dart` - Contains Supabase credentials
- ✅ `lib/config/jamendo_config.dart` - Contains Jamendo API key
- ✅ `.env` and `.env.*` - Environment variables
- ✅ `*.key`, `*.pem`, `*.p12`, `*.jks` - Certificate files
- ✅ `keystore.properties` - Android signing keys

### What's Exposed in This Repository
⚠️ **WARNING**: The current repository contains:
- `lib/config/supabase_config.dart` with **real credentials**
- `lib/services/jamendo_service.dart` with **hardcoded API key**

**These should be removed before making the repository public!**

---

## 🛠️ Setup Instructions for New Contributors

### 1. Clone the Repository
```bash
git clone <repository-url>
cd hs_player
```

### 2. Create Configuration Files

#### Supabase Configuration
```bash
# Copy the example file
cp lib/config/supabase_config.dart.example lib/config/supabase_config.dart
```

Then edit `lib/config/supabase_config.dart` and add your credentials:
- Get your Supabase URL and Anon Key from [Supabase Dashboard](https://supabase.com/dashboard)
- Navigate to: Settings → API
- Copy the values

#### Jamendo Configuration
```bash
# Copy the example file
cp lib/config/jamendo_config.dart.example lib/config/jamendo_config.dart
```

Then edit `lib/config/jamendo_config.dart` and add your API key:
- Get your Client ID from [Jamendo Developer Portal](https://developer.jamendo.com)
- Sign up and create an application
- Copy the Client ID

### 3. Install Dependencies
```bash
flutter pub get
```

### 4. Run the App
```bash
flutter run
```

---

## 🔒 Security Best Practices

### For Repository Owners

#### Before Making Repository Public:

1. **Remove Sensitive Files from Git History**
   ```bash
   # Remove file from all commits
   git filter-branch --force --index-filter \
     "git rm --cached --ignore-unmatch lib/config/supabase_config.dart" \
     --prune-empty --tag-name-filter cat -- --all
   
   # Force push (WARNING: This rewrites history!)
   git push origin --force --all
   ```

2. **Rotate All Credentials**
   - Generate new Supabase Anon Key
   - Generate new Jamendo Client ID
   - Update your local config files

3. **Verify .gitignore**
   ```bash
   # Check what would be committed
   git status
   
   # Ensure config files are ignored
   git check-ignore lib/config/supabase_config.dart
   # Should output: lib/config/supabase_config.dart
   ```

### For All Developers

1. **Never Commit Credentials**
   - Always use `.example` template files
   - Keep real credentials in ignored files

2. **Use Environment Variables (Optional)**
   ```dart
   // Instead of hardcoding:
   static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
   ```

3. **Check Before Committing**
   ```bash
   # Review what you're about to commit
   git diff --cached
   
   # Look for sensitive patterns
   git diff --cached | grep -i "key\|secret\|password\|token"
   ```

4. **Use Git Hooks (Optional)**
   Create `.git/hooks/pre-commit`:
   ```bash
   #!/bin/bash
   # Prevent committing config files
   if git diff --cached --name-only | grep -q "lib/config/.*_config.dart$"; then
     echo "❌ Error: Attempting to commit config file!"
     echo "Please use .example files instead."
     exit 1
   fi
   ```

---

## 🔑 What's Safe to Share?

### ✅ Safe (Public)
- Supabase **Anon Key** (with proper RLS policies)
- Jamendo **Client ID** (public API key)
- Database schema (without data)
- Application code

### ❌ Never Share (Private)
- Supabase **Service Role Key** (admin access)
- Supabase **JWT Secret**
- Database passwords
- Private keys and certificates
- User data or credentials

---

## 🚨 If Credentials Are Leaked

### Immediate Actions:

1. **Rotate Credentials Immediately**
   - Supabase: Dashboard → Settings → API → Reset Keys
   - Jamendo: Developer Portal → Regenerate Client ID

2. **Check for Unauthorized Access**
   - Supabase: Dashboard → Logs
   - Look for suspicious activity

3. **Update All Deployments**
   - Update production environment variables
   - Redeploy applications

4. **Notify Team**
   - Inform all developers
   - Update documentation

---

## 📚 Additional Resources

- [Supabase Security Best Practices](https://supabase.com/docs/guides/auth/row-level-security)
- [GitHub: Removing Sensitive Data](https://docs.github.com/en/authentication/keeping-your-account-and-data-secure/removing-sensitive-data-from-a-repository)
- [OWASP: Secrets Management](https://cheatsheetseries.owasp.org/cheatsheets/Secrets_Management_Cheat_Sheet.html)

---

## ✅ Security Checklist

Before making repository public:

- [ ] Remove `lib/config/supabase_config.dart` from git history
- [ ] Remove hardcoded API keys from `lib/services/jamendo_service.dart`
- [ ] Create `.example` template files
- [ ] Update `.gitignore` to ignore config files
- [ ] Rotate all API keys and credentials
- [ ] Update README with setup instructions
- [ ] Test setup process with fresh clone
- [ ] Enable branch protection rules
- [ ] Set up secret scanning (GitHub Advanced Security)

---

**Last Updated**: 2026-05-19  
**Status**: ⚠️ Repository contains sensitive credentials - DO NOT make public yet!
