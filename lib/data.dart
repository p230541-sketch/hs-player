/// HS Player — Static App Data
///
/// Contains only UI-level static data that is not user-specific:
///   [browseCategories] — genre tiles on the Search screen
///
/// All user data (liked songs, queue, albums, etc.) lives in Supabase
/// and is loaded at runtime via [SupabaseService].
library;

import 'package:flutter/material.dart';
import 'models.dart';

// ── Browse categories ─────────────────────────────────────────────────────────
// Genre tiles shown on the Search screen.
// These are purely UI chrome — not stored in the database.
const browseCategories = <CategoryTile>[
  CategoryTile(name: 'Pop',        color: Color(0xFFEC4899), icon: Icons.music_note),
  CategoryTile(name: 'Rock',       color: Color(0xFFEF4444), icon: Icons.album),
  CategoryTile(name: 'Hip-Hop',    color: Color(0xFFF97316), icon: Icons.headphones),
  CategoryTile(name: 'Jazz',       color: Color(0xFF14B8A6), icon: Icons.piano),
  CategoryTile(name: 'Electronic', color: Color(0xFF8B5CF6), icon: Icons.equalizer),
  CategoryTile(name: 'Chill',      color: Color(0xFF3B82F6), icon: Icons.spa),
  CategoryTile(name: 'R&B',        color: Color(0xFFA855F7), icon: Icons.mic),
  CategoryTile(name: 'Indie',      color: Color(0xFFEAB308), icon: Icons.audiotrack),
];

// ── Empty collections — populated at runtime from Supabase / local files ──────
const List<Track>        popularTracks   = [];
const List<Track>        playlistTracks  = [];
const List<Artist>       allArtists      = [];
const List<Playlist>     recentlyPlayed  = [];
const List<Playlist>     madeForYou      = [];
const List<String>       sidebarPlaylists = [];
const List<RecentSearch> recentSearches  = [];
