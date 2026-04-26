import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../models.dart';
import '../data.dart';
import '../widgets/feedback.dart';
import '../widgets/cover_art.dart';

class LikedSongsScreen extends StatelessWidget {
  const LikedSongsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context);
    
    // Get all tracks that are liked
    final allTracks = [
      ...popularTracks,
      ...playlistTracks,
      ...ctrl.searchResults.map((r) => r.toTrack()),
    ];
    
    final likedTracks = allTracks.where((track) => ctrl.isLiked(track.title)).toList();
    
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, likedTracks.length),
            _buildHeader(context, likedTracks),
            if (likedTracks.isNotEmpty)
              _buildTrackList(context, ctrl, likedTracks)
            else
              _buildEmptyState(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, int trackCount) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      leading: IconButton(
        icon: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppColors.surfaceAlt,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.divider.withValues(alpha: 0.6)),
          ),
          child: const Icon(Icons.arrow_back_rounded, color: AppColors.textPrimary, size: 18),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        'Liked Songs ($trackCount)',
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w800,
          fontSize: 17,
          letterSpacing: -0.3,
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, List<Track> likedTracks) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Liked Songs cover
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE91E63), Color(0xFFAD1457)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE91E63).withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.favorite_rounded,
                size: 80,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            
            // Title
            const Text(
              'Liked Songs',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 32,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.8,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 8),
            
            // Subtitle
            Text(
              likedTracks.isEmpty 
                ? 'No liked songs yet'
                : '${likedTracks.length} songs you love',
              style: const TextStyle(
                color: AppColors.textMuted,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (likedTracks.isNotEmpty) ...[
              const SizedBox(height: 24),
              
              // Play all button
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        final ctrl = AppScope.of(context, listen: false);
                        ctrl.playList(likedTracks);
                        showSnack(
                          context,
                          'Playing ${likedTracks.length} liked songs',
                          icon: Icons.play_arrow_rounded,
                        );
                      },
                      child: Container(
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFE91E63), Color(0xFFAD1457)],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE91E63).withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Play All',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Shuffle button
                  GestureDetector(
                    onTap: () {
                      final ctrl = AppScope.of(context, listen: false);
                      final shuffled = List<Track>.from(likedTracks)..shuffle();
                      ctrl.playList(shuffled);
                      showSnack(
                        context,
                        'Shuffling liked songs',
                        icon: Icons.shuffle_rounded,
                      );
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceAlt,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: AppColors.divider),
                      ),
                      child: const Icon(
                        Icons.shuffle_rounded,
                        color: AppColors.textSecondary,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTrackList(BuildContext context, AppController ctrl, List<Track> likedTracks) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final track = likedTracks[index];
            return _buildTrackTile(context, ctrl, track, index);
          },
          childCount: likedTracks.length,
        ),
      ),
    );
  }

  Widget _buildTrackTile(BuildContext context, AppController ctrl, Track track, int index) {
    final isPlaying = ctrl.currentTrack.title == track.title && ctrl.isPlaying;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => ctrl.playTrack(track),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying 
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.divider.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                // Track number or playing indicator
                SizedBox(
                  width: 32,
                  child: Center(
                    child: isPlaying
                      ? const Icon(
                          Icons.equalizer_rounded,
                          color: AppColors.primary,
                          size: 20,
                        )
                      : Text(
                          '${index + 1}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Album art
                CoverArt(
                  colors: track.coverColors,
                  size: 48,
                  radius: 8,
                  seed: index + 100,
                ),
                
                const SizedBox(width: 12),
                
                // Track info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        style: TextStyle(
                          color: isPlaying ? AppColors.primary : AppColors.textPrimary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        track.artist,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                
                // Duration
                Text(
                  track.duration,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                
                const SizedBox(width: 8),
                
                // Unlike button (always filled since these are liked songs)
                IconButton(
                  icon: const Icon(
                    Icons.favorite,
                    color: Color(0xFFE91E63),
                    size: 20,
                  ),
                  onPressed: () {
                    ctrl.toggleLike(track.title);
                    showSnack(
                      context,
                      'Removed from Liked Songs',
                      icon: Icons.favorite_border,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(48),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 80,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 24),
              const Text(
                'No liked songs yet',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Songs you like will appear here.\nTap the ♥ on any song to add it to your collection.',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              
              // Browse music button
              Builder(
                builder: (context) => GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDeep],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Text(
                      'Browse Music',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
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