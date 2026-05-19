# HS Player Documentation

Complete documentation for setting up and using HS Player.

## 📚 Getting Started

### Essential Guides

1. **[Setup Guide](SETUP_GUIDE.md)** ⭐
   - Complete installation instructions
   - Supabase configuration
   - Jamendo API setup
   - First-time setup walkthrough

2. **[Quick Setup Checklist](QUICK_SETUP_CHECKLIST.md)** ⚡
   - Fast setup for experienced developers
   - Minimal steps to get running
   - Configuration checklist

## 🔧 Configuration

### Backend Setup

- **[Jamendo Client ID Setup](JAMENDO_CLIENT_ID_SETUP.md)**
  - How to get your Jamendo API key
  - API configuration
  - Rate limits and usage

- **[Supabase Email OTP](SUPABASE_ENABLE_EMAIL_OTP.md)**
  - Enable email authentication
  - Configure OTP settings
  - Email templates

### Database

- **[Signup Fix Guide](SIGNUP_FIX_FINAL.md)**
  - Fix "Database error saving new user"
  - Database migration instructions
  - Troubleshooting signup issues

## 🎨 Features

### Completed Features

- ✅ Music streaming from Jamendo
- ✅ User authentication with Supabase
- ✅ Library management (liked songs, albums, queue)
- ✅ Local music file support
- ✅ Dark and light themes
- ✅ Password reset with OTP
- ✅ Cross-platform support

### Feature Documentation

- **[Jamendo Integration](JAMENDO_INTEGRATION_COMPLETE.md)**
  - How music streaming works
  - API integration details
  - Search and playback features

- **[Light Theme](LIGHT_THEME_COMPLETE.md)**
  - Theme switching
  - Color schemes
  - UI customization

## 📖 Additional Resources

### Documentation Index

See **[INDEX.md](INDEX.md)** for a complete list of all documentation files.

### Archived Documentation

Historical development documentation is available in the **[ARCHIVE](ARCHIVE/)** folder. These files document the development process but are not needed for using the application.

## 🆘 Getting Help

### Common Issues

1. **Signup fails with database error**
   - See [SIGNUP_FIX_FINAL.md](SIGNUP_FIX_FINAL.md)

2. **Music won't play**
   - Check Jamendo API configuration
   - Verify internet connection
   - Check API rate limits

3. **Can't sign in**
   - Verify email is confirmed
   - Check Supabase configuration
   - See authentication setup guides

### Quick Fixes

Most issues can be resolved by:
1. Running the database migrations
2. Verifying configuration files
3. Restarting the application

## 🔗 Quick Links

- [Main README](../README.md)
- [Supabase Dashboard](https://supabase.com/dashboard)
- [Jamendo Developer Portal](https://developer.jamendo.com)
- [Flutter Documentation](https://flutter.dev/docs)

## 📝 Documentation Structure

```
docs/
├── README.md                      # This file
├── INDEX.md                       # Complete documentation index
├── SETUP_GUIDE.md                 # Main setup guide
├── QUICK_SETUP_CHECKLIST.md       # Quick setup steps
├── JAMENDO_CLIENT_ID_SETUP.md     # Jamendo API setup
├── JAMENDO_INTEGRATION_COMPLETE.md # Jamendo integration details
├── SUPABASE_ENABLE_EMAIL_OTP.md   # Supabase email config
├── SIGNUP_FIX_FINAL.md            # Signup troubleshooting
├── LIGHT_THEME_COMPLETE.md        # Theme documentation
└── ARCHIVE/                       # Historical documentation
    └── ...                        # Development history files
```

## 🎯 Next Steps

1. Follow the [Setup Guide](SETUP_GUIDE.md) to install and configure the app
2. Check the [Quick Setup Checklist](QUICK_SETUP_CHECKLIST.md) for a fast setup
3. Read feature-specific guides as needed
4. Refer to troubleshooting guides if you encounter issues

---

**Need more help?** Check the [INDEX.md](INDEX.md) for a complete list of available documentation.
