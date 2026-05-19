import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../models.dart';
import '../widgets/feedback.dart';

class AlbumScreen extends StatelessWidget {
  final Album album;
  
  const AlbumScreen({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context);
    
    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.getBgGradient(context)),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context),
            _buildAlbumHeader(),
            _buildTrackList(ctrl),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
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
    );
  }

  Widget _buildAlbumHeader() {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Album cover
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: album.coverColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: album.coverColors.first.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(
                Icons.album_rounded,
                size: 80,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 24),
            
            // Album name
            Text(
              album.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            
            if (album.description != null) ...[
              const SizedBox(height: 8),
              Text(
                album.description!,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            
            const SizedBox(height: 12),
            
            // Track count and visibility
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  album.isPublic ? Icons.public : Icons.lock_outline,
                  size: 16,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  '${album.tracks.length} tracks',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackList(AppController ctrl) {
    if (album.tracks.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.music_note_outlined,
                size: 64,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'No tracks yet',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Add songs from search or library',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final track = album.tracks[index];
            return _buildTrackTile(context, ctrl, track, index);
          },
          childCount: album.tracks.length,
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
              color: AppColors.getSurfaceAlt(context).withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isPlaying 
                  ? AppColors.primary.withValues(alpha: 0.5)
                  : AppColors.getDivider(context).withValues(alpha: 0.3),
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
                
                // Thumbnail
                if (track.thumbnailUrl != null)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      track.thumbnailUrl!,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _defaultCover(track),
                    ),
                  )
                else
                  _defaultCover(track),
                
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
                
                // Like button
                IconButton(
                  icon: Icon(
                    ctrl.isLiked(track.title)
                      ? Icons.favorite
                      : Icons.favorite_border,
                    color: ctrl.isLiked(track.title)
                      ? AppColors.primary
                      : AppColors.textMuted,
                    size: 20,
                  ),
                  onPressed: () {
                    ctrl.toggleLike(track.title);
                    showSnack(
                      context,
                      ctrl.isLiked(track.title) ? 'Added to Liked Songs' : 'Removed from Liked Songs',
                      icon: Icons.favorite,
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

  Widget _defaultCover(Track track) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: track.coverColors),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Icon(
        Icons.music_note,
        color: Colors.white70,
        size: 24,
      ),
    );
  }
}
