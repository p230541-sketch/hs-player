# HS Player Documentation

Setup and configuration docs for HS Player. See **[INDEX.md](INDEX.md)** for the full list.

## Getting started
1. **[Setup Guide](SETUP_GUIDE.md)** — installation, Supabase + Jamendo configuration, first-run walkthrough
2. **[Quick Setup Checklist](QUICK_SETUP_CHECKLIST.md)** — minimal steps for experienced developers

## Configuration
- **[Jamendo Client ID Setup](JAMENDO_CLIENT_ID_SETUP.md)** — get your Jamendo API key
- **[Supabase Email OTP](SUPABASE_ENABLE_EMAIL_OTP.md)** — enable email authentication

## Database
Run the migrations in `../supabase/migrations/` in order: `001` → `002` → `003` → `004`.
See [INDEX.md](INDEX.md#database-migrations) for what each does.

## Common issues
- **Signup fails with a database error** — ensure all migrations have been applied (especially `002_disable_trigger.sql`).
- **Music won't play** — verify your Jamendo client ID and internet connection.
- **Can't sign in** — confirm your email and check the Supabase config.

## Quick links
- [Main README](../README.md)
- [Supabase Dashboard](https://supabase.com/dashboard)
- [Jamendo Developer Portal](https://developer.jamendo.com)
- [Flutter Documentation](https://flutter.dev/docs)
