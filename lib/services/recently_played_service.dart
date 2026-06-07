/// HS Player — Recently Played persistence
///
/// Stores the user's recently played tracks locally via SharedPreferences so
/// the "Recently Played" row survives app restarts. Kept device-local (no
/// Supabase table required); newest first, capped at [maxItems].
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

class RecentlyPlayedService {
  static const String _key = 'recently_played_v1';
  static const int maxItems = 25;

  /// Load the saved recently-played tracks (newest first).
  static Future<List<Track>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final list = json.decode(raw) as List<dynamic>;
      return list
          .map((e) => Track.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      debugPrint('❌ RecentlyPlayedService.load: $e');
      return [];
    }
  }

  /// Persist the given list (already ordered newest first).
  static Future<void> save(List<Track> tracks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded =
          json.encode(tracks.take(maxItems).map((t) => t.toJson()).toList());
      await prefs.setString(_key, encoded);
    } catch (e) {
      debugPrint('❌ RecentlyPlayedService.save: $e');
    }
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (e) {
      debugPrint('❌ RecentlyPlayedService.clear: $e');
    }
  }
}
