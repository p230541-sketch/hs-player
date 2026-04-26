import 'package:flutter/material.dart';

class Track {
  final String title;
  final String artist;
  final String duration;
  final String plays;
  final String dateAdded;
  final List<Color> coverColors;
  final String? audioUrl; // Path to audio file or YouTube video ID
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
