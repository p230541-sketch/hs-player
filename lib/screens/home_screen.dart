import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../models.dart';
import '../widgets/cover_art.dart';
import '../widgets/track_artwork.dart';
import '../widgets/feedback.dart';
import '../widgets/bouncing_wrapper.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Greeting(),
          SizedBox(height: 24),
          _DailyMixHero(),
          SizedBox(height: 28),
          _RecentlyPlayed(),
          _ExplorePublicPlaylists(),
          _EmptyStateHint(),
        ],
      ),
    );
  }
}

// ── Recently played ───────────────────────────────────────────────────────────

class _RecentlyPlayed extends StatelessWidget {
  const _RecentlyPlayed();

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final tracks = c.recentlyPlayed;
    if (tracks.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Recently played',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            GestureDetector(
              onTap: c.clearRecentlyPlayed,
              child: Text(
                'Clear',
                style: TextStyle(
                  color: AppColors.getTextMuted(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 178,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: tracks.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, i) => _RecentTile(track: tracks[i]),
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

class _RecentTile extends StatelessWidget {
  final Track track;
  const _RecentTile({required this.track});

  @override
  Widget build(BuildContext context) {
    const size = 124.0;

    return BouncingWrapper(
      onTap: () {
        AppScope.of(context, listen: false).playTrack(track);
        showSnack(context, 'Playing "${track.title}"',
            icon: Icons.play_arrow_rounded);
      },
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TrackArtwork(
              thumbnailUrl: track.thumbnailUrl,
              colors: track.coverColors,
              size: size,
              radius: 12,
              icon: Icons.music_note_rounded,
              seed: track.title.hashCode,
            ),
            const SizedBox(height: 8),
            Text(
              track.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              track.artist,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.getTextMuted(context),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Greeting ──────────────────────────────────────────────────────────────────

class _Greeting extends StatelessWidget {
  const _Greeting();

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _timeGreeting(),
          style: TextStyle(
            color: AppColors.getTextMuted(context),
            fontSize: 12,
            fontWeight: FontWeight.w500,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          'HS Player',
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

// ── Explore: community public playlists ─────────────────────────────────────────

class _ExplorePublicPlaylists extends StatefulWidget {
  const _ExplorePublicPlaylists();

  @override
  State<_ExplorePublicPlaylists> createState() =>
      _ExplorePublicPlaylistsState();
}

class _ExplorePublicPlaylistsState extends State<_ExplorePublicPlaylists> {
  Future<List<Album>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= AppScope.of(context, listen: false).fetchPublicAlbums();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Album>>(
      future: _future,
      builder: (context, snapshot) {
        final albums = snapshot.data ?? const <Album>[];
        if (albums.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explore community playlists',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 19,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 196,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: albums.length,
                separatorBuilder: (_, __) => const SizedBox(width: 14),
                itemBuilder: (context, i) =>
                    _PublicAlbumTile(album: albums[i]),
              ),
            ),
            const SizedBox(height: 32),
          ],
        );
      },
    );
  }
}

class _PublicAlbumTile extends StatelessWidget {
  final Album album;
  const _PublicAlbumTile({required this.album});

  @override
  Widget build(BuildContext context) {
    const size = 140.0;
    return BouncingWrapper(
      onTap: () async {
        showSnack(context, 'Loading "${album.name}"…', icon: Icons.sync_rounded);
        final ok =
            await AppScope.of(context, listen: false).playPublicAlbum(album.id);
        if (!context.mounted) return;
        showSnack(
          context,
          ok ? 'Playing "${album.name}"' : 'This playlist is empty',
          icon: ok ? Icons.play_arrow_rounded : Icons.info_outline_rounded,
        );
      },
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CoverArt(
                  colors: album.coverColors,
                  size: size,
                  radius: 14,
                  icon: Icons.queue_music_rounded,
                  seed: album.id.hashCode,
                ),
                Positioned(
                  right: 8,
                  bottom: 8,
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 22),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              album.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              'by ${album.creatorName ?? 'Unknown'}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: AppColors.getTextMuted(context),
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Daily Mix hero card ───────────────────────────────────────────────────────

class _DailyMixHero extends StatelessWidget {
  const _DailyMixHero();

  Future<void> _playDailyMix(BuildContext context) async {
    showSnack(
      context,
      'Building your mix from Jamendo…',
      icon: Icons.sync_rounded,
    );
    final controller = AppScope.of(context, listen: false);
    final success = await controller.playPersonalizedMix();
    if (!context.mounted) return;
    if (success) {
      showSnack(context, 'Playing Daily Mix!', icon: Icons.play_arrow_rounded);
    } else {
      showSnack(
        context,
        'Could not fetch mix. Check your internet connection.',
        icon: Icons.error_outline_rounded,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BouncingWrapper(
      onTap: () => _playDailyMix(context),
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D28D9), Color(0xFFA855F7), Color(0xFFEC4899)],
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.4),
              blurRadius: 30,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              // Decorative circles
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              Positioned(
                right: 30,
                top: 60,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.08),
                  ),
                ),
              ),
              // Text content
              Padding(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.22),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'JAMENDO MIX',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Daily Mix',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Tap for a mix based on what you love',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              // Play button
              Positioned(
                right: 18,
                bottom: 18,
                child: GestureDetector(
                  onTap: () => _playDailyMix(context),
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.25),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.play_arrow_rounded,
                      color: Color(0xFF6D28D9),
                      size: 28,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Empty state hint ──────────────────────────────────────────────────────────

class _EmptyStateHint extends StatelessWidget {
  const _EmptyStateHint();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.getSurface(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.getDivider(context)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.music_note_rounded,
            size: 48,
            color: AppColors.primary.withValues(alpha: 0.6),
          ),
          const SizedBox(height: 16),
          Text(
            'Your music lives here',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Search Jamendo to stream music, or go to\nYour Library to add local files.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.getTextMuted(context),
              fontSize: 13,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _HintChip(
                icon: Icons.search_rounded,
                label: 'Search',
                onTap: () {
                  // Navigate to search tab
                  final shell = context
                      .findAncestorStateOfType<State>()
                      ?.context;
                  if (shell != null) {
                    showSnack(context, 'Go to the Search tab to find music',
                        icon: Icons.search_rounded);
                  }
                },
              ),
              const SizedBox(width: 12),
              _HintChip(
                icon: Icons.folder_open_rounded,
                label: 'Local Files',
                onTap: () => showSnack(
                  context,
                  'Go to Your Library → Local Files',
                  icon: Icons.folder_open_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HintChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _HintChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: AppColors.primarySoft),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.primarySoft,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
