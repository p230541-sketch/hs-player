# HS Player — Documentation Index

All setup and configuration docs for HS Player.

## Getting started
1. **[SETUP_GUIDE.md](SETUP_GUIDE.md)** — Complete installation & configuration walkthrough
2. **[QUICK_SETUP_CHECKLIST.md](QUICK_SETUP_CHECKLIST.md)** — Fast setup for experienced developers

## Configuration
- **[JAMENDO_CLIENT_ID_SETUP.md](JAMENDO_CLIENT_ID_SETUP.md)** — Get and configure your Jamendo API client ID
- **[SUPABASE_ENABLE_EMAIL_OTP.md](SUPABASE_ENABLE_EMAIL_OTP.md)** — Enable email / OTP authentication

## Database migrations
Run these in order in the Supabase SQL Editor (`../supabase/migrations/`):

| File | Purpose |
|------|---------|
| `001_initial_schema.sql` | Core tables (profiles, liked_songs, queue, albums, album_tracks) + RLS |
| `002_disable_trigger.sql` | Signup trigger fix |
| `003_public_albums.sql` | Public playlist discovery (Explore) |
| `004_avatars.sql` | Avatar storage bucket + policies |

## Project reference (repo root)
- **[../README.md](../README.md)** — Overview & features
- **[../TECHNOLOGIES_USED.md](../TECHNOLOGIES_USED.md)** — Tech stack & packages
- **[../ARCHITECTURE_DIAGRAM.md](../ARCHITECTURE_DIAGRAM.md)** — Architecture & data flow
- **[../SECURITY.md](../SECURITY.md)** — Handling API keys & credentials

## External links
- [Supabase Dashboard](https://supabase.com/dashboard)
- [Jamendo Developer Portal](https://developer.jamendo.com)
- [Flutter Documentation](https://flutter.dev/docs)
