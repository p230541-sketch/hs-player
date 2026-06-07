/// HS Player — Lyrics fetching
///
/// Fetches plain-text lyrics from the free lyrics.ovh API (no key required).
/// Lyrics are not time-synced — they're returned as a scrollable block of text.
/// Results are cached in-memory for the session to avoid repeat network calls.
library;

import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class LyricsService {
  static const String _baseUrl = 'https://api.lyrics.ovh/v1';
  static final Map<String, String?> _cache = {};

  /// Returns the lyrics for [artist] / [title], or null if none were found.
  ///
  /// Tries the raw title first, then a normalized title (suffixes like
  /// "(Original Mix)", "feat. …", "- Remastered" stripped) to improve the
  /// match rate against lyrics.ovh, which indexes mainstream songs only.
  static Future<String?> fetchLyrics(String artist, String title) async {
    final key = '${artist.toLowerCase()}|${title.toLowerCase()}';
    if (_cache.containsKey(key)) return _cache[key];

    final cleanArtist = _clean(artist);
    final cleanTitle = _clean(title);

    final candidates = <String>{title, cleanTitle}.where((t) => t.isNotEmpty);
    for (final candidate in candidates) {
      final result = await _query(cleanArtist, candidate);
      if (result != null) {
        _cache[key] = result;
        return result;
      }
    }

    // Cache the miss so we don't hammer the API for the same track.
    _cache[key] = null;
    return null;
  }

  static Future<String?> _query(String artist, String title) async {
    try {
      final uri = Uri.parse(
          '$_baseUrl/${Uri.encodeComponent(artist)}/${Uri.encodeComponent(title)}');
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final lyrics = (data['lyrics'] as String?)?.trim();
        return (lyrics == null || lyrics.isEmpty) ? null : lyrics;
      }
      return null; // 404 = not found
    } catch (e) {
      debugPrint('❌ LyricsService._query: $e');
      return null;
    }
  }

  /// Strip common suffixes that break exact title/artist matching.
  static String _clean(String value) {
    var v = value;
    // Remove bracketed/parenthetical qualifiers: (Original Mix), [Live], etc.
    v = v.replaceAll(RegExp(r'[\(\[].*?[\)\]]'), ' ');
    // Remove "feat./ft./featuring …" and "- Remastered/Remix/Version …".
    v = v.replaceAll(
        RegExp(r'\b(feat\.?|ft\.?|featuring)\b.*', caseSensitive: false), ' ');
    v = v.replaceAll(
        RegExp(r'\s-\s.*(remaster|remix|version|edit|mix).*',
            caseSensitive: false),
        ' ');
    // Collapse whitespace.
    return v.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
