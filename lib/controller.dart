/// HS Player — Central State Controller
///
/// [AppController] is a [ChangeNotifier] that manages all app state:
///   - Audio playback (play, pause, seek, queue)
///   - Music search results
///   - User preferences (liked songs, followed artists)
///   - User albums
///   - Supabase cloud sync
///
/// It is provided to the entire widget tree via [AppScope] (InheritedNotifier).
library;
/// Widgets call [AppScope.of(context)] to read state or trigger actions.
import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'models.dart';
import 'services/jamendo_service.dart';
import 'services/supabase_service.dart';
import 'services/connectivity_service.dart';

class AppController extends ChangeNotifier {
  AppController()
      : _queue = [],
        _recents = [],
        _likedTracks = {},
        _following = {} {
    _initAudioPlayer();
    // Don't load Supabase data in constructor — user may not be logged in yet.
    // Call loadUserData() explicitly after login.
  }

  /// Call this after the user successfully signs in to sync their data.
  Future<void> loadUserData() async {
    await _loadSupabaseData();
  }

  /// Call this on logout to wipe all user-specific state.
  void clearUserData() {
    _queue = [];
    _currentIndex = 0;
    _likedTracks.clear();
    _likedTrackObjects.clear();
    _following.clear();
    _recents = [];
    _userAlbums = [];
    searchResults = [];
    searchError = '';
    audioError = null;
    isLoadingTrack = false;
    loadingTrackId = null;
    isPlaying = false;
    progress = 0;
    _duration = Duration.zero;
    _position = Duration.zero;
    _audioPlayer.stop();
    notifyListeners();
    debugPrint('🧹 User data cleared');
  }

  final AudioPlayer _audioPlayer = AudioPlayer();
  final JamendoService _jamendoService = JamendoService();
  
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
  List<Track> searchResults = [];
  String searchError = '';
  
  // Audio playback state
  String? audioError; // Error message for audio playback issues
  bool isLoadingTrack = false; // True while fetching stream URL
  String? loadingTrackId; // ID of the track currently being loaded

  final Set<String> _likedTracks;
  final Set<String> _following;
  List<RecentSearch> _recents;
  String searchQuery = '';
  String? logoutMessage;
  String? selectedArtistName; // Currently selected artist
  List<Album> _userAlbums = []; // User's albums
  final List<Track> _likedTrackObjects = []; // Full Track objects for liked songs
  ThemeMode _themeMode = ThemeMode.dark; // Current theme mode

  Track get currentTrack => _queue.isNotEmpty ? _queue[_currentIndex] : Track.empty();
  List<Track> get queue => List.unmodifiable(_queue);
  int get currentQueueIndex => _currentIndex;
  List<RecentSearch> get recents => _recents;
  Duration get duration => _duration;
  Duration get position => _position;
  List<Album> get userAlbums => _userAlbums;
  List<Track> get likedTracks => List.unmodifiable(_likedTrackObjects);
  ThemeMode get themeMode => _themeMode;

  bool isLiked(String title) => _likedTracks.contains(title);
  bool isFollowing(String name) => _following.contains(name);
  
  // Get list of followed artists (names only — no local artist objects)
  List<String> get followedArtistNames => List.unmodifiable(_following);

  // followedArtists returns an empty list since we no longer have local artist data
  List<Artist> get followedArtists => [];

  // selectedArtist is always null without local artist data
  Artist? get selectedArtist => null;

  // Select an artist to view their profile
  void selectArtist(String artistName) {
    selectedArtistName = artistName;
    notifyListeners();
  }

  void _initAudioPlayer() {
    debugPrint('🎵 Initializing audio player...');
    
    // Set loop mode (equivalent to release mode in audioplayers)
    _audioPlayer.setLoopMode(LoopMode.off);
    
    // Set volume to maximum
    _audioPlayer.setVolume(1.0);
    
    debugPrint('🎵 Audio player configured successfully');
    
    // Listen to player state changes
    _audioPlayer.playerStateStream.listen((state) {
      debugPrint('🎵 Player state: ${state.playing ? "playing" : "paused"}, processing: ${state.processingState}');
      isPlaying = state.playing;
      notifyListeners();
    });

    // Listen to duration changes
    _audioPlayer.durationStream.listen((duration) {
      if (duration != null) {
        debugPrint('🎵 Duration: $duration');
        _duration = duration;
        notifyListeners();
      }
    });

    // Listen to position changes
    _audioPlayer.positionStream.listen((position) {
      _position = position;
      if (_duration.inMilliseconds > 0) {
        progress = position.inMilliseconds / _duration.inMilliseconds;
      }
      notifyListeners();
    });

    // Listen to completion
    _audioPlayer.processingStateStream.listen((state) {
      if (state == ProcessingState.completed) {
        debugPrint('🎵 Track completed');
        if (repeat) {
          _audioPlayer.seek(Duration.zero);
          _audioPlayer.play();
        } else {
          next();
        }
      }
    });
  }

  /// Convert Jamendo API response to Track object
  Track _jamendoMapToTrack(Map<String, dynamic> json) {
    return Track(
      title: json['name'] ?? 'Unknown',
      artist: json['artist_name'] ?? 'Unknown Artist',
      duration: _formatDuration(json['duration'] ?? 0),
      plays: '',
      dateAdded: '',
      coverColors: const [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
      audioUrl: json['audio'] ?? '',
      thumbnailUrl: json['album_image'] ?? json['image'] ?? '',
    );
  }

  /// Format duration from seconds to MM:SS
  String _formatDuration(dynamic seconds) {
    try {
      final int sec = seconds is int ? seconds : int.parse(seconds.toString());
      final minutes = sec ~/ 60;
      final remainingSeconds = sec % 60;
      return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
    } catch (e) {
      return '0:00';
    }
  }

  /// Search for music on Jamendo
  Future<void> searchJamendoMusic(String query) async {
    if (query.trim().isEmpty) {
      searchResults = [];
      notifyListeners();
      return;
    }

    isSearching = true;
    searchError = '';
    notifyListeners();

    try {
      final results = await _jamendoService.searchTracks(query);
      searchResults = results.map((json) => _jamendoMapToTrack(json)).toList();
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
      final results = await _jamendoService.searchArtist(artistName);
      searchResults = results.map((json) => _jamendoMapToTrack(json)).toList();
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
      final results = await _jamendoService.getTrendingMusic();
      searchResults = results.map((json) => _jamendoMapToTrack(json)).toList();
      isSearching = false;
      notifyListeners();
    } catch (e) {
      searchError = 'Failed to get trending music: $e';
      isSearching = false;
      notifyListeners();
    }
  }

  /// Play track from Jamendo (now receives Track directly)
  Future<void> playJamendoTrack(Track track) async {
    await playTrack(track);
  }

  /// Play a personalized daily mix fetching at least 10 items from Jamendo
  Future<bool> playDailyMix() async {
    try {
      final terms = ['jazz', 'electronic', 'rock', 'pop', 'ambient'];
      terms.shuffle();
      final results = await _jamendoService.fetchByGenre(terms.first);
      if (results.isNotEmpty) {
        results.shuffle();
        final tracks = results.take(10).map((json) => _jamendoMapToTrack(json)).toList();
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
    // Match by audioUrl first (most specific), then fall back to title.
    // This prevents a track from the saved queue with the same title
    // being played instead of the freshly-clicked search result.
    int i = -1;
    if (t.audioUrl != null && t.audioUrl!.isNotEmpty) {
      i = _queue.indexWhere((x) => x.audioUrl == t.audioUrl);
    }
    if (i < 0) {
      i = _queue.indexWhere((x) => x.title == t.title && x.artist == t.artist);
    }

    if (i >= 0) {
      _currentIndex = i;
    } else {
      // Prepend the new track so it becomes index 0
      _queue = [t, ..._queue];
      _currentIndex = 0;
    }

    notifyListeners();
    await _playCurrentTrack();
  }

  Future<void> _playCurrentTrack() async {
    final track = currentTrack;

    debugPrint('🎵 ========================================');
    debugPrint('🎵 Playing: ${track.title} | ${track.artist}');
    debugPrint('🎵 audioUrl: ${track.audioUrl}');
    debugPrint('🎵 ========================================');

    audioError = null;
    isLoadingTrack = true;
    loadingTrackId = track.audioUrl;
    notifyListeners();

    try {
      await _audioPlayer.stop();

      final url = track.audioUrl;

      // ── No URL at all ──────────────────────────────────────────────────────
      if (url == null || url.isEmpty) {
        debugPrint('⚠️ No audio URL for this track');
        audioError = 'No audio source for this track.';
        isLoadingTrack = false;
        loadingTrackId = null;
        notifyListeners();
        return;
      }

      // ── Local device file  (absolute path starting with / or drive letter) ─
      final isLocalFile = url.startsWith('/') ||
          url.startsWith('file://') ||
          (url.length > 2 && url[1] == ':'); // Windows C:\...

      if (isLocalFile) {
        debugPrint('🎵 Playing local device file: $url');
        try {
          // Clean up the file path
          String filePath = url;
          
          // Remove file:// prefix if present
          if (filePath.startsWith('file://')) {
            filePath = filePath.substring(7); // Remove 'file://'
            // On Windows, file:///C:/path becomes C:/path
            if (Platform.isWindows && filePath.startsWith('/')) {
              filePath = filePath.substring(1);
            }
          }
          
          // Verify file exists
          final file = File(filePath);
          if (!await file.exists()) {
            debugPrint('❌ File does not exist: $filePath');
            audioError = 'File not found: ${file.path}';
            isLoadingTrack = false;
            loadingTrackId = null;
            notifyListeners();
            return;
          }
          
          debugPrint('📁 File exists: ${file.path}');
          debugPrint('📊 File size: ${await file.length()} bytes');
          
          // Use AudioSource.file with File object
          await _audioPlayer.setAudioSource(
            AudioSource.file(file.path),
            initialPosition: Duration.zero,
            preload: true,
          );
          
          await _audioPlayer.play();
          debugPrint('✅ Local file playback started');
          isPlaying = true;
          progress = 0;
          audioError = null;
          isLoadingTrack = false;
          loadingTrackId = null;
          _startTicker();
          notifyListeners();
          return;
        } catch (e, stackTrace) {
          debugPrint('❌ Local file error: $e');
          debugPrint('Stack trace: $stackTrace');
          audioError = 'Cannot play local file: ${e.toString()}';
          isLoadingTrack = false;
          loadingTrackId = null;
          notifyListeners();
          return;
        }
      }

      // ── Bundled asset  (e.g. "assets/music/song.mp3") ─────────────────────
      if (url.startsWith('assets/')) {
        debugPrint('🎵 Playing bundled asset: $url');
        try {
          await _audioPlayer.setAudioSource(AudioSource.asset(url));
          await _audioPlayer.play();
          debugPrint('✅ Asset playback started');
          isPlaying = true;
          progress = 0;
          audioError = null;
          isLoadingTrack = false;
          loadingTrackId = null;
          _startTicker();
          notifyListeners();
          return;
        } catch (e) {
          debugPrint('❌ Asset error: $e');
          audioError = 'Bundled audio file not found.';
          isLoadingTrack = false;
          loadingTrackId = null;
          notifyListeners();
          return;
        }
      }

      // ── Jamendo or Direct HTTP/HTTPS URL ───────────────────────────────────
      if (url.startsWith('http://') || url.startsWith('https://')) {
        debugPrint('🎵 Playing streaming URL: $url');
        
        // Check connectivity for streaming URLs
        final hasInternet = await ConnectivityService.hasInternetConnection();
        if (!hasInternet) {
          debugPrint('❌ No internet');
          audioError = 'No internet connection. Connect to a network and try again.';
          isLoadingTrack = false;
          loadingTrackId = null;
          notifyListeners();
          return;
        }
        
        try {
          await _audioPlayer.setAudioSource(AudioSource.uri(Uri.parse(url)));
          await _audioPlayer.play();
          debugPrint('✅ Streaming playback started!');
          isPlaying = true;
          progress = 0;
          audioError = null;
          isLoadingTrack = false;
          loadingTrackId = null;
          _startTicker();
          notifyListeners();
          return;
        } catch (e) {
          debugPrint('❌ Streaming playback error: $e');
          audioError = 'Cannot play this stream: ${_friendlyError(e)}';
          isLoadingTrack = false;
          loadingTrackId = null;
          notifyListeners();
          return;
        }
      }

      // ── Unknown format ─────────────────────────────────────────────────────
      debugPrint('❌ Unrecognised audio URL format: $url');
      audioError = 'Unsupported audio source format.';
      isLoadingTrack = false;
      loadingTrackId = null;
      notifyListeners();
    } catch (e) {
      debugPrint('❌ CRITICAL error in _playCurrentTrack: $e');
      audioError = 'Unexpected error: ${_friendlyError(e)}';
      isLoadingTrack = false;
      loadingTrackId = null;
      notifyListeners();
    }
  }

  /// Convert raw exceptions to user-friendly messages
  String _friendlyError(Object e) {
    final msg = e.toString().toLowerCase();
    if (msg.contains('network') || msg.contains('socket') || msg.contains('connection')) {
      return 'Network error. Check your internet connection.';
    }
    if (msg.contains('format') || msg.contains('codec') || msg.contains('unsupported')) {
      return 'Audio format not supported on this device.';
    }
    if (msg.contains('permission') || msg.contains('denied')) {
      return 'Permission denied. Check app permissions.';
    }
    if (msg.contains('timeout')) {
      return 'Request timed out. Try again.';
    }
    return e.toString().length > 80 ? '${e.toString().substring(0, 80)}...' : e.toString();
  }


  /// Add a local file track to the user's library (saves to Supabase liked_songs).
  Future<void> addLocalTrackToLibrary(Track track) async {
    // Add to liked tracks locally
    _likedTracks.add(track.title);
    notifyListeners();

    // Persist to Supabase
    if (SupabaseService.isAvailable && SupabaseService.isLoggedIn) {
      try {
        await SupabaseService.likeSong(track);
        debugPrint('✅ Local track saved to Supabase: ${track.title}');
      } catch (e) {
        debugPrint('❌ Failed to save local track: $e');
      }
    }
  }

  /// Add a single track to the end of the queue (without playing it).
  /// Persists to Supabase so it survives app restarts.
  Future<void> addTrackToQueue(Track track) async {
    // Avoid duplicates — if already in queue, don't add again
    final alreadyIn = _queue.any((t) => t.audioUrl == track.audioUrl);
    if (!alreadyIn) {
      _queue = [..._queue, track];
    }
    notifyListeners();

    // Persist to Supabase
    if (SupabaseService.isAvailable && SupabaseService.isLoggedIn) {
      try {
        await SupabaseService.addToQueue(track, _queue.length - 1);
        debugPrint('✅ Track added to Supabase queue: ${track.title}');
      } catch (e) {
        debugPrint('❌ Failed to persist queue: $e');
      }
    }
  }

  /// Remove track from queue at specific index
  Future<void> removeFromQueue(int index) async {
    if (index < 0 || index >= _queue.length) return;
    
    // Don't allow removing the currently playing track
    if (index == _currentIndex) {
      debugPrint('⚠️ Cannot remove currently playing track');
      return;
    }
    
    _queue = [..._queue]..removeAt(index);
    
    // Adjust current index if needed
    if (index < _currentIndex) {
      _currentIndex--;
    }
    
    notifyListeners();
    
    // Sync with Supabase
    await _syncQueue();
  }

  /// Clear all tracks from queue except currently playing
  Future<void> clearQueue() async {
    if (_queue.isEmpty) return;
    
    final currentTrack = _queue[_currentIndex];
    _queue = [currentTrack];
    _currentIndex = 0;
    
    notifyListeners();
    
    // Sync with Supabase
    await _syncQueue();
  }

  /// Reorder queue by moving track from oldIndex to newIndex
  Future<void> reorderQueue(int oldIndex, int newIndex) async {
    if (oldIndex < 0 || oldIndex >= _queue.length) return;
    if (newIndex < 0 || newIndex >= _queue.length) return;
    if (oldIndex == newIndex) return;
    
    final track = _queue[oldIndex];
    _queue = [..._queue]..removeAt(oldIndex);
    _queue = [..._queue]..insert(newIndex, track);
    
    // Adjust current index if needed
    if (oldIndex == _currentIndex) {
      _currentIndex = newIndex;
    } else if (oldIndex < _currentIndex && newIndex >= _currentIndex) {
      _currentIndex--;
    } else if (oldIndex > _currentIndex && newIndex <= _currentIndex) {
      _currentIndex++;
    }
    
    notifyListeners();
    
    // Sync with Supabase
    await _syncQueue();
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
      isPlaying = false;
      notifyListeners();
    } else {
      // If player is stopped (e.g. after an error), restart the track
      final state = _audioPlayer.processingState;
      if (state == ProcessingState.idle || state == ProcessingState.completed) {
        await _playCurrentTrack();
      } else {
        await _audioPlayer.play();
      }
    }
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

  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners();
    debugPrint('🎨 Theme changed to: $mode');
  }

  void toggleLike([String? title]) {
    final key = title ?? currentTrack.title;
    if (_likedTracks.contains(key)) {
      _likedTracks.remove(key);
      _likedTrackObjects.removeWhere((t) => t.title == key);
      _syncLikedSong(key, false);
    } else {
      _likedTracks.add(key);
      
      // Find and store the full Track object
      Track? track = _queue.cast<Track?>().firstWhere(
        (t) => t?.title == key,
        orElse: () => null,
      );
      
      track ??= searchResults.cast<Track?>().firstWhere(
        (t) => t?.title == key,
        orElse: () => null,
      );
      
      track ??= currentTrack;
      
      // Add to liked track objects if not already there
      if (!_likedTrackObjects.any((t) => t.title == track!.title)) {
        _likedTrackObjects.add(track);
      }
      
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
  
  /// Load data from Supabase — called after every successful sign-in.
  Future<void> _loadSupabaseData() async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) {
      debugPrint('⚠️ _loadSupabaseData: not available or not logged in');
      return;
    }

    debugPrint('📥 Loading user data from Supabase...');

    try {
      // Liked songs
      final likedSongs = await SupabaseService.getLikedSongs();
      _likedTracks.clear();
      _likedTrackObjects.clear();
      _likedTracks.addAll(likedSongs.map((t) => t.title));
      _likedTrackObjects.addAll(likedSongs);
      debugPrint('✅ Loaded ${likedSongs.length} liked songs');

      // Followed artists
      final followedArtists = await SupabaseService.getFollowedArtists();
      _following.clear();
      _following.addAll(followedArtists);
      debugPrint('✅ Loaded ${followedArtists.length} followed artists');

      // Queue — only restore if nothing is currently playing.
      // Never overwrite the queue mid-playback; that's what causes the
      // "wrong song plays" bug when loadUserData() fires on tokenRefreshed.
      if (!isPlaying && !isLoadingTrack) {
        final queue = await SupabaseService.getQueue();
        if (queue.isNotEmpty) {
          _queue = queue;
          _currentIndex = 0;
          debugPrint('✅ Loaded ${queue.length} tracks in queue');
        }
      } else {
        debugPrint('⏭️ Skipping queue restore — playback in progress');
      }

      // Albums
      final albumsData = await SupabaseService.getUserAlbums();
      _userAlbums = [];
      for (final albumData in albumsData) {
        final tracks = await SupabaseService.getAlbumTracks(
            albumData['id'] as String);

        // Safely parse hex colors — fall back to defaults if missing/malformed
        Color parseColor(String? hex, Color fallback) {
          if (hex == null || hex.isEmpty) return fallback;
          try {
            return Color(
                int.parse(hex.replaceFirst('#', '0xFF')));
          } catch (_) {
            return fallback;
          }
        }

        _userAlbums.add(Album(
          id: albumData['id'] as String,
          name: albumData['name'] as String,
          description: albumData['description'] as String?,
          coverColors: [
            parseColor(albumData['cover_color_1'] as String?,
                const Color(0xFF8B5CF6)),
            parseColor(albumData['cover_color_2'] as String?,
                const Color(0xFF6D28D9)),
          ],
          isPublic: albumData['is_public'] as bool? ?? false,
          createdAt: DateTime.parse(albumData['created_at'] as String),
          tracks: tracks,
        ));
      }
      debugPrint('✅ Loaded ${_userAlbums.length} albums');

      notifyListeners();
      debugPrint('✅ All user data loaded from Supabase');
    } catch (e, stack) {
      debugPrint('❌ _loadSupabaseData error: $e');
      debugPrint('   Stack: $stack');
    }
  }
  
  /// Sync liked songs with Supabase
  Future<void> _syncLikedSong(String title, bool isLiked) async {
    if (!SupabaseService.isAvailable || !SupabaseService.isLoggedIn) return;
    
    try {
      if (isLiked) {
        // Try to find track in queue first
        Track? track = _queue.cast<Track?>().firstWhere(
          (t) => t?.title == title,
          orElse: () => null,
        );
        
        // If not in queue, check search results
        track ??= searchResults.cast<Track?>().firstWhere(
          (t) => t?.title == title,
          orElse: () => null,
        );
        
        // If still not found, use current track
        track ??= currentTrack;
        
        await SupabaseService.likeSong(track);
        debugPrint('✅ Liked song synced: ${track.title}');
      } else {
        await SupabaseService.unlikeSong(title);
        debugPrint('✅ Unliked song synced: $title');
      }
    } catch (e) {
      debugPrint('❌ Error syncing liked song: $e');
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
    _jamendoService.dispose();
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
