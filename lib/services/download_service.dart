/// HS Player — Offline downloads
///
/// Downloads streaming tracks to the app's documents directory so they can be
/// played without an internet connection. A manifest of downloads (mapping the
/// original stream URL → local file + track metadata) is persisted in
/// SharedPreferences so the Downloads library survives restarts.
library;

import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

/// One downloaded track: the original stream URL plus the locally stored copy.
class DownloadedTrack {
  final String sourceUrl; // original streaming URL (the lookup key)
  final Track track; // track whose audioUrl points at the local file

  const DownloadedTrack({required this.sourceUrl, required this.track});

  Map<String, dynamic> toJson() => {
        'sourceUrl': sourceUrl,
        'track': track.toJson(),
      };

  factory DownloadedTrack.fromJson(Map<String, dynamic> json) =>
      DownloadedTrack(
        sourceUrl: json['sourceUrl'] as String,
        track: Track.fromJson(json['track'] as Map<String, dynamic>),
      );
}

class DownloadService {
  static const String _key = 'downloads_v1';

  static Future<Directory> _downloadDir() async {
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory('${base.path}/hs_downloads');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Load the saved downloads manifest, dropping any whose file is missing.
  static Future<List<DownloadedTrack>> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null || raw.isEmpty) return [];
      final list = (json.decode(raw) as List<dynamic>)
          .map((e) => DownloadedTrack.fromJson(e as Map<String, dynamic>))
          .toList();

      // Drop entries whose file no longer exists on disk.
      final valid = <DownloadedTrack>[];
      for (final d in list) {
        final path = d.track.audioUrl;
        if (path != null && await File(path).exists()) valid.add(d);
      }
      if (valid.length != list.length) await _save(valid);
      return valid;
    } catch (e) {
      debugPrint('❌ DownloadService.load: $e');
      return [];
    }
  }

  static Future<void> _save(List<DownloadedTrack> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, json.encode(items.map((e) => e.toJson()).toList()));
  }

  /// Download [track] (must have an http(s) audioUrl) to local storage.
  /// Returns the new [DownloadedTrack], or null on failure.
  static Future<DownloadedTrack?> download(Track track) async {
    final url = track.audioUrl;
    if (url == null || !(url.startsWith('http://') || url.startsWith('https://'))) {
      debugPrint('⚠️ DownloadService: track has no streamable URL');
      return null;
    }

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) {
        debugPrint('❌ Download failed: HTTP ${response.statusCode}');
        return null;
      }

      final dir = await _downloadDir();
      final base = '${url.hashCode.toUnsigned(32)}';
      final file = File('${dir.path}/$base.mp3');
      await file.writeAsBytes(response.bodyBytes);

      // Also cache the album art so downloads show their cover offline.
      String? localThumb;
      final thumb = track.thumbnailUrl;
      if (thumb != null &&
          (thumb.startsWith('http://') || thumb.startsWith('https://'))) {
        try {
          final imgResp = await http.get(Uri.parse(thumb));
          if (imgResp.statusCode == 200) {
            final imgFile = File('${dir.path}/$base.img');
            await imgFile.writeAsBytes(imgResp.bodyBytes);
            localThumb = imgFile.path;
          }
        } catch (e) {
          debugPrint('⚠️ Album art cache failed (will use online): $e');
        }
      }

      final downloaded = DownloadedTrack(
        sourceUrl: url,
        track: track.copyWith(
          audioUrl: file.path,
          thumbnailUrl: localThumb ?? thumb,
        ),
      );

      final items = await load();
      items.removeWhere((d) => d.sourceUrl == url);
      items.add(downloaded);
      await _save(items);

      debugPrint('✅ Downloaded "${track.title}" → ${file.path}');
      return downloaded;
    } catch (e) {
      debugPrint('❌ DownloadService.download: $e');
      return null;
    }
  }

  /// Delete the local copy for [sourceUrl].
  static Future<void> delete(String sourceUrl) async {
    try {
      final items = await load();
      final match = items.where((d) => d.sourceUrl == sourceUrl).toList();
      for (final d in match) {
        // Delete the audio file and the cached album art (local paths only).
        for (final path in [d.track.audioUrl, d.track.thumbnailUrl]) {
          if (path == null ||
              path.startsWith('http://') ||
              path.startsWith('https://')) {
            continue;
          }
          final file = File(path);
          if (await file.exists()) await file.delete();
        }
      }
      items.removeWhere((d) => d.sourceUrl == sourceUrl);
      await _save(items);
    } catch (e) {
      debugPrint('❌ DownloadService.delete: $e');
    }
  }
}
