import 'package:flutter/material.dart';
import '../theme.dart';

import '../models.dart';
import '../controller.dart';
import '../widgets/cover_art.dart';
import '../widgets/feedback.dart';

class ArtistScreen extends StatelessWidget {
  final VoidCallback onBack;
  const ArtistScreen({super.key, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final artist = c.selectedArtist;
    
    if (artist == null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.getSurfaceAlt(context),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.getDivider(context).withValues(alpha: 0.6)),
              ),
              child: Icon(Icons.arrow_back_rounded, color: AppColors.getTextPrimary(context), size: 18),
            ),
            onPressed: onBack,
          ),
          title: Text(
            'Artist',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
        ),
        body: Container(
          decoration: BoxDecoration(gradient: AppColors.getBgGradient(context)),
          child: _noArtistsView(context),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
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
          onPressed: onBack,
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.bgGradient),
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _hero(artist),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _ActionBar(artist: artist),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _Popular(artist: artist),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _noArtistsView(BuildContext context) {
    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.person_search_rounded,
                size: 80,
                color: AppColors.textMuted.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 24),
              const Text(
                'No Artists Yet',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Follow artists to see them here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: onBack,
                icon: const Icon(Icons.search_rounded),
                label: const Text('Discover Artists'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(Artist artist) {
    return Container(
      height: 320,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: artist.coverColors,
          stops: const [0.0, 0.5, 1.0],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _ArtistPortraitPainter()),
          ),
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    AppColors.background.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 50),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (artist.verified)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.95),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.5),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                        SizedBox(width: 4),
                        Text(
                          'VERIFIED ARTIST',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 12),
                Text(
                  artist.name,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                    height: 1.0,
                    shadows: [
                      Shadow(
                        blurRadius: 12,
                        color: Colors.black.withValues(alpha: 0.4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.headphones_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${artist.monthlyListeners} monthly listeners',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionBar extends StatelessWidget {
  final Artist artist;
  const _ActionBar({required this.artist});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final following = c.isFollowing(artist.name);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              c.toggleFollow(artist.name);
              showSnack(
                context,
                following
                    ? 'Unfollowed ${artist.name}'
                    : 'Following ${artist.name}',
                icon: following
                    ? Icons.person_remove_rounded
                    : Icons.person_add_rounded,
              );
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              decoration: BoxDecoration(
                color: following
                    ? AppColors.surfaceAlt
                    : AppColors.primary.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                following ? 'Following' : 'Follow',
                style: TextStyle(
                  color: following
                      ? AppColors.textPrimary
                      : AppColors.primarySoft,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GestureDetector(
            onTap: () => showSnack(
              context,
              'Share link copied',
              icon: Icons.share_rounded,
            ),
            child: _iconChip(Icons.share_rounded),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => showActionSheet(
              context,
              title: artist.name,
              actions: [
                SheetAction(
                  icon: Icons.notifications_active_rounded,
                  label: 'Notify on new release',
                  onTap: () => showSnack(context, 'Notifications enabled'),
                ),
                SheetAction(
                  icon: Icons.share_rounded,
                  label: 'Share artist',
                  onTap: () => showSnack(context, 'Share link copied'),
                ),
                SheetAction(
                  icon: Icons.report_rounded,
                  label: 'Report',
                  onTap: () => showSnack(context, 'Report submitted'),
                  destructive: true,
                ),
              ],
            ),
            child: _iconChip(Icons.more_horiz_rounded),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () {
              c.playList(artist.popularTracks.toList());
              showSnack(
                context,
                'Playing ${artist.name}',
                icon: Icons.play_arrow_rounded,
              );
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primarySoft, AppColors.primary],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.5),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconChip(IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.surfaceAlt,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.divider),
      ),
      child: Icon(icon, color: AppColors.textSecondary, size: 16),
    );
  }
}

class _Popular extends StatelessWidget {
  final Artist artist;
  const _Popular({required this.artist});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final tracks = artist.popularTracks;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 12),
        ...tracks.asMap().entries.map((entry) {
          final i = entry.key;
          final t = entry.value;
          final isCurrent = c.currentTrack.title == t.title;
          return InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () {
              c.playList(tracks.toList(), startAt: i);
              showSnack(
                context,
                'Playing ${t.title}',
                icon: Icons.play_arrow_rounded,
              );
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  SizedBox(
                    width: 22,
                    child: Text(
                      '${i + 1}',
                      style: TextStyle(
                        color: i < 3
                            ? AppColors.primarySoft
                            : AppColors.textMuted,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  CoverArt(
                    colors: t.coverColors,
                    size: 48,
                    radius: 8,
                    seed: i + 50,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          t.title,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isCurrent
                                ? AppColors.primarySoft
                                : AppColors.textPrimary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.2,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.play_circle_outline_rounded,
                              size: 11,
                              color: AppColors.textMuted,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              t.plays,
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
                  Text(
                    t.duration,
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => _showTrackSheet(context, t),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.more_vert_rounded,
                        color: AppColors.textMuted,
                        size: 16,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  void _showTrackSheet(BuildContext context, Track t) {
    final c = AppScope.of(context, listen: false);
    final liked = c.isLiked(t.title);
    showActionSheet(
      context,
      title: t.title,
      actions: [
        SheetAction(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_outline,
          label: liked ? 'Remove from liked' : 'Add to liked',
          onTap: () {
            c.toggleLike(t.title);
            showSnack(context, liked ? 'Removed from liked' : 'Added to liked');
          },
        ),
        SheetAction(
          icon: Icons.add_rounded,
          label: 'Add to queue',
          onTap: () => showSnack(context, 'Added to queue'),
        ),
        SheetAction(
          icon: Icons.library_add_rounded,
          label: 'Add to album',
          onTap: () => _showAddToAlbumDialog(context, c, t),
        ),
        SheetAction(
          icon: Icons.share_rounded,
          label: 'Share',
          onTap: () => showSnack(context, 'Share link copied'),
        ),
      ],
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

class _ArtistPortraitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final faceCenter = Offset(size.width * 0.5, size.height * 0.42);
    final faceR = size.height * 0.26;

    final face = Paint()..color = const Color(0xFFF4DDC8);
    canvas.drawOval(
      Rect.fromCenter(
        center: faceCenter,
        width: faceR * 1.5,
        height: faceR * 2,
      ),
      face,
    );

    final hair = Paint()..color = const Color(0xFF1F1B16);
    final hairPath = Path()
      ..moveTo(faceCenter.dx - faceR * 0.85, faceCenter.dy - faceR * 0.3)
      ..quadraticBezierTo(
        faceCenter.dx - faceR * 1.0,
        faceCenter.dy - faceR * 1.4,
        faceCenter.dx,
        faceCenter.dy - faceR * 1.2,
      )
      ..quadraticBezierTo(
        faceCenter.dx + faceR * 1.0,
        faceCenter.dy - faceR * 1.4,
        faceCenter.dx + faceR * 0.85,
        faceCenter.dy - faceR * 0.3,
      )
      ..quadraticBezierTo(
        faceCenter.dx + faceR * 0.6,
        faceCenter.dy - faceR * 0.5,
        faceCenter.dx,
        faceCenter.dy - faceR * 0.45,
      )
      ..quadraticBezierTo(
        faceCenter.dx - faceR * 0.6,
        faceCenter.dy - faceR * 0.5,
        faceCenter.dx - faceR * 0.85,
        faceCenter.dy - faceR * 0.3,
      )
      ..close();
    canvas.drawPath(hairPath, hair);

    final lips = Paint()..color = const Color(0xFFC23B5C);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(faceCenter.dx, faceCenter.dy + faceR * 0.5),
        width: faceR * 0.5,
        height: faceR * 0.18,
      ),
      lips,
    );

    final eye = Paint()..color = const Color(0xFF2A2520);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(faceCenter.dx - faceR * 0.3, faceCenter.dy),
        width: faceR * 0.18,
        height: faceR * 0.05,
      ),
      eye,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(faceCenter.dx + faceR * 0.3, faceCenter.dy),
        width: faceR * 0.18,
        height: faceR * 0.05,
      ),
      eye,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
