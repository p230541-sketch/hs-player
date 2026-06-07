import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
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
          const SizedBox(height: 16),
          _localMusicButton(context),
          const SizedBox(height: 24),
          if (_query.isNotEmpty && c.isSearching)
            _loadingIndicator()
          else if (_query.isNotEmpty && c.searchError.isNotEmpty)
            _errorMessage(c.searchError)
          else if (_query.isNotEmpty &&
              (c.searchResults.isNotEmpty ||
                  c.artistResults.isNotEmpty ||
                  c.albumResults.isNotEmpty))
            _resultsWithTabs(c)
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
        color: AppColors.getSurfaceAlt(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getDivider(context).withValues(alpha: 0.6)),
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
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 14,
              ),
              onSubmitted: (v) {
                if (v.trim().isEmpty) return;
                final controller = AppScope.of(context, listen: false);
                controller.addRecentSearch(
                  v.trim(),
                  Icons.search_rounded,
                );
                // Search Jamendo across tracks, artists and albums
                controller.searchJamendoMusic(v.trim());
                controller.searchArtistsAndAlbums(v.trim());
              },
              decoration: InputDecoration(
                isCollapsed: true,
                border: InputBorder.none,
                hintText: 'Artists, songs, or podcasts',
                hintStyle: TextStyle(color: AppColors.getTextMuted(context), fontSize: 14),
              ),
            ),
          ),
          if (_query.isNotEmpty)
            GestureDetector(
              onTap: () => _ctrl.clear(),
              child: Icon(
                Icons.close_rounded,
                color: AppColors.getTextMuted(context),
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
                  color: AppColors.getSurface(context),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.tune_rounded,
                  color: AppColors.getTextSecondary(context),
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
              Icon(
                Icons.search_off_rounded,
                color: AppColors.getTextMuted(context),
                size: 48,
              ),
              const SizedBox(height: 12),
              Text(
                'No results for "$_query"',
                style: TextStyle(
                  color: AppColors.getTextSecondary(context),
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
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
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
                color: AppColors.getSurfaceAlt(context),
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
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'Your recent searches will show up here',
                style: TextStyle(color: AppColors.getTextMuted(context), fontSize: 12),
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
                  onTap: () async {
                    _ctrl.text = s.name;
                    final controller = AppScope.of(context, listen: false);
                    controller.searchArtistsAndAlbums(s.name);
                    await controller.searchJamendoMusic(s.name);
                    if (!context.mounted) return;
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
                          style: TextStyle(
                            color: AppColors.getTextPrimary(context),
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
              onTap: () async {
                final controller = AppScope.of(context, listen: false);
                controller.addRecentSearch(cat.name, cat.icon);

                // Search for music by genre
                _ctrl.text = cat.name;
                controller.searchArtistsAndAlbums(cat.name);
                await controller.searchJamendoMusic(cat.name);
                
                if (!context.mounted) return;
                showSnack(
                  context,
                  'Searching ${cat.name}',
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

  Widget _resultsWithTabs(AppController c) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _resultTabs(c),
        const SizedBox(height: 16),
        if (c.searchTab == 0)
          c.searchResults.isEmpty
              ? _emptyResults('No songs found')
              : _youtubeResults(c)
        else if (c.searchTab == 1)
          c.artistResults.isEmpty
              ? _emptyResults('No artists found')
              : _artistResults(c)
        else
          c.albumResults.isEmpty
              ? _emptyResults('No albums found')
              : _albumResults(c),
      ],
    );
  }

  Widget _resultTabs(AppController c) {
    final tabs = [
      ('Songs', c.searchResults.length),
      ('Artists', c.artistResults.length),
      ('Albums', c.albumResults.length),
    ];
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          for (int i = 0; i < tabs.length; i++) ...[
            GestureDetector(
              onTap: () => c.setSearchTab(i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: c.searchTab == i
                      ? const LinearGradient(
                          colors: [AppColors.primary, AppColors.primaryDeep])
                      : null,
                  color: c.searchTab == i
                      ? null
                      : AppColors.getSurfaceAlt(context),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: c.searchTab == i
                        ? Colors.transparent
                        : AppColors.getDivider(context).withValues(alpha: 0.6),
                  ),
                ),
                child: Text(
                  '${tabs[i].$1} (${tabs[i].$2})',
                  style: TextStyle(
                    color: c.searchTab == i
                        ? Colors.white
                        : AppColors.getTextSecondary(context),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _emptyResults(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Text(message,
            style: TextStyle(
                color: AppColors.getTextMuted(context), fontSize: 14)),
      ),
    );
  }

  Widget _artistResults(AppController c) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: c.artistResults.length,
      itemBuilder: (context, i) {
        final artist = c.artistResults[i];
        final name = artist['name'] as String? ?? 'Unknown';
        final image = artist['image'] as String?;
        return InkWell(
          onTap: () async {
            showSnack(context, 'Loading $name…', icon: Icons.sync_rounded);
            final ok = await c.playJamendoArtist(name);
            if (!context.mounted) return;
            showSnack(context, ok ? 'Playing $name' : 'No tracks found',
                icon: ok ? Icons.play_arrow_rounded : Icons.info_outline_rounded);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _circleImage(image, Icons.person_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(Icons.play_arrow_rounded,
                    color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _albumResults(AppController c) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: c.albumResults.length,
      itemBuilder: (context, i) {
        final album = c.albumResults[i];
        final id = album['id']?.toString() ?? '';
        final name = album['name'] as String? ?? 'Unknown';
        final artistName = album['artist_name'] as String? ?? '';
        final image = album['image'] as String?;
        return InkWell(
          onTap: () async {
            showSnack(context, 'Loading $name…', icon: Icons.sync_rounded);
            final ok = await c.playJamendoAlbumById(id);
            if (!context.mounted) return;
            showSnack(context, ok ? 'Playing $name' : 'No tracks found',
                icon: ok ? Icons.play_arrow_rounded : Icons.info_outline_rounded);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                _squareImage(image),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.getTextPrimary(context),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        artistName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.textMuted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.play_arrow_rounded,
                    color: AppColors.textMuted, size: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _circleImage(String? url, IconData fallback) {
    final hasUrl = url != null && url.startsWith('http');
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.getSurfaceAlt(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasUrl
          ? Image.network(url, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Icon(fallback,
                  color: AppColors.primarySoft, size: 22))
          : Icon(fallback, color: AppColors.primarySoft, size: 22),
    );
  }

  Widget _squareImage(String? url) {
    final hasUrl = url != null && url.startsWith('http');
    return Container(
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: AppColors.getSurfaceAlt(context),
      ),
      clipBehavior: Clip.antiAlias,
      child: hasUrl
          ? Image.network(url, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(Icons.album_rounded,
                  color: AppColors.primarySoft, size: 24))
          : const Icon(Icons.album_rounded,
              color: AppColors.primarySoft, size: 24),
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
              'Search Results',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              '${c.searchResults.length} found',
              style: TextStyle(
                color: AppColors.getTextMuted(context),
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
                await c.playJamendoTrack(result);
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
                        color: AppColors.getSurfaceAlt(context),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: result.thumbnailUrl != null
                            ? Image.network(
                                result.thumbnailUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Icon(
                                    Icons.music_note_rounded,
                                    color: AppColors.primarySoft,
                                    size: 24,
                                  );
                                },
                              )
                            : const Icon(
                                Icons.music_note_rounded,
                                color: AppColors.primarySoft,
                                size: 24,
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
                            style: TextStyle(
                              color: AppColors.getTextPrimary(context),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            result.artist,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: AppColors.getTextSecondary(context),
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.music_note_rounded,
                                color: AppColors.getTextMuted(context),
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                result.duration,
                                style: TextStyle(
                                  color: AppColors.getTextMuted(context),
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
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.getTextMuted(context),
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
                                await c.playJamendoTrack(result);
                                if (!context.mounted) return;
                                showSnack(context, 'Playing ${result.title}');
                              },
                            ),
                            SheetAction(
                              icon: Icons.queue_music_rounded,
                              label: 'Add to queue',
                              onTap: () async {
                                await c.addTrackToQueue(result);
                                if (!context.mounted) return;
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
              'Searching music...',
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
                controller.searchJamendoMusic(_query);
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

  Widget _localMusicButton(BuildContext context) {
    return InkWell(
      onTap: () => _pickLocalMusicFile(context),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF10B981), Color(0xFF059669)],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10B981).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.folder_open_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Browse Local Music',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Play music from your device',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: Colors.white,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickLocalMusicFile(BuildContext context) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.audio,
        allowMultiple: false,
      );

      if (result == null || result.files.isEmpty) {
        // User cancelled
        return;
      }

      final file = result.files.first;
      final filePath = file.path;

      if (filePath == null) {
        if (!context.mounted) return;
        showSnack(
          context,
          'Could not access file',
          icon: Icons.error_outline_rounded,
        );
        return;
      }

      // Extract file name without extension for title
      final fileName = file.name;
      final title = fileName.contains('.')
          ? fileName.substring(0, fileName.lastIndexOf('.'))
          : fileName;

      // Create a Track object for the local file
      final track = Track(
        title: title,
        artist: 'Local File',
        duration: '0:00', // Duration will be detected by audio player
        plays: '',
        dateAdded: DateTime.now().toString(),
        coverColors: const [Color(0xFF10B981), Color(0xFF059669)],
        audioUrl: filePath, // Local file path
        thumbnailUrl: null,
      );

      if (!context.mounted) return;
      final controller = AppScope.of(context, listen: false);

      // Play the track
      await controller.playTrack(track);

      if (!context.mounted) return;
      showSnack(
        context,
        'Playing $title',
        icon: Icons.play_arrow_rounded,
      );
    } catch (e) {
      debugPrint('Error picking local music file: $e');
      if (!context.mounted) return;
      showSnack(
        context,
        'Failed to open file: $e',
        icon: Icons.error_outline_rounded,
      );
    }
  }
}
