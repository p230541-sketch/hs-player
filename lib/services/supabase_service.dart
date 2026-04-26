import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models.dart';
import 'package:flutter/material.dart';

class SupabaseService {
  static SupabaseClient? _client;
  
  /// Initialize Supabase
  static Future<void> initialize() async {
    if (!SupabaseConfig.isConfigured) {
      debugPrint('⚠️ ${SupabaseConfig.configStatus}');
      debugPrint('📱 App running in offline mode - all features work locally!');
      return;
    }
    
    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        authOptions: FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _client = Supabase.instance.client;
      debugPrint('✅ Supabase initialized successfully');
      debugPrint('🌐 App now running in online mode with cloud sync!');
      
      // Listen for auth state changes (handles deep link verification)
      _client!.auth.onAuthStateChange.listen((data) {
        final event = data.event;
        if (event == AuthChangeEvent.signedIn) {
          debugPrint('✅ User signed in: ${data.session?.user.email}');
        } else if (event == AuthChangeEvent.signedOut) {
          debugPrint('👋 User signed out');
        } else if (event == AuthChangeEvent.tokenRefreshed) {
          debugPrint('🔄 Token refreshed');
        }
      });
    } catch (e) {
      debugPrint('❌ Supabase initialization failed: $e');
      debugPrint('📱 Falling back to offline mode');
    }
  }
  
  /// Get Supabase client
  static SupabaseClient? get client => _client;
  
  /// Check if Supabase is available
  static bool get isAvailable => _client != null && SupabaseConfig.isConfigured;
  
  /// Get current user
  static User? get currentUser => _client?.auth.currentUser;
  
  /// Check if user is logged in
  static bool get isLoggedIn => currentUser != null;
  
  // ==================== AUTHENTICATION ====================
  
  /// Sign up with email and password
  static Future<AuthResponse?> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    if (!isAvailable) return null;
    
    try {
      // Create user account with deep link redirect for mobile verification
      final response = await _client!.auth.signUp(
        email: email,
        password: password,
        data: {'username': username},
        emailRedirectTo: SupabaseConfig.redirectUrl,
      );
      
      // If user creation succeeded, create profile manually
      if (response.user != null) {
        try {
          // Wait a moment for the user to be fully created
          await Future.delayed(const Duration(milliseconds: 500));
          
          await _client!.from('profiles').insert({
            'id': response.user!.id,
            'email': email,
            'username': username ?? email.split('@')[0],
            'premium_status': 'free',
          });
          debugPrint('✅ Profile created successfully');
        } catch (profileError) {
          debugPrint('⚠️ Profile creation failed: $profileError');
          // Don't fail the signup if profile creation fails
          // The user account is still created successfully
        }
      }
      
      return response;
    } catch (e) {
      debugPrint('Sign up error: $e');
      rethrow;
    }
  }
  
  /// Sign in with email and password
  static Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    if (!isAvailable) return null;
    
    try {
      return await _client!.auth.signInWithPassword(
        email: email,
        password: password,
      );
    } catch (e) {
      debugPrint('Sign in error: $e');
      rethrow;
    }
  }

  /// Sign in with Google OAuth
  static Future<bool> signInWithGoogle() async {
    if (!isAvailable) return false;
    
    try {
      final success = await _client!.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: 'https://ansbcalsmlbfaxmucvqc.supabase.co/auth/v1/callback',
      );
      
      // If successful, ensure profile exists
      if (success && isLoggedIn) {
        await _ensureProfileExists();
      }
      
      return success;
    } catch (e) {
      debugPrint('Google sign in error: $e');
      return false;
    }
  }
  
  /// Ensure user profile exists (for OAuth users)
  static Future<void> _ensureProfileExists() async {
    if (!isAvailable || !isLoggedIn) return;
    
    try {
      final user = currentUser!;
      
      // Check if profile exists
      final existingProfile = await _client!
          .from('profiles')
          .select('id')
          .eq('id', user.id)
          .maybeSingle();
      
      // Create profile if it doesn't exist
      if (existingProfile == null) {
        await _client!.from('profiles').insert({
          'id': user.id,
          'email': user.email ?? '',
          'username': user.userMetadata?['full_name'] ?? 
                     user.userMetadata?['name'] ?? 
                     user.email?.split('@')[0] ?? 
                     'User',
          'avatar_url': user.userMetadata?['avatar_url'],
          'premium_status': 'free',
        });
        debugPrint('✅ Profile created for OAuth user');
      }
    } catch (e) {
      debugPrint('Error ensuring profile exists: $e');
    }
  }
  
  /// Sign out
  static Future<void> signOut() async {
    if (!isAvailable) return;
    
    try {
      await _client!.auth.signOut();
    } catch (e) {
      debugPrint('Sign out error: $e');
      rethrow;
    }
  }
  
  /// Reset password
  static Future<void> resetPassword(String email) async {
    if (!isAvailable) return;
    
    try {
      await _client!.auth.resetPasswordForEmail(email);
    } catch (e) {
      debugPrint('Reset password error: $e');
      rethrow;
    }
  }

  /// Resend verification email
  static Future<void> resendVerificationEmail(String email) async {
    if (!isAvailable) return;
    
    try {
      await _client!.auth.resend(
        type: OtpType.signup,
        email: email,
      );
    } catch (e) {
      debugPrint('Resend verification error: $e');
      rethrow;
    }
  }
  
  // ==================== LIKED SONGS ====================
  
  /// Get liked songs
  static Future<List<Track>> getLikedSongs() async {
    if (!isAvailable || !isLoggedIn) return [];
    
    try {
      final response = await _client!
          .from('liked_songs')
          .select()
          .eq('user_id', currentUser!.id)
          .order('liked_at', ascending: false);
      
      return (response as List).map((json) => Track(
        title: json['song_title'],
        artist: json['artist'],
        duration: json['duration'] ?? '0:00',
        audioUrl: json['audio_url'],
        thumbnailUrl: json['thumbnail_url'],
        coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
      )).toList();
    } catch (e) {
      debugPrint('Get liked songs error: $e');
      return [];
    }
  }
  
  /// Like a song
  static Future<bool> likeSong(Track track) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!.from('liked_songs').insert({
        'user_id': currentUser!.id,
        'song_title': track.title,
        'artist': track.artist,
        'duration': track.duration,
        'audio_url': track.audioUrl,
        'thumbnail_url': track.thumbnailUrl,
      });
      return true;
    } catch (e) {
      debugPrint('Like song error: $e');
      return false;
    }
  }
  
  /// Unlike a song
  static Future<bool> unlikeSong(String songTitle) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!
          .from('liked_songs')
          .delete()
          .eq('user_id', currentUser!.id)
          .eq('song_title', songTitle);
      return true;
    } catch (e) {
      debugPrint('Unlike song error: $e');
      return false;
    }
  }
  
  /// Check if song is liked
  static Future<bool> isSongLiked(String songTitle) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      final response = await _client!
          .from('liked_songs')
          .select('id')
          .eq('user_id', currentUser!.id)
          .eq('song_title', songTitle)
          .maybeSingle();
      
      return response != null;
    } catch (e) {
      debugPrint('Check liked song error: $e');
      return false;
    }
  }
  
  // ==================== QUEUE ====================
  
  /// Get queue
  static Future<List<Track>> getQueue() async {
    if (!isAvailable || !isLoggedIn) return [];
    
    try {
      final response = await _client!
          .from('queue')
          .select()
          .eq('user_id', currentUser!.id)
          .order('position', ascending: true);
      
      return (response as List).map((json) => Track(
        title: json['song_title'],
        artist: json['artist'],
        duration: json['duration'] ?? '0:00',
        audioUrl: json['audio_url'],
        thumbnailUrl: json['thumbnail_url'],
        coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
      )).toList();
    } catch (e) {
      debugPrint('Get queue error: $e');
      return [];
    }
  }
  
  /// Add to queue
  static Future<bool> addToQueue(Track track, int position) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!.from('queue').insert({
        'user_id': currentUser!.id,
        'song_title': track.title,
        'artist': track.artist,
        'duration': track.duration,
        'audio_url': track.audioUrl,
        'thumbnail_url': track.thumbnailUrl,
        'position': position,
      });
      return true;
    } catch (e) {
      debugPrint('Add to queue error: $e');
      return false;
    }
  }
  
  /// Clear queue
  static Future<bool> clearQueue() async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!
          .from('queue')
          .delete()
          .eq('user_id', currentUser!.id);
      return true;
    } catch (e) {
      debugPrint('Clear queue error: $e');
      return false;
    }
  }
  
  // ==================== ALBUMS ====================
  
  /// Get user albums
  static Future<List<Map<String, dynamic>>> getUserAlbums() async {
    if (!isAvailable || !isLoggedIn) return [];
    
    try {
      final response = await _client!
          .from('albums')
          .select()
          .eq('user_id', currentUser!.id)
          .order('created_at', ascending: false);
      
      return List<Map<String, dynamic>>.from(response as List);
    } catch (e) {
      debugPrint('Get albums error: $e');
      return [];
    }
  }
  
  /// Create album
  static Future<String?> createAlbum({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    if (!isAvailable || !isLoggedIn) return null;
    
    try {
      final response = await _client!.from('albums').insert({
        'user_id': currentUser!.id,
        'name': name,
        'description': description,
        'is_public': isPublic,
      }).select().single();
      
      return response['id'];
    } catch (e) {
      debugPrint('Create album error: $e');
      return null;
    }
  }
  
  /// Add track to album
  static Future<bool> addTrackToAlbum({
    required String albumId,
    required Track track,
    required int trackNumber,
  }) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!.from('album_tracks').insert({
        'album_id': albumId,
        'song_title': track.title,
        'artist': track.artist,
        'duration': track.duration,
        'audio_url': track.audioUrl,
        'thumbnail_url': track.thumbnailUrl,
        'track_number': trackNumber,
      });
      return true;
    } catch (e) {
      debugPrint('Add track to album error: $e');
      return false;
    }
  }
  
  /// Get album tracks
  static Future<List<Track>> getAlbumTracks(String albumId) async {
    if (!isAvailable) return [];
    
    try {
      final response = await _client!
          .from('album_tracks')
          .select()
          .eq('album_id', albumId)
          .order('track_number', ascending: true);
      
      return (response as List).map((json) => Track(
        title: json['song_title'],
        artist: json['artist'],
        duration: json['duration'] ?? '0:00',
        audioUrl: json['audio_url'],
        thumbnailUrl: json['thumbnail_url'],
        coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
      )).toList();
    } catch (e) {
      debugPrint('Get album tracks error: $e');
      return [];
    }
  }
  
  // ==================== FOLLOWED ARTISTS ====================
  
  /// Get followed artists
  static Future<List<String>> getFollowedArtists() async {
    if (!isAvailable || !isLoggedIn) return [];
    
    try {
      final response = await _client!
          .from('followed_artists')
          .select('artist_name')
          .eq('user_id', currentUser!.id);
      
      return (response as List).map((json) => json['artist_name'] as String).toList();
    } catch (e) {
      debugPrint('Get followed artists error: $e');
      return [];
    }
  }
  
  /// Follow artist
  static Future<bool> followArtist(String artistName) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!.from('followed_artists').insert({
        'user_id': currentUser!.id,
        'artist_name': artistName,
      });
      return true;
    } catch (e) {
      debugPrint('Follow artist error: $e');
      return false;
    }
  }
  
  /// Unfollow artist
  static Future<bool> unfollowArtist(String artistName) async {
    if (!isAvailable || !isLoggedIn) return false;
    
    try {
      await _client!
          .from('followed_artists')
          .delete()
          .eq('user_id', currentUser!.id)
          .eq('artist_name', artistName);
      return true;
    } catch (e) {
      debugPrint('Unfollow artist error: $e');
      return false;
    }
  }
}
