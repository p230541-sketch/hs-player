import 'dart:convert';
import 'package:http/http.dart' as http;

class JamendoService {

  // TODO: Move this to a config file
  // Get your Client ID from: https://developer.jamendo.com
  static const String _clientId = 'YOUR_CLIENT_ID_HERE';
  static const String _baseUrl = 'https://api.jamendo.com/v3.0';


  Future<List<Map<String, dynamic>>> searchTracks(String query) async {
    final uri = Uri.parse(
      '$_baseUrl/tracks/?client_id=$_clientId'
      '&format=json'
      '&limit=20'
      '&namesearch=$query'
      '&audioformat=mp32'  // direct streamable MP3 URL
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
