/// Supabase Configuration
/// 
/// QUICK SETUP GUIDE:
/// 1. Go to https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc
/// 2. Go to Settings → API
/// 3. Copy "Project URL" and "anon public" key
/// 4. Replace the values below
/// 5. Hot reload the app (press 'r' in terminal)
/// 
/// DEEP LINKING SETUP (for email verification on mobile):
/// 1. Go to https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/auth/url-configuration
/// 2. Add this to "Redirect URLs": io.supabase.vibestream://login-callback
/// 3. Save changes
/// 
class SupabaseConfig {
  // Your Supabase Project URL (from Dashboard → Settings → API)
  static const String supabaseUrl = 'https://ansbcalsmlbfaxmucvqc.supabase.co';
  
  // Your Supabase anon public key (from Dashboard → Settings → API)
  static const String supabaseAnonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImFuc2JjYWxzbWxiZmF4bXVjdnFjIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzcyMDkxNjAsImV4cCI6MjA5Mjc4NTE2MH0.1yAAzI6JH8uyIxkjEavtkgz2R8QAQ5g6Euy49qlDhdg';
  
  // Deep link scheme for mobile app (used for email verification)
  static const String deepLinkScheme = 'io.supabase.vibestream';
  static const String redirectUrl = '$deepLinkScheme://login-callback';
  
  // Check if Supabase is configured
  static bool get isConfigured {
    return supabaseUrl.isNotEmpty &&
           supabaseAnonKey.isNotEmpty &&
           supabaseAnonKey != 'PASTE_YOUR_ANON_KEY_HERE' &&
           supabaseAnonKey.startsWith('eyJ'); // JWT tokens start with 'eyJ'
  }
  
  // Helper method to show configuration status
  static String get configStatus {
    if (!isConfigured) {
      return '❌ Supabase not configured. Get your anon key from: https://supabase.com/dashboard/project/ansbcalsmlbfaxmucvqc/settings/api';
    }
    return '✅ Supabase configured and ready';
  }
}
