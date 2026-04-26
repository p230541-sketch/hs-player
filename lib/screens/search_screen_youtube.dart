import 'package:flutter/material.dart';
import '../theme.dart';
import '../data.dart';
import '../models.dart';
import '../controller.dart';
import '../widgets/feedback.dart';
import '../services/local_music_service.dart';
import 'artist_screen.dart';

class SearchScreenYouTube extends StatefulWidget {
  const SearchScreenYouTube({super.key});

  @override
  State<SearchScreenYouTube> createState() => _SearchScreenYouTubeState();
}

class _SearchScreenYouTubeState extends State<SearchScreenYouTube> {
  late final TextEditingController _ctrl;
  String _query = '';
  bool _useYouTube = true; // Toggle between local and YouTube search
  List<Track> _localTracks = [];
  bool _isLoadingLocal = false;
  String? _localError;

  @override
  void initState() {
    super.initState();
    final c = AppScope.of(context, listen: false);
    _ctrl = TextEditingController(text: c.searchQuery);
    _query = c.searchQuery;
    _ctrl.addListener(() {
      setState(() => _query = _ctrl.text);
    });
    
    // Load local music when screen initializes
    _loadLocalMusic();
  }
  
  Future<void> _loadLocalMusic() async {
    setState(() {
      _isLoadingLocal = true;
      _localError = null;
    });
    
    try {
      final tracks = await LocalMusicService.scanLocalMusic();
      setState(() {
        _localTracks = tracks;
        _isLoadingLocal = false;
      });
    } catch (e) {
      setState(() {
        _localError = e.toString();
        _isLoadingLocal = false;
      });
    }
  }
  
  Future<void> _pickMusicFiles() async {
    try {
      final newTracks = await LocalMusicService.pickMusicFiles();
      if (newTracks.isNotEmpty) {
        setState(() {
          _localTracks.addAll(newTracks);
        });
        showSnack(
                      // ignore: use_build_context_synchronously
          context,
          'Added ${newTracks.length} music file${newTracks.length > 1 ? 's' : ''}',
          icon: Icons.music_note_rounded,
        );
      }
    } catch (e) {
      showSnack(
                      // ignore: use_build_context_synchronously
        context,
        'Error adding music files: $e',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);

    final matchingArtists = _query.isEmpty
        ? <Artist>[]
        : allArtists.where((a) => a.name.toLowerCase().contains(_query.toLowerCase())).toList();

    final filteredCats = _query.isEmpty
        ? browseCategories
        : browseCategories
            .where(
              (cat) => cat.name.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    final filteredRecents = _query.isEmpty
        ? c.recents
        : c.recents
            .where(
              (r) => r.name.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _searchBar(),
          const SizedBox(height: 16),
          _searchModeToggle(),
          const SizedBox(height: 24),
          if (matchingArtists.isNotEmpty) ...[
            _artistSearchResults(matchingArtists),
            const SizedBox(height: 24),
          ],
          if (_query.isNotEmpty && _useYouTube && c.searchResults.isNotEmpty)
            _youtubeResults(c)
          else if (_query.isNotEmpty && _useYouTube && c.isSearching)
            _loadingIndicator()
          else if (_query.isNotEmpty && _useYouTube && c.searchError.isNotEmpty)
            _errorMessage(c.searchError)
          else if (_query.isNotEmpty && !_useYouTube)
            _localSearchResults()
          else if (!_useYouTube)
            _localMusicSection()
          else if (_query.isNotEmpty)
            _searchResults(filteredRecents, filteredCats)
          else ...[
            _recentSearches(c, c.recents),
            const SizedBox(height: 28),
            _browseAll(filteredCats),
          ],
        ],
      ),
    );
  }

  Widget _artistSearchResults(List<Artist> artists) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Artists',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...artists.map((artist) => _resultRow(artist.name, Icons.person, () {
              FocusScope.of(context).unfocus(); // dismiss keyboard
              final controller = AppScope.of(context, listen: false);
              controller.addRecentSearch(artist.name, Icons.person);
              controller.selectArtist(artist.name);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (newContext) => AppScope(
                    controller: controller, // Share same AppController context globally
                    child: ArtistScreen(
                      onBack: () => Navigator.of(newContext).pop(),
                    ),
                  ),
                ),
              );
            })),
      ],
    );
  }

  Widget _searchBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(
            _useYouTube
                ? Icons.youtube_searched_for_rounded
                : Icons.search_rounded,
            color: _useYouTube ? Colors.red : AppColors.primarySoft,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _ctrl,
              cursorColor: AppColors.primary,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
              ),
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                final controller = AppScope.of(context, listen: false);
                controller.addRecentSearch(
                  v.trim(),
                  Icons.search_rounded,
                );
                if (_useYouTube) {
                  // Search YouTube
                  controller.searchYouTubeMusic(v.trim());
                } else {
                  showSnack(context, 'Searching for "$v"');
                }
              },
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: _useYouTube
                    ? 'Search YouTube for music...'
                    : 'Artists, songs, or podcasts',
                hintStyle:
                    const TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () {
                _ctrl.clear();
                AppScope.of(context, listen: false).clearSearchResults();
              },
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            ),
        ],
      ),
    );
  }

  Widget _searchModeToggle() {
    return Row(
      children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _useYouTube = false),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: !_useYouTube ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.library_music_rounded,
                    color: !_useYouTube ? Colors.white : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Local',
                    style: TextStyle(
                      color: !_useYouTube ? Colors.white : AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _useYouTube = true),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: _useYouTube ? AppColors.primary : AppColors.surface,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.youtube_searched_for_rounded,
                    color: _useYouTube ? Colors.white : AppColors.textMuted,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'YouTube',
                    style: TextStyle(
                      color: _useYouTube ? Colors.white : AppColors.textMuted,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _youtubeResults(AppController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Results from YouTube',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${c.searchResults.length} found',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: c.searchResults.length,
          itemBuilder: (context, i) {
            final result = c.searchResults[i];
            return InkWell(
              onTap: () async {
                await c.playYouTubeTrack(result);
                if (!context.mounted) return;
                showSnack(
                  context,
                  'Playing ${result.title}',
                  icon: Icons.play_arrow_rounded,
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    // Thumbnail
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        color: AppColors.surfaceAlt,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          result.thumbnailUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.music_note_rounded,
                              color: AppColors.primarySoft,
                              size: 24,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Track info
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            result.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            result.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              const Icon(
                                Icons.play_circle_outline_rounded,
                                color: AppColors.textMuted,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                result.viewCount,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                result.duration,
                                style: const TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // More button
                    IconButton(
                      icon: const Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textMuted,
                        size: 20,
                      ),
                      onPressed: () {
                        showActionSheet(
                          context,
                          title: result.title,
                          actions: [
                            SheetAction(
                              icon: Icons.play_arrow_rounded,
                              label: 'Play now',
                              onTap: () async {
                                await c.playYouTubeTrack(result);
                                if (!context.mounted) return;
                                showSnack(context, 'Playing ${result.title}');
                              },
                            ),
                            SheetAction(
                              icon: Icons.queue_music_rounded,
                              label: 'Add to queue',
                              onTap: () {
                                showSnack(context, 'Added to queue');
                              },
                            ),
                            SheetAction(
                              icon: Icons.favorite_border_rounded,
                              label: 'Like',
                              onTap: () {
                                c.toggleLike(result.title);
                                showSnack(context, 'Added to Liked Songs');
                              },
                            ),
                            SheetAction(
                              icon: Icons.share_rounded,
                              label: 'Share',
                              onTap: () {
                                showSnack(context, 'Link copied!');
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _loadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            CircularProgressIndicator(
              color: AppColors.primary,
              strokeWidth: 2,
            ),
            SizedBox(height: 16),
            Text(
              'Searching YouTube...',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorMessage(String error) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.textMuted,
              size: 48,
            ),
            const SizedBox(height: 12),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                final controller = AppScope.of(context, listen: false);
                controller.searchYouTubeMusic(_query);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _searchResults(
    List<RecentSearch> recents,
    List<CategoryTile> cats,
  ) {
    if (recents.isEmpty && cats.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.search_off_rounded,
                color: AppColors.textMuted,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'No results for "$_query"',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Results for "$_query"',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        ...recents.map((r) => _resultRow(r.name, r.icon, () {
              // Check if it's an artist (person icon)
              if (r.icon == Icons.person) {
                // Navigate to artist profile
                final controller = AppScope.of(context, listen: false);
                // Find the artist in allArtists
                try {
                  final artist = allArtists.firstWhere(
                    (a) => a.name == r.name,
                  );
                  controller.selectArtist(artist.name);
                  // Open artist screen with AppScope
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (newContext) => AppScope(
                        controller: controller,
                        child: ArtistScreen(
                          onBack: () => Navigator.of(newContext).pop(),
                        ),
                      ),
                    ),
                  );
                } catch (e) {
                  showSnack(context, 'Artist not found');
                }
              } else {
                // Play playlist for other types
                AppScope.of(context, listen: false).playList(playlistTracks);
                showSnack(
                  context,
                  'Playing ${r.name}',
                  icon: Icons.play_arrow_rounded,
                );
              }
            })),
        ...cats.map((cat) => _resultRow(cat.name, cat.icon, () {
              showSnack(context, 'Browsing ${cat.name}');
            })),
      ],
    );
  }

  Widget _resultRow(String name, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surfaceAlt,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primarySoft, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                name,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(
              Icons.north_west_rounded,
              size: 16,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }

  Widget _recentSearches(AppController c, List<RecentSearch> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent searches',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            if (items.isNotEmpty)
              Builder(
                builder: (rowCtx) => InkWell(
                  onTap: () async {
                    final controller = AppScope.of(rowCtx, listen: false);
                    final ok = await showConfirmDialog(
                      rowCtx,
                      title: 'Clear recent searches?',
                      message: 'This will remove all recent searches.',
                      confirmLabel: 'Clear',
                      destructive: true,
                    );
                    if (!ok) return;
                    if (!rowCtx.mounted) return;
                    controller.clearRecents();
                    showSnack(rowCtx, 'Recent searches cleared');
                  },
                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        color: AppColors.primarySoft,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        if (items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Your recent searches will show up here',
                style: TextStyle(color: AppColors.textMuted, fontSize: 12),
              ),
            ),
          )
        else
          SizedBox(
            height: 110,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (context, index) => const SizedBox(width: 16),
              itemBuilder: (context, i) {
                final s = items[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(40),
                  onTap: () {
                    // Check if it's an artist (person icon)
                    if (s.icon == Icons.person) {
                      // Navigate to artist profile
                      final controller = AppScope.of(context, listen: false);
                      try {
                        final artist = allArtists.firstWhere(
                          (a) => a.name == s.name,
                        );
                        controller.selectArtist(artist.name);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (newContext) => AppScope(
                              controller: controller,
                              child: ArtistScreen(
                                onBack: () => Navigator.of(newContext).pop(),
                              ),
                            ),
                          ),
                        );
                      } catch (e) {
                        showSnack(context, 'Artist not found');
                      }
                    } else {
                      // Search for other types
                      _ctrl.text = s.name;
                      if (_useYouTube) {
                        AppScope.of(context, listen: false)
                            .searchYouTubeMusic(s.name);
                      } else {
                        showSnack(context, 'Searching ${s.name}');
                      }
                    }
                  },
                  child: Column(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: s.avatarColors,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: s.avatarColors.last.withValues(alpha: 0.4),
                              blurRadius: 14,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Icon(
                          s.icon,
                          color: Colors.white.withValues(alpha: 0.9),
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: 80,
                        child: Text(
                          s.name,
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.textPrimary,
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _browseAll(List<CategoryTile> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Browse all',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 14),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
          ),
          itemBuilder: (context, i) {
            final cat = items[i];
            return InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () {
                final controller = AppScope.of(context, listen: false);
                controller.addRecentSearch(cat.name, cat.icon);
                if (_useYouTube) {
                  controller.searchYouTubeMusic(cat.name);
                } else {
                  showSnack(
                    context,
                    'Browsing ${cat.name}',
                    icon: cat.icon,
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [cat.color, cat.color.withValues(alpha: 0.7)],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: cat.color.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        cat.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    Positioned(
                      right: -8,
                      bottom: -6,
                      child: Transform.rotate(
                        angle: 0.4,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            cat.icon,
                            color: Colors.white.withValues(alpha: 0.95),
                            size: 28,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _localSearchResults() {
    final filteredTracks = _query.isEmpty 
        ? _localTracks 
        : _localTracks.where((track) {
            final query = _query.toLowerCase();
            return track.title.toLowerCase().contains(query) ||
                   track.artist.toLowerCase().contains(query);
          }).toList();

    if (filteredTracks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.search_off_rounded,
                color: AppColors.textMuted,
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                _query.isEmpty 
                    ? 'No local music files found'
                    : 'No results for "$_query"',
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
              if (_query.isEmpty) ...[
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: _pickMusicFiles,
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add Music Files'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _query.isEmpty ? 'Local Music' : 'Search Results',
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${filteredTracks.length} found',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: filteredTracks.length,
          itemBuilder: (context, i) {
            final track = filteredTracks[i];
            return _localTrackTile(track);
          },
        ),
      ],
    );
  }

  Widget _localMusicSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Local Music',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _loadLocalMusic,
                  icon: Icon(
                    _isLoadingLocal 
                        ? Icons.refresh_rounded 
                        : Icons.refresh_rounded,
                    color: AppColors.primarySoft,
                    size: 20,
                  ),
                ),
                IconButton(
                  onPressed: _pickMusicFiles,
                  icon: const Icon(
                    Icons.add_rounded,
                    color: AppColors.primarySoft,
                    size: 20,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_isLoadingLocal)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  CircularProgressIndicator(
                    color: AppColors.primary,
                    strokeWidth: 2,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Scanning for music files...',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          )
        else if (_localError != null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.textMuted,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _localError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadLocalMusic,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          )
        else if (_localTracks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 40),
            child: Center(
              child: Column(
                children: [
                  const Icon(
                    Icons.library_music_outlined,
                    color: AppColors.textMuted,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'No local music files found',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Add music files to get started',
                    style: TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _pickMusicFiles,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Add Music Files'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final controller = AppScope.of(context, listen: false);
                        controller.playList(_localTracks);
                        showSnack(
                          context,
                          'Playing all local music',
                          icon: Icons.play_arrow_rounded,
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Play All'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        final controller = AppScope.of(context, listen: false);
                        final shuffledTracks = List<Track>.from(_localTracks)..shuffle();
                        controller.playList(shuffledTracks);
                        showSnack(
                          context,
                          'Shuffling local music',
                          icon: Icons.shuffle_rounded,
                        );
                      },
                      icon: const Icon(Icons.shuffle_rounded),
                      label: const Text('Shuffle'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // Track list
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _localTracks.length > 10 ? 10 : _localTracks.length,
                itemBuilder: (context, i) {
                  final track = _localTracks[i];
                  return _localTrackTile(track);
                },
              ),
              if (_localTracks.length > 10)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: TextButton(
                    onPressed: () {
                      setState(() => _query = ''); // This will show all tracks in search results
                    },
                    child: Text(
                      'Show all ${_localTracks.length} tracks',
                      style: const TextStyle(
                        color: AppColors.primarySoft,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _localTrackTile(Track track) {
    final controller = AppScope.of(context, listen: false);
    final isCurrentTrack = controller.currentTrack.title == track.title;
    final isLiked = controller.isLiked(track.title);

    return InkWell(
      onTap: () async {
        await controller.playTrack(track);
        if (!context.mounted) return;
        showSnack(
                      // ignore: use_build_context_synchronously
          context,
          'Playing ${track.title}',
          icon: Icons.play_arrow_rounded,
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            // Album art / icon
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                gradient: LinearGradient(
                  colors: track.coverColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Icon(
                isCurrentTrack && controller.isPlaying
                    ? Icons.pause_rounded
                    : Icons.music_note_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            // Track info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    track.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isCurrentTrack 
                          ? AppColors.primary 
                          : AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    track.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      const Icon(
                        Icons.folder_rounded,
                        color: AppColors.textMuted,
                        size: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        track.plays,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        track.duration,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Like button
            IconButton(
              onPressed: () {
                controller.toggleLike(track.title);
                showSnack(
                  context,
                  isLiked ? 'Removed from Liked Songs' : 'Added to Liked Songs',
                  icon: isLiked ? Icons.heart_broken : Icons.favorite_rounded,
                );
              },
              icon: Icon(
                isLiked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: isLiked ? Colors.red : AppColors.textMuted,
                size: 20,
              ),
            ),
            // More button
            IconButton(
              icon: const Icon(
                Icons.more_vert_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
              onPressed: () {
                showActionSheet(
                  context,
                  title: track.title,
                  actions: [
                    SheetAction(
                      icon: Icons.play_arrow_rounded,
                      label: 'Play now',
                      onTap: () async {
                        await controller.playTrack(track);
                        if (!context.mounted) return;
                      // ignore: use_build_context_synchronously
                        showSnack(context, 'Playing ${track.title}');
                      },
                    ),
                    SheetAction(
                      icon: Icons.queue_music_rounded,
                      label: 'Add to queue',
                      onTap: () {
                        showSnack(context, 'Added to queue');
                      },
                    ),
                    SheetAction(
                      icon: isLiked ? Icons.heart_broken : Icons.favorite_rounded,
                      label: isLiked ? 'Remove from Liked Songs' : 'Add to Liked Songs',
                      onTap: () {
                        controller.toggleLike(track.title);
                        showSnack(
                          context,
                          isLiked ? 'Removed from Liked Songs' : 'Added to Liked Songs',
                        );
                      },
                    ),
                    SheetAction(
                      icon: Icons.album_rounded,
                      label: 'Add to album',
                      onTap: () {
                        _showAddToAlbumDialog(context, controller, track);
                      },
                    ),
                    SheetAction(
                      icon: Icons.info_outline_rounded,
                      label: 'Track info',
                      onTap: () {
                        showSnack(context, 'File: ${track.audioUrl}');
                      },
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddToAlbumDialog(BuildContext context, AppController controller, Track track) {
    final albums = controller.userAlbums;
    
    if (albums.isEmpty) {
      showSnack(context, 'No albums available. Create an album first!');
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Add to Album',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w800,
          ),
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: albums.length,
            itemBuilder: (context, index) {
              final album = albums[index];
              return ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: album.coverColors),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.album_rounded,
                    color: Colors.white70,
                    size: 24,
                  ),
                ),
                title: Text(
                  album.name,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  '${album.tracks.length} tracks',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                onTap: () async {
                  Navigator.pop(dialogContext);
                  
                  final success = await controller.addTrackToAlbum(album.id, track);
                  
                  if (success) {
                    showSnack(
                      // ignore: use_build_context_synchronously
                      context,
                      'Added "${track.title}" to "${album.name}"',
                      icon: Icons.check_circle_rounded,
                    );
                  } else {
                    showSnack(
                      // ignore: use_build_context_synchronously
                      context,
                      'Failed to add track to album',
                      icon: Icons.error_outline_rounded,
                    );
                  }
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppColors.textMuted),
            ),
          ),
        ],
      ),
    );
  }
}
