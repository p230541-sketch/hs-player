import 'dart:convert';
import 'package:http/http.dart' as http;
import '../config/jamendo_config.dart';

class JamendoService {
  // Client ID is read from the gitignored jamendo_config.dart
  // (copy jamendo_config.dart.example to set yours).
  static const String _clientId = JamendoConfig.clientId;
  static const String _baseUrl = 'https://api.jamendo.com/v3.0';

  Future<List<Map<String, dynamic>>> searchTracks(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&namesearch=$query'
      '&audioformat=mp32' // direct streamable MP3 URL
      '&include=musicinfo',
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Failed to fetch tracks: ${response.statusCode}');
    }
  }

  /// Fetch tracks by tag/genre
  Future<List<Map<String, dynamic>>> fetchByGenre(String genre) async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&tags=$genre'
      '&audioformat=mp32'
      '&order=popularity_total',
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Failed to fetch genre tracks');
    }
  }

  /// Fetch tracks by artist name
  Future<List<Map<String, dynamic>>> searchArtist(String artistName) async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&artist_name=$artistName'
      '&audioformat=mp32'
      '&include=musicinfo',
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Failed to fetch artist tracks');
    }
  }

  /// Search artists by name (returns id, name, image).
  Future<List<Map<String, dynamic>>> searchArtists(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/artists/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&namesearch=$query',
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    }
    throw Exception('Failed to fetch artists: ${response.statusCode}');
  }

  /// Search albums by name (returns id, name, artist_name, image).
  Future<List<Map<String, dynamic>>> searchAlbums(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/albums/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&namesearch=$query',
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    }
    throw Exception('Failed to fetch albums: ${response.statusCode}');
  }

  /// Fetch a Jamendo album's tracks by album id.
  Future<List<Map<String, dynamic>>> getAlbumTracks(String albumId) async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=50'
      '&album_id=$albumId'
      '&audioformat=mp32'
      '&order=track_position',
    );
    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    }
    throw Exception('Failed to fetch album tracks: ${response.statusCode}');
  }

  /// Get popular/trending tracks
  Future<List<Map<String, dynamic>>> getTrendingMusic() async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&order=popularity_total'
      '&audioformat=mp32'
      '&include=musicinfo',
    );

    final response = await http.get(uri);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return List<Map<String, dynamic>>.from(data['results']);
    } else {
      throw Exception('Failed to fetch trending tracks');
    }
  }

  void dispose() {
    // Cleanup if needed
  }
}
