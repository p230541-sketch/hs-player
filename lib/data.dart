import 'package:flutter/material.dart';
import 'models.dart';

const recentlyPlayed = <Playlist>[
  Playlist(
    title: 'Inner Bloom',
    subtitle: 'RÜFÜS DU SOL',
    coverColors: [Color(0xFFE8D9C8), Color(0xFFB8A088)],
  ),
  Playlist(
    title: 'Neon City Nights',
    subtitle: 'Synthwave Collective',
    coverColors: [Color(0xFFE5C9A8), Color(0xFF8B7355)],
  ),
  Playlist(
    title: 'A Moment Apart',
    subtitle: 'ODESZA',
    coverColors: [Color(0xFFEDD8B8), Color(0xFFC09870)],
  ),
  Playlist(
    title: 'Dawn Chorus',
    subtitle: 'Hidden Orchestra',
    coverColors: [Color(0xFFE0B888), Color(0xFFA07840)],
  ),
  Playlist(
    title: 'Migration',
    subtitle: 'Bonobo',
    coverColors: [Color(0xFFD4A878), Color(0xFF8B5A2B)],
  ),
];

const madeForYou = <Playlist>[
  Playlist(
    title: 'Daily Mix 1',
    subtitle: 'Chill electronic vibes',
    coverColors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  ),
  Playlist(
    title: 'Discover Weekly',
    subtitle: 'Your weekly mix',
    coverColors: [Color(0xFFEC4899), Color(0xFFBE185D)],
  ),
  Playlist(
    title: 'Release Radar',
    subtitle: 'Catch all the new music',
    coverColors: [Color(0xFF22D3EE), Color(0xFF0E7490)],
  ),
  Playlist(
    title: 'On Repeat',
    subtitle: 'Songs you loved this month',
    coverColors: [Color(0xFFF59E0B), Color(0xFFB45309)],
  ),
  Playlist(
    title: 'Time Capsule',
    subtitle: 'A personal playlist',
    coverColors: [Color(0xFF10B981), Color(0xFF065F46)],
  ),
];

const sidebarPlaylists = <String>[
  'Late Night Chill',
  'Lo-fi Study Beats',
  'Workout Energy',
  'Techno Underground',
  'Summer Hits 2024',
];

const recentSearches = <RecentSearch>[
  RecentSearch(
    name: 'Luna Ethereal',
    avatarColors: [Color(0xFF93C5FD), Color(0xFF1E3A8A)],
    icon: Icons.person,
  ),
  RecentSearch(
    name: 'Midnight City',
    avatarColors: [Color(0xFF6366F1), Color(0xFF1E1B4B)],
    icon: Icons.location_city,
  ),
  RecentSearch(
    name: 'VibeStream',
    avatarColors: [Color(0xFFA8B8B0), Color(0xFF6B7B73)],
    icon: Icons.graphic_eq,
  ),
  RecentSearch(
    name: 'SoundWave',
    avatarColors: [Color(0xFF60A5FA), Color(0xFF1E40AF)],
    icon: Icons.person,
  ),
];

const browseCategories = <CategoryTile>[
  CategoryTile(name: 'Pop', color: Color(0xFFEC4899), icon: Icons.music_note),
  CategoryTile(name: 'Rock', color: Color(0xFFEF4444), icon: Icons.album),
  CategoryTile(
    name: 'Hip-Hop',
    color: Color(0xFFF97316),
    icon: Icons.headphones,
  ),
  CategoryTile(name: 'Jazz', color: Color(0xFF14B8A6), icon: Icons.piano),
  CategoryTile(
    name: 'Electronic',
    color: Color(0xFF8B5CF6),
    icon: Icons.equalizer,
  ),
  CategoryTile(name: 'Chill', color: Color(0xFF3B82F6), icon: Icons.spa),
  CategoryTile(name: 'R&B', color: Color(0xFFA855F7), icon: Icons.mic),
  CategoryTile(
    name: 'Indie',
    color: Color(0xFFEAB308),
    icon: Icons.audiotrack,
  ),
];

const popularTracks = <Track>[
  Track(
    title: 'Midnight Echoes',
    artist: 'Luna Ethereal',
    duration: '3:42',
    plays: '45,123,002',
    coverColors: [Color(0xFFD4B896), Color(0xFF8B6F47)],
    audioUrl: 'assets/music/midnight_echoes.mp3',
  ),
  Track(
    title: 'Crystal Skies (feat. Orion)',
    artist: 'Luna Ethereal',
    duration: '4:15',
    plays: '38,902,110',
    coverColors: [Color(0xFFC9A876), Color(0xFF7A5C30)],
    audioUrl: 'assets/music/crystal_skies.mp3',
  ),
  Track(
    title: 'Electric Heartbeat',
    artist: 'Luna Ethereal',
    duration: '2:58',
    plays: '29,445,671',
    coverColors: [Color(0xFFE0C088), Color(0xFFA67C3F)],
    audioUrl: 'assets/music/electric_heartbeat.mp3',
  ),
  Track(
    title: 'Stardust Memories',
    artist: 'Luna Ethereal',
    duration: '5:21',
    plays: '22,118,903',
    coverColors: [Color(0xFFD9B888), Color(0xFF8F6A3A)],
    audioUrl: 'assets/music/stardust_memories.mp3',
  ),
  Track(
    title: 'Neon Rain',
    artist: 'Luna Ethereal',
    duration: '3:30',
    plays: '18,554,002',
    coverColors: [Color(0xFFCCA978), Color(0xFF7E5E2A)],
    audioUrl: 'assets/music/neon_rain.mp3',
  ),
];

const playlistTracks = <Track>[
  Track(
    title: 'Ghost in the Machine',
    artist: 'Neon Dreams',
    duration: '3:42',
    dateAdded: '2 days ago',
    coverColors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
    audioUrl: 'assets/music/ghost_machine.mp3',
  ),
  Track(
    title: 'Starlight Echoes',
    artist: 'Luna Flare',
    duration: '4:15',
    dateAdded: 'Oct 12, 2023',
    coverColors: [Color(0xFFFBCFE8), Color(0xFFEC4899)],
    audioUrl: 'assets/music/starlight_echoes.mp3',
  ),
  Track(
    title: 'Urban Rain',
    artist: 'The Concrete Collective',
    duration: '2:58',
    dateAdded: 'Oct 10, 2023',
    coverColors: [Color(0xFFD1D5DB), Color(0xFF4B5563)],
    audioUrl: 'assets/music/urban_rain.mp3',
  ),
  Track(
    title: 'Midnight Highway',
    artist: 'Signal Lost',
    duration: '5:21',
    dateAdded: 'Oct 8, 2023',
    coverColors: [Color(0xFFC4B5FD), Color(0xFF6D28D9)],
    audioUrl: 'assets/music/midnight_highway.mp3',
  ),
  Track(
    title: 'Parallel Universe',
    artist: 'Vertex',
    duration: '3:10',
    dateAdded: 'Oct 5, 2023',
    coverColors: [Color(0xFF93C5FD), Color(0xFF1E40AF)],
    audioUrl: 'assets/music/parallel_universe.mp3',
  ),
  Track(
    title: 'Drifting Lights',
    artist: 'Astra',
    duration: '4:02',
    dateAdded: 'Oct 1, 2023',
    coverColors: [Color(0xFFFCD34D), Color(0xFFB45309)],
    audioUrl: 'assets/music/drifting_lights.mp3',
  ),
  Track(
    title: 'Hollow Tides',
    artist: 'Coastal Sound',
    duration: '3:48',
    dateAdded: 'Sep 28, 2023',
    coverColors: [Color(0xFF6EE7B7), Color(0xFF065F46)],
    audioUrl: 'assets/music/hollow_tides.mp3',
  ),
];

// Available artists in the app
const allArtists = <Artist>[
  Artist(
    name: 'Luna Ethereal',
    monthlyListeners: '28,492,031',
    verified: true,
    coverColors: [Color(0xFFE8C9A8), Color(0xFFD4A788), Color(0xFF7C3AED)],
    popularTracks: popularTracks,
  ),
  Artist(
    name: 'Neon Dreams',
    monthlyListeners: '15,234,567',
    verified: true,
    coverColors: [Color(0xFFCBD5E1), Color(0xFF64748B), Color(0xFF3B82F6)],
    popularTracks: [
      Track(
        title: 'Ghost in the Machine',
        artist: 'Neon Dreams',
        duration: '3:42',
        plays: '25,123,002',
        coverColors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
        audioUrl: 'assets/music/ghost_machine.mp3',
      ),
      Track(
        title: 'Digital Horizon',
        artist: 'Neon Dreams',
        duration: '4:05',
        plays: '18,902,110',
        coverColors: [Color(0xFFB8C9D8), Color(0xFF556B7F)],
        audioUrl: 'assets/music/digital_horizon.mp3',
      ),
      Track(
        title: 'Cyber Pulse',
        artist: 'Neon Dreams',
        duration: '3:28',
        plays: '12,445,671',
        coverColors: [Color(0xFFD0DBE8), Color(0xFF6D7F92)],
        audioUrl: 'assets/music/cyber_pulse.mp3',
      ),
    ],
  ),
  Artist(
    name: 'Luna Flare',
    monthlyListeners: '12,876,543',
    verified: true,
    coverColors: [Color(0xFFFBCFE8), Color(0xFFEC4899), Color(0xFFA855F7)],
    popularTracks: [
      Track(
        title: 'Starlight Echoes',
        artist: 'Luna Flare',
        duration: '4:15',
        plays: '22,118,903',
        coverColors: [Color(0xFFFBCFE8), Color(0xFFEC4899)],
        audioUrl: 'assets/music/starlight_echoes.mp3',
      ),
      Track(
        title: 'Cosmic Dance',
        artist: 'Luna Flare',
        duration: '3:52',
        plays: '16,554,002',
        coverColors: [Color(0xFFF8BFE0), Color(0xFFE03B87)],
        audioUrl: 'assets/music/cosmic_dance.mp3',
      ),
    ],
  ),
  Artist(
    name: 'The Concrete Collective',
    monthlyListeners: '8,543,210',
    verified: false,
    coverColors: [Color(0xFFD1D5DB), Color(0xFF4B5563), Color(0xFF1F2937)],
    popularTracks: [
      Track(
        title: 'Urban Rain',
        artist: 'The Concrete Collective',
        duration: '2:58',
        plays: '9,445,671',
        coverColors: [Color(0xFFD1D5DB), Color(0xFF4B5563)],
        audioUrl: 'assets/music/urban_rain.mp3',
      ),
      Track(
        title: 'City Lights',
        artist: 'The Concrete Collective',
        duration: '3:35',
        plays: '7,234,890',
        coverColors: [Color(0xFFC5C9CF), Color(0xFF3F4B57)],
        audioUrl: 'assets/music/city_lights.mp3',
      ),
    ],
  ),
];
