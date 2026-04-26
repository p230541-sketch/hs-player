import 'dart:async';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'models.dart';
import 'data.dart';
import 'services/youtube_service.dart';
import 'services/supabase_service.dart';

class AppController extends ChangeNotifier {
  AppController()
      : _queue = List<Track>.from(popularTracks),
        _recents = List<RecentSearch>.from(recentSearches),
        _likedTracks = {popularTracks.first.title},
        _following = {'Luna Ethereal'} {
    _initAudioPlayer();
    _loadSupabaseData();
  }

  final AudioPlayer _audioPlayer = AudioPlayer();
  final YouTubeService _youtubeService = YouTubeService();
  
  List<Track> _queue;
  int _currentIndex = 0;
  bool isPlaying = false;
  bool shuffle = false;
  bool repeat = false;
  double progress = 0.0;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;
  Timer? _ticker;
  
  // Search state
  bool isSearching = false;
  List<SearchResult> searchResults = [];
  String searchError = '';

  final Set<String> _likedTracks;
  final Set<String> _following;
  List<RecentSearch> _recents;
  String searchQuery = '';
  String? logoutMessage;
  String? selectedArtistName; // Currently selected artist
  List<Album> _userAlbums = []; // User's albums

  Track get currentTrack => _queue[_currentIndex];
  List<RecentSearch> get recents => _recents;
  Duration get duration => _duration;
  Duration get position => _position;
  List<Album> get userAlbums => _userAlbums;

  bool isLiked(String title) => _likedTracks.contains(title);
  bool isFollowing(String name) => _following.contains(name);
  
  // Get list of followed artists
  List<Artist> get followedArtists {
    return allArtists.where((artist) => _following.contains(artist.name)).toList();
  }
  
  // Get currently selected artist or default to first followed artist
  Artist? get selectedArtist {
    if (selectedArtistName != null) {
      try {
        return allArtists.firstWhere((a) => a.name == selectedArtistName);
      } catch (e) {
        // Artist not found
      }
    }
    // Return first followed artist or first artist in list
    if (followedArtists.isNotEmpty) {
      return followedArtists.first;
    }
    return allArtists.isNotEmpty ? allArtists.first : null;
  }
  
  // Select an artist to view their profile
  void selectArtist(String artistName) {
    selectedArtistName = artistName;
    notifyListeners();
  }

  void _initAudioPlayer() {
    // Set audio context for Windows (required for audio playback)
    _audioPlayer.setAudioContext(AudioContext(
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {
          AVAudioSessionOptions.mixWithOthers,
        },
      ),
      android: AudioContextAndroid(
        isSpeakerphoneOn: false,
        stayAwake: true,
        contentType: AndroidContentType.music,
        usageType: AndroidUsageType.media,
        audioFocus: AndroidAudioFocus.gain,
      ),
    ));
    
    // Set release mode to keep playing
    _audioPlayer.setReleaseMode(ReleaseMode.stop);
    
    // Set volume to maximum
    _audioPlayer.setVolume(1.0);
    
    // Listen to player state changes
    _audioPlayer.onPlayerStateChanged.listen((state) {
      isPlaying = state == PlayerState.playing;
      notifyListeners();
    });

    // Listen to duration changes
    _audioPlayer.onDurationChanged.listen((duration) {
      _duration = duration;
      notifyListeners();
    });

    // Listen to position changes
    _audioPlayer.onPositionChanged.listen((position) {
      _position = position;
      if (_duration.inMilliseconds > 0) {
        progress = position.inMilliseconds / _duration.inMilliseconds;
      }
      notifyListeners();
    });

    // Listen to completion
    _audioPlayer.onPlayerComplete.listen((_) {
      if (repeat) {
        _audioPlayer.seek(Duration.zero);
        _audioPlayer.resume();
      } else {
        next();
      }
    });
  }

  /// Search for music on YouTube
  Future<void> searchYouTubeMusic(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isSearching = true;
    searchError = '';
    notifyListeners();

    try {
      searchResults = await _youtubeService.searchMusic(query);
      isSearching = false;
      notifyListeners();
    } catch (e) {
      searchError = 'Failed to search: $e';
      isSearching = false;
      notifyListeners();
    }
  }

  /// Search for artist's music
  Future<void> searchArtistMusic(String artistName) async {
    isSearching = true;
    searchError = '';
    notifyListeners();

    try {
      searchResults = await _youtubeService.searchArtist(artistName);
      isSearching = false;
      notifyListeners();
    } catch (e) {
      searchError = 'Failed to search artist: $e';
      isSearching = false;
      notifyListeners();
    }
  }

  /// Get trending music
  Future<void> getTrendingMusic() async {
    isSearching = true;
    searchError = '';
    notifyListeners();

    try {
      searchResults = await _youtubeService.getTrendingMusic();
      isSearching = false;
      notifyListeners();
    } catch (e) {
      searchError = 'Failed to get trending music: $e';
      isSearching = false;
      notifyListeners();
    }
  }

  /// Play track from YouTube
  Future<void> playYouTubeTrack(SearchResult result) async {
    final track = result.toTrack();
    await playTrack(track);
  }

  /// Play a personalized daily mix fetching at least 10 items from YouTube
  Future<bool> playDailyMix() async {
    try {
      final terms = ['top hits', 'viral songs', 'new music', 'pop mix', 'lofi'];
      terms.shuffle();
      final results = await _youtubeService.searchMusic(terms.first);
      if (results.isNotEmpty) {
        results.shuffle();
        final tracks = results.take(10).map((r) => r.toTrack()).toList();
        playList(tracks);
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('Failed to get daily mix: $e');
      return false;
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!isPlaying) return;
      // Progress is now updated by audio player position listener
      notifyListeners();
    });
  }

  void ensureTicker() {
    if (_ticker == null || !_ticker!.isActive) {
      _startTicker();
    }
  }

  Future<void> playTrack(Track t) async {
    final i = _queue.indexWhere((x) => x.title == t.title);
    if (i >= 0) {
      _currentIndex = i;
    } else {
      _queue = [t, ..._queue];
      _currentIndex = 0;
    }
    
    notifyListeners(); // Notify UI that current track changed
    await _playCurrentTrack();
  }

  Future<void> _playCurrentTrack() async {
    final track = currentTrack;
    
    try {
      await _audioPlayer.stop();
      
      if (track.audioUrl != null && track.audioUrl!.isNotEmpty) {
        // Check if it's a YouTube video ID (11 characters) or local file
        if (track.audioUrl!.length == 11 || track.audioUrl!.contains('youtube') || !track.audioUrl!.contains('/')) {
          // It's a YouTube video ID, get the audio stream URL
          debugPrint('Getting YouTube audio stream for: ${track.audioUrl}');
          
          try {
            final audioUrl = await _youtubeService.getAudioUrl(track.audioUrl!);
            
            if (audioUrl != null) {
              debugPrint('Playing YouTube audio from: $audioUrl');
              
              // Try to play the audio
              try {
                await _audioPlayer.play(UrlSource(audioUrl));
                isPlaying = true;
                progress = 0;
                _startTicker();
                notifyListeners();
                return;
              } catch (playError) {
                debugPrint('Error playing audio URL: $playError');
                debugPrint('This might be a Windows permission issue. Try running as Administrator.');
                // Continue to simulation fallback
              }
            } else {
              debugPrint('Failed to get YouTube audio URL');
            }
          } catch (youtubeError) {
            debugPrint('Error fetching YouTube audio: $youtubeError');
          }
          
          // If YouTube fails, simulate playback
          debugPrint('Falling back to simulated playback');
          _simulatePlayback();
          
        } else {
          // It's a local asset file
          debugPrint('Playing local audio: ${track.audioUrl}');
          try {
            await _audioPlayer.play(AssetSource(track.audioUrl!.replaceFirst('assets/', '')));
            isPlaying = true;
            progress = 0;
            _startTicker();
            notifyListeners();
            return;
          } catch (assetError) {
            debugPrint('Error playing local asset: $assetError');
            debugPrint('File might not exist: ${track.audioUrl}');
            _simulatePlayback();
          }
        }
      } else {
        // Fallback: simulate playback if no audio file
        debugPrint('No audio URL, simulating playback');
        _simulatePlayback();
      }
    } catch (e) {
      debugPrint('Error in _playCurrentTrack: $e');
      // Fallback to simulation if audio fails
      _simulatePlayback();
    }
  }

  void _simulatePlayback() {
    // Simulate playback for demo purposes
    _duration = const Duration(minutes: 3, seconds: 42);
    _position = Duration.zero;
    isPlaying = true;
    
    // Simulate progress
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!isPlaying) return;
      
      _position = Duration(milliseconds: _position.inMilliseconds + 500);
      if (_position >= _duration) {
        if (repeat) {
          _position = Duration.zero;
        } else {
          next();
        }
      }
      
      if (_duration.inMilliseconds > 0) {
        progress = _position.inMilliseconds / _duration.inMilliseconds;
      }
      notifyListeners();
    });
  }

  void playList(List<Track> tracks, {int startAt = 0}) {
    if (tracks.isEmpty) return;
    _queue = List<Track>.from(tracks);
    _currentIndex = startAt.clamp(0, tracks.length - 1);
    notifyListeners(); // Notify UI that current track changed
    _playCurrentTrack();
  }

  Future<void> togglePlay() async {
    if (isPlaying) {
      await _audioPlayer.pause();
    } else {
      await _audioPlayer.resume();
    }
    notifyListeners();
  }

  void next() {
    _currentIndex = (_currentIndex + 1) % _queue.length;
    notifyListeners(); // Notify UI that current track changed
    _playCurrentTrack();
  }

  void prev() {
    if (progress > 0.05) {
      _audioPlayer.seek(Duration.zero);
    } else {
      _currentIndex = (_currentIndex - 1 + _queue.length) % _queue.length;
      notifyListeners(); // Notify UI that current track changed
      _playCurrentTrack();
    }
  }

  Future<void> seek(double v) async {
    final position = Duration(milliseconds: (_duration.inMilliseconds * v).round());
    await _audioPlayer.seek(position);
    progress = v.clamp(0.0, 1.0);
    notifyListeners();
  }

  void toggleShuffle() {
    shuffle = !shuffle;
    notifyListeners();
  }

  void toggleRepeat() {
    repeat = !repeat;
    notifyListeners();
  }

  void toggleLike([String? title]) {
    final key = title ?? currentTrack.title;
    if (_likedTracks.contains(key)) {
      _likedTracks.remove(key);
      _syncLikedSong(key, false);
    } else {
      _likedTracks.add(key);
      _syncLikedSong(key, true);
    }
    notifyListeners();
  }

  void toggleFollow(String name) {
    if (_following.contains(name)) {
      _following.remove(name);
      _syncFollowedArtist(name, false);
    } else {
      _following.add(name);
      _syncFollowedArtist(name, true);
    }
    notifyListeners();
  }

  void addRecentSearch(String name, IconData icon) {
    _recents = [
      RecentSearch(
        name: name,
        avatarColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
        icon: icon,
      ),
      ..._recents.where((r) => r.name != name),
    ];
    if (_recents.length > 8) _recents = _recents.sublist(0, 8);
    notifyListeners();
  }

  void clearRecents() {
    _recents = [];
    notifyListeners();
  }

  void setSearchQuery(String q) {
    searchQuery = q;
    notifyListeners();
  }

  void clearSearchResults() {
    searchResults = [];
    searchError = '';
    notifyListeners();
  }
  
  // ==================== SUPABASE SYNC ====================
  
  /// Load data from Supabase
  Future<void> _loadSupabaseData() async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) {
      debugPrint('Supabase not available or user not logged in');
      return;
    }
    
    try {
      // Load liked songs
      final likedSongs = await SupabaseService.getLikedSongs();
      _likedTracks.clear();
      _likedTracks.addAll(likedSongs.map((t) => t.title));
      
      // Load followed artists
      final followedArtists = await SupabaseService.getFollowedArtists();
      _following.clear();
      _following.addAll(followedArtists);
      
      // Load queue
      final queue = await SupabaseService.getQueue();
      if (queue.isNotEmpty) {
        _queue = queue;
        _currentIndex = 0;
      }
      
      // Load albums
      final albumsData = await SupabaseService.getUserAlbums();
      _userAlbums = [];
      for (final albumData in albumsData) {
        final tracks = await SupabaseService.getAlbumTracks(albumData['id']);
        _userAlbums.add(Album(
          id: albumData['id'],
          name: albumData['name'],
          description: albumData['description'],
          coverColors: [
            Color(int.parse(albumData['cover_color_1'].replaceFirst('#', '0xFF'))),
            Color(int.parse(albumData['cover_color_2'].replaceFirst('#', '0xFF'))),
          ],
          isPublic: albumData['is_public'] ?? false,
          createdAt: DateTime.parse(albumData['created_at']),
          tracks: tracks,
        ));
      }
      
      notifyListeners();
      debugPrint('✅ Loaded data from Supabase');
    } catch (e) {
      debugPrint('Error loading Supabase data: $e');
    }
  }
  
  /// Sync liked songs with Supabase
  Future<void> _syncLikedSong(String title, bool isLiked) async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) return;
    
    try {
      if (isLiked) {
        final track = _queue.firstWhere(
          (t) => t.title == title,
          orElse: () => currentTrack,
        );
        await SupabaseService.likeSong(track);
      } else {
        await SupabaseService.unlikeSong(title);
      }
    } catch (e) {
      debugPrint('Error syncing liked song: $e');
    }
  }
  
  /// Sync followed artist with Supabase
  Future<void> _syncFollowedArtist(String artistName, bool isFollowing) async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) return;
    
    try {
      if (isFollowing) {
        await SupabaseService.followArtist(artistName);
      } else {
        await SupabaseService.unfollowArtist(artistName);
      }
    } catch (e) {
      debugPrint('Error syncing followed artist: $e');
    }
  }
  
  /// Sync queue with Supabase
  // ignore: unused_element
  Future<void> _syncQueue() async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) return;
    
    try {
      await SupabaseService.clearQueue();
      for (int i = 0; i < _queue.length; i++) {
        await SupabaseService.addToQueue(_queue[i], i);
      }
    } catch (e) {
      debugPrint('Error syncing queue: $e');
    }
  }
  
  // ==================== ALBUM MANAGEMENT ====================
  
  /// Create a new album
  Future<bool> createAlbum({
    required String name,
    String? description,
    bool isPublic = false,
  }) async {
    try {
      if (SupabaseService.isAvailable && SupabaseService.isLoggedIn) {
        // Use Supabase for cloud storage
        final albumId = await SupabaseService.createAlbum(
          name: name,
          description: description,
          isPublic: isPublic,
        );
        
        if (albumId != null) {
          _userAlbums.add(Album(
            id: albumId,
            name: name,
            description: description,
            coverColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
            isPublic: isPublic,
            createdAt: DateTime.now(),
            tracks: [],
          ));
          notifyListeners();
          return true;
        }
        return false;
      } else {
        // Offline mode - create local album
        final albumId = DateTime.now().millisecondsSinceEpoch.toString();
        _userAlbums.add(Album(
          id: albumId,
          name: name,
          description: description,
          coverColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
          isPublic: isPublic,
          createdAt: DateTime.now(),
          tracks: [],
        ));
        notifyListeners();
        debugPrint('✅ Created local album: $name');
        return true;
      }
    } catch (e) {
      debugPrint('Error creating album: $e');
      return false;
    }
  }
  
  /// Add track to album
  Future<bool> addTrackToAlbum(String albumId, Track track) async {
    try {
      final albumIndex = _userAlbums.indexWhere((a) => a.id == albumId);
      if (albumIndex == -1) return false;
      
      final album = _userAlbums[albumIndex];
      final trackNumber = album.tracks.length + 1;
      
      if (SupabaseService.isAvailable && SupabaseService.isLoggedIn) {
        // Use Supabase for cloud storage
        final success = await SupabaseService.addTrackToAlbum(
          albumId: albumId,
          track: track,
          trackNumber: trackNumber,
        );
        
        if (success) {
          _userAlbums[albumIndex] = Album(
            id: album.id,
            name: album.name,
            description: album.description,
            coverColors: album.coverColors,
            isPublic: album.isPublic,
            createdAt: album.createdAt,
            tracks: [...album.tracks, track],
          );
          notifyListeners();
          return true;
        }
        return false;
      } else {
        // Offline mode - add to local album
        _userAlbums[albumIndex] = Album(
          id: album.id,
          name: album.name,
          description: album.description,
          coverColors: album.coverColors,
          isPublic: album.isPublic,
          createdAt: album.createdAt,
          tracks: [...album.tracks, track],
        );
        notifyListeners();
        debugPrint('✅ Added track to local album: ${track.title}');
        return true;
      }
    } catch (e) {
      debugPrint('Error adding track to album: $e');
      return false;
    }
  }
  
  /// Get album by ID
  Album? getAlbum(String albumId) {
    try {
      return _userAlbums.firstWhere((a) => a.id == albumId);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _audioPlayer.dispose();
    _youtubeService.dispose();
    super.dispose();
  }
}

class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppController of(BuildContext context, {bool listen = true}) {
    final scope = listen
        ? context.dependOnInheritedWidgetOfExactType<AppScope>()
        : context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in context');
    return scope!.notifier!;
  }
}
