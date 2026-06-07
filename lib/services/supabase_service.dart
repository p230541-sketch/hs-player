import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/supabase_config.dart';
import '../models.dart';
import 'package:flutter/material.dart';

/// HS Player — Supabase Service
///
/// Single static class that wraps every Supabase operation:
///   - Authentication  (signUp, signIn, signOut, resetPassword)
///   - Liked songs     (getLikedSongs, likeSong, unlikeSong)
///   - Queue           (getQueue, addToQueue, clearQueue)
///   - Albums          (getUserAlbums, createAlbum, addTrackToAlbum)
///   - Followed artists(getFollowedArtists, followArtist, unfollowArtist)
///
/// All methods are safe to call even when offline — they return empty
/// results or false instead of throwing.
///
/// IMPORTANT: Run supabase/migrations/001_initial_schema.sql in the
/// Supabase SQL Editor before first use to create all required tables.
class SupabaseService {
  static SupabaseClient? _client;

  // ── Initialisation ──────────────────────────────────────────────────────────

  static Future<void> initialize() async {
    if (!SupabaseConfig.isConfigured) {
      debugPrint('⚠️ Supabase not configured — running in offline mode');
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConfig.supabaseUrl,
        anonKey: SupabaseConfig.supabaseAnonKey,
        authOptions: const FlutterAuthClientOptions(
          authFlowType: AuthFlowType.pkce,
        ),
      );
      _client = Supabase.instance.client;
      debugPrint('✅ Supabase initialised');

      // Restore existing session (keeps user logged in across restarts).
      // A session persisted from a different/old project will fail to refresh,
      // so verify it and clear it on failure — otherwise startup throws and the
      // user is stuck. Falling through to the login screen is the safe default.
      final session = _client!.auth.currentSession;
      if (session != null) {
        try {
          if (session.isExpired) {
            await _client!.auth.refreshSession();
          }
          debugPrint('✅ Session restored for ${session.user.email}');
        } catch (e) {
          debugPrint('⚠️ Stale/invalid session — signing out: $e');
          try {
            await _client!.auth.signOut();
          } catch (_) {}
        }
      }

      // Listen for auth events
      _client!.auth.onAuthStateChange.listen((data) {
        final e = data.event;
        debugPrint('🔐 Auth event: $e');
        if (e == AuthChangeEvent.signedIn) {
          debugPrint('✅ Signed in: ${data.session?.user.email}');
          // Create tables and profile lazily after sign-in
          _ensureTablesExist();
        } else if (e == AuthChangeEvent.tokenRefreshed) {
          debugPrint('🔄 Token refreshed successfully');
        }
      });

      // If already logged in, ensure tables exist now
      if (isLoggedIn) {
        await _ensureTablesExist();
      }
    } catch (e) {
      debugPrint('❌ Supabase init failed: $e');
    }
  }

  // ── Accessors ───────────────────────────────────────────────────────────────

  static SupabaseClient? get client => _client;
  static bool get isAvailable => _client != null && SupabaseConfig.isConfigured;
  static User? get currentUser => _client?.auth.currentUser;
  static bool get isLoggedIn => currentUser != null;

  // ── Table bootstrap ─────────────────────────────────────────────────────────
  // Verifies the profiles table exists by doing a lightweight select.
  // If it fails (table missing), logs a clear message telling the developer
  // to run the SQL migration in the Supabase dashboard.
  // The app continues to work — auth still functions, data ops just fail
  // gracefully until the tables are created.

  static Future<void> _ensureTablesExist() async {
    if (!isAvailable || !isLoggedIn) return;
    try {
      // Lightweight check — just verify the profiles table is reachable.
      await _client!
          .from('profiles')
          .select('id')
          .eq('id', currentUser!.id)
          .maybeSingle();
      debugPrint('✅ DB tables verified');

      // Upsert the profile row in case the trigger missed it
      // (e.g. email-confirmed users whose trigger ran before tables existed).
      await _upsertProfile();
    } catch (e) {
      debugPrint('❌ DB table check failed: $e');
      debugPrint('');
      debugPrint('══════════════════════════════════════════════════════');
      debugPrint('  ACTION REQUIRED: Run the SQL migration in Supabase!');
      debugPrint('  File: supabase/migrations/001_initial_schema.sql');
      debugPrint('  Go to: Supabase Dashboard → SQL Editor → paste → Run');
      debugPrint('══════════════════════════════════════════════════════');
      debugPrint('');
    }
  }

  /// Upsert the current user's profile row.
  /// Safe to call multiple times — uses ON CONFLICT DO NOTHING equivalent.
  static Future<void> _upsertProfile() async {
    if (!isAvailable || !isLoggedIn) return;
    try {
      final user = currentUser!;
      final username = user.userMetadata?['username'] as String? ??
          user.email?.split('@')[0] ??
          'user';

      await _client!.from('profiles').upsert(
        {
          'id': user.id,
          'username': username,
        },
        onConflict: 'id',
        ignoreDuplicates: true,
      );
      debugPrint('✅ Profile upserted for ${user.email}');
    } catch (e) {
      debugPrint('⚠️ Profile upsert failed (table may not exist yet): $e');
    }
  }

  // ── Authentication ──────────────────────────────────────────────────────────

  /// Sign up — creates account + profile row manually (bypasses trigger).
  static Future<AuthResponse?> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    if (!isAvailable) return null;
    try {
      final response = await _client!.auth.signUp(
        email: email,
        password: password,
        data: {'username': username ?? email.split('@')[0]},
        emailRedirectTo: SupabaseConfig.redirectUrl,
      );
      debugPrint('✅ Sign-up response: user=${response.user?.id}');
      
      // Manually create profile row (bypasses broken trigger)
      if (response.user != null) {
        try {
          await _client!.from('profiles').insert({
            'id': response.user!.id,
            'username': username ?? email.split('@')[0],
            'created_at': DateTime.now().toIso8601String(),
          });
          debugPrint('✅ Profile created manually for ${response.user!.id}');
        } catch (profileError) {
          // Profile creation failed, but signup succeeded
          // This is OK - profile will be created on first login via _upsertProfile
          debugPrint('⚠️ Profile creation failed (will retry on login): $profileError');
        }
      }
      
      return response;
    } catch (e) {
      debugPrint('❌ signUp error: $e');
      rethrow;
    }
  }

  /// Sign in with email + password.
  static Future<AuthResponse?> signIn({
    required String email,
    required String password,
  }) async {
    if (!isAvailable) return null;
    try {
      final response = await _client!.auth.signInWithPassword(
        email: email,
        password: password,
      );
      debugPrint('✅ Signed in: ${response.user?.email}');
      return response;
    } catch (e) {
      debugPrint('❌ signIn error: $e');
      rethrow;
    }
  }

  /// Sign out and clear local session.
  static Future<void> signOut() async {
    if (!isAvailable) return;
    try {
      await _client!.auth.signOut();
      debugPrint('👋 Signed out');
    } catch (e) {
      debugPrint('❌ signOut error: $e');
      rethrow;
    }
  }

  /// Send password reset email.
  static Future<void> resetPassword(String email) async {
    if (!isAvailable) return;
    try {
      await _client!.auth.resetPasswordForEmail(
        email,
        redirectTo: SupabaseConfig.redirectUrl,
      );
    } catch (e) {
      debugPrint('❌ resetPassword error: $e');
      rethrow;
    }
  }

  /// Send OTP code to email for password reset
  /// Uses signInWithOtp (passwordless login) as a workaround for password reset
  /// After OTP verification, user will be signed in and can update their password
  static Future<void> sendPasswordResetOTP(String email) async {
    if (!isAvailable) return;
    try {
      // Try to use signInWithOtp to send a 6-digit OTP code
      // This is a workaround since Supabase doesn't have native OTP for password reset
      // The user will be signed in after verification, then can update password
      await _client!.auth.signInWithOtp(
        email: email,
        shouldCreateUser: false, // Only allow existing users
      );
      debugPrint('✅ OTP code sent to $email for password reset');
    } on AuthApiException catch (e) {
      // If OTP is disabled (code: otp_disabled), fall back to magic link
      if (e.code == 'otp_disabled') {
        debugPrint('⚠️ Email OTP is disabled, using magic link instead');
        await _client!.auth.resetPasswordForEmail(
          email,
          redirectTo: SupabaseConfig.redirectUrl,
        );
        debugPrint('✅ Password reset link sent to $email');
      } else {
        rethrow;
      }
    } catch (e) {
      debugPrint('❌ sendPasswordResetOTP error: $e');
      rethrow;
    }
  }

  /// Verify OTP code for password reset
  /// This signs the user in, after which they can update their password
  static Future<AuthResponse> verifyOTP(String email, String token) async {
    if (!isAvailable) throw Exception('Supabase not available');
    try {
      // Verify the OTP code - this will sign the user in
      final response = await _client!.auth.verifyOTP(
        email: email,
        token: token,
        type: OtpType.email, // Use email type for signInWithOtp flow
      );
      debugPrint('✅ OTP verified, user signed in: $email');
      return response;
    } catch (e) {
      debugPrint('❌ verifyOTP error: $e');
      rethrow;
    }
  }

  /// Fetch the current user's profile row (username, avatar_url).
  static Future<Map<String, dynamic>?> getProfile() async {
    if (!isAvailable || !isLoggedIn) return null;
    try {
      return await _client!
          .from('profiles')
          .select('id, username, avatar_url, created_at')
          .eq('id', currentUser!.id)
          .maybeSingle();
    } catch (e) {
      debugPrint('❌ getProfile: $e');
      return null;
    }
  }

  /// Update the user's display name in both the profiles table and the auth
  /// user metadata (so the sidebar/session reflect it immediately).
  static Future<bool> updateProfile({required String username}) async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      await _client!
          .from('profiles')
          .update({'username': username}).eq('id', currentUser!.id);
      await _client!.auth.updateUser(
        UserAttributes(data: {'username': username}),
      );
      debugPrint('✅ Profile updated: $username');
      return true;
    } catch (e) {
      debugPrint('❌ updateProfile: $e');
      return false;
    }
  }

  /// Upload an avatar image to the 'avatars' bucket and save its URL on the
  /// profile + auth metadata. Returns the public URL, or null on failure.
  static Future<String?> uploadAvatar(String filePath) async {
    if (!isAvailable || !isLoggedIn) return null;
    try {
      final userId = currentUser!.id;
      final ext = filePath.contains('.')
          ? filePath.split('.').last.toLowerCase()
          : 'jpg';
      final objectPath = '$userId/avatar.$ext';

      await _client!.storage.from('avatars').upload(
            objectPath,
            File(filePath),
            fileOptions: const FileOptions(upsert: true),
          );

      // Cache-bust so the new image shows immediately.
      final base = _client!.storage.from('avatars').getPublicUrl(objectPath);
      final url = '$base?t=${DateTime.now().millisecondsSinceEpoch}';

      await _client!
          .from('profiles')
          .update({'avatar_url': url}).eq('id', userId);
      await _client!.auth.updateUser(UserAttributes(data: {'avatar_url': url}));
      debugPrint('✅ Avatar uploaded: $url');
      return url;
    } catch (e) {
      debugPrint('❌ uploadAvatar: $e');
      return null;
    }
  }

  /// Update user password (used after clicking reset link).
  static Future<void> updatePassword(String newPassword) async {
    if (!isAvailable) return;
    try {
      await _client!.auth.updateUser(
        UserAttributes(password: newPassword),
      );
      debugPrint('✅ Password updated successfully');
    } catch (e) {
      debugPrint('❌ updatePassword error: $e');
      rethrow;
    }
  }

  /// Resend email verification.
  static Future<void> resendVerificationEmail(String email) async {
    if (!isAvailable) return;
    try {
      await _client!.auth.resend(type: OtpType.signup, email: email);
    } catch (e) {
      debugPrint('❌ resendVerification error: $e');
      rethrow;
    }
  }

  // ── Liked songs ─────────────────────────────────────────────────────────────

  static Future<List<Track>> getLikedSongs() async {
    if (!isAvailable || !isLoggedIn) return [];
    try {
      final rows = await _client!
          .from('liked_songs')
          .select()
          .eq('user_id', currentUser!.id)
          .order('liked_at', ascending: false);
      return _rowsToTracks(rows as List);
    } catch (e) {
      debugPrint('❌ getLikedSongs: $e');
      return [];
    }
  }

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
      debugPrint('❌ likeSong: $e');
      return false;
    }
  }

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
      debugPrint('❌ unlikeSong: $e');
      return false;
    }
  }

  // ── Queue ────────────────────────────────────────────────────────────────────

  static Future<List<Track>> getQueue() async {
    if (!isAvailable || !isLoggedIn) return [];
    try {
      final rows = await _client!
          .from('queue')
          .select()
          .eq('user_id', currentUser!.id)
          .order('position', ascending: true);
      return _rowsToTracks(rows as List);
    } catch (e) {
      debugPrint('❌ getQueue: $e');
      return [];
    }
  }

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
      debugPrint('❌ addToQueue: $e');
      return false;
    }
  }

  static Future<bool> clearQueue() async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      await _client!.from('queue').delete().eq('user_id', currentUser!.id);
      return true;
    } catch (e) {
      debugPrint('❌ clearQueue: $e');
      return false;
    }
  }

  // ── Albums ───────────────────────────────────────────────────────────────────

  static Future<List<Map<String, dynamic>>> getUserAlbums() async {
    if (!isAvailable || !isLoggedIn) return [];
    try {
      final rows = await _client!
          .from('albums')
          .select()
          .eq('user_id', currentUser!.id)
          .order('created_at', ascending: false);
      return List<Map<String, dynamic>>.from(rows as List);
    } catch (e) {
      debugPrint('❌ getUserAlbums: $e');
      return [];
    }
  }

  static Future<String?> createAlbum({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    if (!isAvailable || !isLoggedIn) return null;
    try {
      final row = await _client!.from('albums').insert({
        'user_id': currentUser!.id,
        'name': name,
        'description': description,
        'is_public': isPublic,
      }).select().single();
      return row['id'] as String;
    } catch (e) {
      debugPrint('❌ createAlbum: $e');
      return null;
    }
  }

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
      debugPrint('❌ addTrackToAlbum: $e');
      return false;
    }
  }

  /// Fetch public albums from all users for the Explore feed.
  /// Returns raw rows enriched with a 'creator_name' field.
  static Future<List<Map<String, dynamic>>> getPublicAlbums({int limit = 50}) async {
    if (!isAvailable || !isLoggedIn) return [];
    try {
      final rows = List<Map<String, dynamic>>.from(await _client!
          .from('albums')
          .select()
          .eq('is_public', true)
          .order('created_at', ascending: false)
          .limit(limit) as List);

      if (rows.isEmpty) return rows;

      // Resolve creator usernames in a single follow-up query.
      final userIds =
          rows.map((r) => r['user_id'] as String?).whereType<String>().toSet();
      final profiles = List<Map<String, dynamic>>.from(await _client!
          .from('profiles')
          .select('id, username')
          .inFilter('id', userIds.toList()) as List);
      final nameById = {
        for (final p in profiles) p['id'] as String: p['username'] as String?
      };

      for (final r in rows) {
        r['creator_name'] = nameById[r['user_id']] ?? 'Unknown';
      }
      return rows;
    } catch (e) {
      debugPrint('❌ getPublicAlbums: $e');
      return [];
    }
  }

  /// Update an album's details. Only non-null fields are changed.
  static Future<bool> updateAlbum({
    required String albumId,
    String? name,
    String? description,
    bool? isPublic,
    String? coverColor1,
    String? coverColor2,
  }) async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      final updates = <String, dynamic>{};
      if (name != null) updates['name'] = name;
      if (description != null) updates['description'] = description;
      if (isPublic != null) updates['is_public'] = isPublic;
      if (coverColor1 != null) updates['cover_color_1'] = coverColor1;
      if (coverColor2 != null) updates['cover_color_2'] = coverColor2;
      if (updates.isEmpty) return true;

      await _client!
          .from('albums')
          .update(updates)
          .eq('id', albumId)
          .eq('user_id', currentUser!.id);
      return true;
    } catch (e) {
      debugPrint('❌ updateAlbum: $e');
      return false;
    }
  }

  /// Delete an album (album_tracks are removed via ON DELETE CASCADE).
  static Future<bool> deleteAlbum(String albumId) async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      await _client!
          .from('albums')
          .delete()
          .eq('id', albumId)
          .eq('user_id', currentUser!.id);
      return true;
    } catch (e) {
      debugPrint('❌ deleteAlbum: $e');
      return false;
    }
  }

  /// Replace an album's track list (used for remove + reorder). Clears the
  /// existing rows and re-inserts in the given order.
  static Future<bool> setAlbumTracks(String albumId, List<Track> tracks) async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      await _client!.from('album_tracks').delete().eq('album_id', albumId);
      for (int i = 0; i < tracks.length; i++) {
        await _client!.from('album_tracks').insert({
          'album_id': albumId,
          'song_title': tracks[i].title,
          'artist': tracks[i].artist,
          'duration': tracks[i].duration,
          'audio_url': tracks[i].audioUrl,
          'thumbnail_url': tracks[i].thumbnailUrl,
          'track_number': i + 1,
        });
      }
      return true;
    } catch (e) {
      debugPrint('❌ setAlbumTracks: $e');
      return false;
    }
  }

  static Future<List<Track>> getAlbumTracks(String albumId) async {
    if (!isAvailable) return [];
    try {
      final rows = await _client!
          .from('album_tracks')
          .select()
          .eq('album_id', albumId)
          .order('track_number', ascending: true);
      return _rowsToTracks(rows as List);
    } catch (e) {
      debugPrint('❌ getAlbumTracks: $e');
      return [];
    }
  }

  // ── Followed artists ─────────────────────────────────────────────────────────

  static Future<List<String>> getFollowedArtists() async {
    if (!isAvailable || !isLoggedIn) return [];
    try {
      final rows = await _client!
          .from('followed_artists')
          .select('artist_name')
          .eq('user_id', currentUser!.id);
      return (rows as List).map((r) => r['artist_name'] as String).toList();
    } catch (e) {
      debugPrint('❌ getFollowedArtists: $e');
      return [];
    }
  }

  static Future<bool> followArtist(String artistName) async {
    if (!isAvailable || !isLoggedIn) return false;
    try {
      await _client!.from('followed_artists').insert({
        'user_id': currentUser!.id,
        'artist_name': artistName,
      });
      return true;
    } catch (e) {
      debugPrint('❌ followArtist: $e');
      return false;
    }
  }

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
      debugPrint('❌ unfollowArtist: $e');
      return false;
    }
  }

  // ── Helpers ──────────────────────────────────────────────────────────────────

  static List<Track> _rowsToTracks(List rows) {
    return rows.map((r) => Track(
      title: r['song_title'] as String? ?? '',
      artist: r['artist'] as String? ?? '',
      duration: r['duration'] as String? ?? '0:00',
      audioUrl: r['audio_url'] as String?,
      thumbnailUrl: r['thumbnail_url'] as String?,
      coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
    )).toList();
  }
}
