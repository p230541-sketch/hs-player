import 'package:flutter/material.dart';
import '../theme.dart';
import '../data.dart';
import '../models.dart';
import '../controller.dart';
import '../widgets/feedback.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final TextEditingController _ctrl;
  String _query = '';

  @override
  void initState() {
    super.initState();
    final c = AppScope.of(context, listen: false);
    _ctrl = TextEditingController(text: c.searchQuery);
    _query = c.searchQuery;
    _ctrl.addListener(() {
      setState(() => _query = _ctrl.text);
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);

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
          const SizedBox(height: 24),
          if (_query.isNotEmpty && c.searchResults.isNotEmpty)
            _youtubeResults(c)
          else if (_query.isNotEmpty && c.isSearching)
            _loadingIndicator()
          else if (_query.isNotEmpty && c.searchError.isNotEmpty)
            _errorMessage(c.searchError)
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
          const Icon(
            Icons.search_rounded,
            color: AppColors.primarySoft,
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
                // Search YouTube
                controller.searchYouTubeMusic(v.trim());
              },
              decoration: const InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Artists, songs, or podcasts',
                hintStyle: TextStyle(color: AppColors.textMuted, fontSize: 14),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () => _ctrl.clear(),
              child: const Icon(
                Icons.close_rounded,
                color: AppColors.textMuted,
                size: 18,
              ),
            )
          else
            GestureDetector(
              onTap: () => showActionSheet(
                context,
                title: 'Filter results',
                actions: [
                  SheetAction(
                    icon: Icons.music_note_rounded,
                    label: 'Songs',
                    onTap: () => showSnack(context, 'Filtering by songs'),
                  ),
                  SheetAction(
                    icon: Icons.person_rounded,
                    label: 'Artists',
                    onTap: () => showSnack(context, 'Filtering by artists'),
                  ),
                  SheetAction(
                    icon: Icons.album_rounded,
                    label: 'Albums',
                    onTap: () => showSnack(context, 'Filtering by albums'),
                  ),
                  SheetAction(
                    icon: Icons.queue_music_rounded,
                    label: 'Playlists',
                    onTap: () => showSnack(context, 'Filtering by playlists'),
                  ),
                ],
              ),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.textSecondary,
                  size: 16,
                ),
              ),
            ),
        ],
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
              AppScope.of(context, listen: false).playList(playlistTracks);
              showSnack(
                context,
                'Playing ${r.name}',
                icon: Icons.play_arrow_rounded,
              );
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
                    _ctrl.text = s.name;
                    showSnack(context, 'Searching ${s.name}');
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
                AppScope.of(context, listen: false)
                    .addRecentSearch(cat.name, cat.icon);
                showSnack(
                  context,
                  'Browsing ${cat.name}',
                  icon: cat.icon,
                );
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
}
