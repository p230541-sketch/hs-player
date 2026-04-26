import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import '../models.dart';
import 'package:flutter/material.dart';

class YouTubeService {
  final YoutubeExplode _yt = YoutubeExplode();

  /// Search for music on YouTube
  Future<List<SearchResult>> searchMusic(String query) async {
    // For web, normally it uses mock due to CORS. We disabled it to test real search
    // if (kIsWeb) {
    //   debugPrint('Web platform detected - using mock data for: $query');
    //   await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    //   return _getMockResults(query);
    // }
    
    try {
      final searchResults = await _yt.search.search('$query audio');
      
      return searchResults.take(20).map((video) {
        return SearchResult(
          id: video.id.value,
          title: video.title,
          artist: video.author,
          duration: _formatDuration(video.duration ?? Duration.zero),
          thumbnailUrl: video.thumbnails.mediumResUrl,
          viewCount: _formatViews(video.engagement.viewCount),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error searching YouTube: $e');
      return [];
    }
  }
  
  /// Generate mock search results for web platform
  // ignore: unused_element
  List<SearchResult> _getMockResults(String query) {
    final lowerQuery = query.toLowerCase();
    
    // Mock data based on popular searches
    final allMockData = [
      SearchResult(
        id: 'mock1',
        title: 'Blinding Lights',
        artist: 'The Weeknd',
        duration: '3:20',
        thumbnailUrl: 'https://via.placeholder.com/120x90/8B5CF6/FFFFFF?text=Blinding+Lights',
        viewCount: '1.2B',
      ),
      SearchResult(
        id: 'mock2',
        title: 'Save Your Tears',
        artist: 'The Weeknd',
        duration: '3:35',
        thumbnailUrl: 'https://via.placeholder.com/120x90/EC4899/FFFFFF?text=Save+Your+Tears',
        viewCount: '890M',
      ),
      SearchResult(
        id: 'mock3',
        title: 'Starboy',
        artist: 'The Weeknd ft. Daft Punk',
        duration: '3:50',
        thumbnailUrl: 'https://via.placeholder.com/120x90/F59E0B/FFFFFF?text=Starboy',
        viewCount: '2.1B',
      ),
      SearchResult(
        id: 'mock4',
        title: 'bad guy',
        artist: 'Billie Eilish',
        duration: '3:14',
        thumbnailUrl: 'https://via.placeholder.com/120x90/10B981/FFFFFF?text=bad+guy',
        viewCount: '1.5B',
      ),
      SearchResult(
        id: 'mock5',
        title: 'everything i wanted',
        artist: 'Billie Eilish',
        duration: '4:05',
        thumbnailUrl: 'https://via.placeholder.com/120x90/3B82F6/FFFFFF?text=everything+i+wanted',
        viewCount: '650M',
      ),
      SearchResult(
        id: 'mock6',
        title: 'Happier Than Ever',
        artist: 'Billie Eilish',
        duration: '4:58',
        thumbnailUrl: 'https://via.placeholder.com/120x90/EF4444/FFFFFF?text=Happier+Than+Ever',
        viewCount: '420M',
      ),
      SearchResult(
        id: 'mock7',
        title: 'Shape of You',
        artist: 'Ed Sheeran',
        duration: '3:53',
        thumbnailUrl: 'https://via.placeholder.com/120x90/F97316/FFFFFF?text=Shape+of+You',
        viewCount: '6.2B',
      ),
      SearchResult(
        id: 'mock8',
        title: 'Perfect',
        artist: 'Ed Sheeran',
        duration: '4:23',
        thumbnailUrl: 'https://via.placeholder.com/120x90/8B5CF6/FFFFFF?text=Perfect',
        viewCount: '3.8B',
      ),
      SearchResult(
        id: 'mock9',
        title: 'Levitating',
        artist: 'Dua Lipa',
        duration: '3:23',
        thumbnailUrl: 'https://via.placeholder.com/120x90/EC4899/FFFFFF?text=Levitating',
        viewCount: '890M',
      ),
      SearchResult(
        id: 'mock10',
        title: 'Don\'t Start Now',
        artist: 'Dua Lipa',
        duration: '3:03',
        thumbnailUrl: 'https://via.placeholder.com/120x90/F59E0B/FFFFFF?text=Dont+Start+Now',
        viewCount: '1.1B',
      ),
      SearchResult(
        id: 'mock11',
        title: 'Watermelon Sugar',
        artist: 'Harry Styles',
        duration: '2:54',
        thumbnailUrl: 'https://via.placeholder.com/120x90/10B981/FFFFFF?text=Watermelon+Sugar',
        viewCount: '780M',
      ),
      SearchResult(
        id: 'mock12',
        title: 'As It Was',
        artist: 'Harry Styles',
        duration: '2:47',
        thumbnailUrl: 'https://via.placeholder.com/120x90/3B82F6/FFFFFF?text=As+It+Was',
        viewCount: '1.3B',
      ),
    ];
    
    // Filter results based on query
    if (lowerQuery.isEmpty) {
      return allMockData.take(10).toList();
    }
    
    final filtered = allMockData.where((result) {
      return result.title.toLowerCase().contains(lowerQuery) ||
             result.artist.toLowerCase().contains(lowerQuery);
    }).toList();
    
    // If no matches, return all results
    return filtered.isEmpty ? allMockData.take(10).toList() : filtered;
  }

  /// Search for artist's music
  Future<List<SearchResult>> searchArtist(String artistName) async {
    // For web, normally it uses mock due to CORS. We disabled it to test real search
    // if (kIsWeb) {
    //   debugPrint('Web platform detected - using mock data for artist: $artistName');
    //   await Future.delayed(const Duration(seconds: 1));
    //   return _getMockResults(artistName);
    // }
    
    try {
      final searchResults = await _yt.search.search('$artistName music audio');
      
      return searchResults.take(20).map((video) {
        return SearchResult(
          id: video.id.value,
          title: video.title,
          artist: video.author,
          duration: _formatDuration(video.duration ?? Duration.zero),
          thumbnailUrl: video.thumbnails.mediumResUrl,
          viewCount: _formatViews(video.engagement.viewCount),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error searching artist: $e');
      return [];
    }
  }

  /// Get audio stream URL from YouTube video
  Future<String?> getAudioUrl(String videoId) async {
    try {
      final manifest = await _yt.videos.streamsClient.getManifest(videoId);
      
      // Prefer mp4/m4a audio streams as they have better compatibility 
      // with Windows Media Foundation compared to WebM/Opus, which can throw 
      // 80070005 Access is Denied when the necessary codecs are missing.
      final audioOnly = manifest.audioOnly;
      final mp4Streams = audioOnly.where((s) => s.container.name == 'mp4' || s.container.name == 'm4a');
      
      final audioStream = mp4Streams.isNotEmpty 
          ? mp4Streams.withHighestBitrate() 
          : audioOnly.withHighestBitrate();
      
      return audioStream.url.toString();
    } catch (e) {
      debugPrint('Error getting audio URL: $e');
      return null;
    }
  }

  /// Get video details
  Future<Track?> getVideoDetails(String videoId) async {
    try {
      final video = await _yt.videos.get(videoId);
      
      return Track(
        title: video.title,
        artist: video.author,
        duration: _formatDuration(video.duration ?? Duration.zero),
        plays: _formatViews(video.engagement.viewCount),
        coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
        audioUrl: videoId, // Store video ID for later streaming
        thumbnailUrl: video.thumbnails.mediumResUrl,
      );
    } catch (e) {
      debugPrint('Error getting video details: $e');
      return null;
    }
  }

  /// Get trending music
  Future<List<SearchResult>> getTrendingMusic() async {
    try {
      final searchResults = await _yt.search.search('trending music 2026');
      
      return searchResults.take(20).map((video) {
        return SearchResult(
          id: video.id.value,
          title: video.title,
          artist: video.author,
          duration: _formatDuration(video.duration ?? Duration.zero),
          thumbnailUrl: video.thumbnails.mediumResUrl,
          viewCount: _formatViews(video.engagement.viewCount),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error getting trending music: $e');
      return [];
    }
  }

  /// Get related videos
  Future<List<SearchResult>> getRelatedVideos(String videoId) async {
    try {
      final video = await _yt.videos.get(videoId);
      final relatedVideos = await _yt.search.search('${video.title} ${video.author}');
      
      return relatedVideos.take(10).map((video) {
        return SearchResult(
          id: video.id.value,
          title: video.title,
          artist: video.author,
          duration: _formatDuration(video.duration ?? Duration.zero),
          thumbnailUrl: video.thumbnails.mediumResUrl,
          viewCount: _formatViews(video.engagement.viewCount),
        );
      }).toList();
    } catch (e) {
      debugPrint('Error getting related videos: $e');
      return [];
    }
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '$minutes:${seconds.toString().padLeft(2, '0')}';
  }

  String _formatViews(int views) {
    if (views >= 1000000000) {
      return '${(views / 1000000000).toStringAsFixed(1)}B';
    } else if (views >= 1000000) {
      return '${(views / 1000000).toStringAsFixed(1)}M';
    } else if (views >= 1000) {
      return '${(views / 1000).toStringAsFixed(1)}K';
    }
    return views.toString();
  }

  void dispose() {
    _yt.close();
  }
}

/// Search result model
class SearchResult {
  final String id;
  final String title;
  final String artist;
  final String duration;
  final String thumbnailUrl;
  final String viewCount;

  SearchResult({
    required this.id,
    required this.title,
    required this.artist,
    required this.duration,
    required this.thumbnailUrl,
    required this.viewCount,
  });

  /// Convert to Track model
  Track toTrack() {
    return Track(
      title: title,
      artist: artist,
      duration: duration,
      plays: viewCount,
      coverColors: const [Color(0xFFD4B896), Color(0xFF8B6F47)],
      audioUrl: id, // Store video ID
      thumbnailUrl: thumbnailUrl,
    );
  }
}
