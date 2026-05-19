/// HS Player — Data Models
///
/// All data classes used across the app:
///   [Track]        — a single song (local file or streaming)
///   [Playlist]     — a named collection shown on the home screen
///   [CategoryTile] — a genre tile on the search/browse screen
///   [RecentSearch] — a recent search entry
///   [Artist]       — an artist profile with popular tracks
///   [Album]        — a user-created album/playlist
library;

import 'package:flutter/material.dart';

/// Represents a single audio track.
/// [audioUrl] can be:
///   - A Jamendo stream URL (https://...)  → streamed via JamendoService
///   - An absolute device file path   → played via DeviceFileSource
///   - An asset path (assets/...)     → played via AssetSource
class Track {
  final String title;
  final String artist;
  final String duration;
  final String plays;
  final String dateAdded;
  final List<Color> coverColors;
  final String? audioUrl; // Path to audio file or streaming URL
  final String? thumbnailUrl; // URL to thumbnail image

  const Track({
    required this.title,
    required this.artist,
    required this.duration,
    this.plays = '',
    this.dateAdded = '',
    required this.coverColors,
    this.audioUrl,
    this.thumbnailUrl,
  });

  /// Placeholder used when the queue is empty so the UI never crashes.
  factory Track.empty() => const Track(
        title: 'No track selected',
        artist: 'Search or add music to get started',
        duration: '0:00',
        coverColors: [Color(0xFF2D2D2D), Color(0xFF1A1A1A)],
      );

  bool get isEmpty => audioUrl == null || audioUrl!.isEmpty;
}

class Playlist {
  final String title;
  final String subtitle;
  final List<Color> coverColors;
  final IconData? coverIcon;

  const Playlist({
    required this.title,
    required this.subtitle,
    required this.coverColors,
    this.coverIcon,
  });
}

class CategoryTile {
  final String name;
  final Color color;
  final IconData icon;

  const CategoryTile({
    required this.name,
    required this.color,
    required this.icon,
  });
}

class RecentSearch {
  final String name;
  final List<Color> avatarColors;
  final IconData icon;

  const RecentSearch({
    required this.name,
    required this.avatarColors,
    required this.icon,
  });
}

class Artist {
  final String name;
  final String monthlyListeners;
  final bool verified;
  final List<Color> coverColors;
  final List<Track> popularTracks;

  const Artist({
    required this.name,
    required this.monthlyListeners,
    this.verified = true,
    required this.coverColors,
    required this.popularTracks,
  });
}

class Album {
  final String id;
  final String name;
  final String? description;
  final List<Color> coverColors;
  final bool isPublic;
  final DateTime createdAt;
  final List<Track> tracks;

  const Album({
    required this.id,
    required this.name,
    this.description,
    required this.coverColors,
    this.isPublic = false,
    required this.createdAt,
    this.tracks = const [],
  });
}
