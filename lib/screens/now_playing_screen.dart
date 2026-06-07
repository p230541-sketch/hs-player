import 'package:flutter/material.dart';
import '../theme.dart';

import '../controller.dart';
import '../services/lyrics_service.dart';
import '../widgets/track_artwork.dart';
import '../widgets/feedback.dart';
import 'queue_screen.dart';

class NowPlayingScreen extends StatelessWidget {
  final VoidCallback onClose;

  const NowPlayingScreen({super.key, required this.onClose});

  String _fmt(double frac, double totalSec) {
    final s = (frac * totalSec).round();
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final track = c.currentTrack;
    const totalSec = 222.0;
    final liked = c.isLiked(track.title);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            track.coverColors.first.withValues(alpha: 0.4),
            AppColors.background,
            AppColors.background,
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            children: [
              _topBar(context),
              const Spacer(),
              TrackArtwork(
                thumbnailUrl: track.thumbnailUrl,
                colors: track.coverColors,
                size: 280,
                radius: 24,
                seed: track.title.hashCode,
              ),
              const Spacer(),
              _trackInfo(context, c, track.title, track.artist, liked),
              const SizedBox(height: 20),
              _slider(context, c, totalSec, track.duration),
              const SizedBox(height: 20),
              _controls(context, c),
              const SizedBox(height: 12),
              _volumeAndSpeed(context, c),
              const SizedBox(height: 8),
              _bottomBar(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Row(
      children: [
        _iconChip(context, Icons.keyboard_arrow_down_rounded, onTap: onClose),
        const Spacer(),
        const Column(
          children: [
            Text(
              'PLAYING FROM PLAYLIST',
              style: TextStyle(
                color: AppColors.textMuted,
                fontSize: 9,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.4,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Daily Mix 1',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const Spacer(),
        _iconChip(
          context,
          Icons.more_horiz_rounded,
          onTap: () => _showSheet(context),
        ),
      ],
    );
  }

  Widget _iconChip(BuildContext context, IconData icon, {required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.getSurfaceAlt(context).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.getDivider(context).withValues(alpha: 0.5)),
        ),
        child: Icon(icon, color: AppColors.getTextPrimary(context), size: 20),
      ),
    );
  }

  Widget _trackInfo(
    BuildContext context,
    AppController c,
    String title,
    String artist,
    bool liked,
  ) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.getTextPrimary(context),
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.getTextMuted(context),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: () {
            c.toggleLike();
            showSnack(
              context,
              liked ? 'Removed from liked' : 'Added to liked',
              icon: liked ? Icons.favorite_outline : Icons.favorite_rounded,
            );
          },
          icon: Icon(
            liked ? Icons.favorite_rounded : Icons.favorite_outline,
            size: 26,
            color: liked ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _slider(
    BuildContext context,
    AppController c,
    double totalSec,
    String duration,
  ) {
    return Column(
      children: [
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            activeTrackColor: AppColors.primary,
            inactiveTrackColor: AppColors.getDivider(context),
            thumbColor: AppColors.primarySoft,
            overlayColor: AppColors.primary.withValues(alpha: 0.2),
          ),
          child: Slider(value: c.progress, onChanged: c.seek),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _fmt(c.progress, totalSec),
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
              Text(
                duration,
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _controls(BuildContext context, AppController c) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          onPressed: () {
            c.toggleShuffle();
            showSnack(context, c.shuffle ? 'Shuffle on' : 'Shuffle off');
          },
          icon: Icon(
            Icons.shuffle_rounded,
            size: 22,
            color: c.shuffle ? AppColors.primary : AppColors.textSecondary,
          ),
        ),
        IconButton(
          onPressed: c.prev,
          icon: const Icon(
            Icons.skip_previous_rounded,
            size: 36,
            color: AppColors.textPrimary,
          ),
        ),
        GestureDetector(
          onTap: c.togglePlay,
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primarySoft, AppColors.primary],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.5),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Icon(
              c.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
        IconButton(
          onPressed: c.next,
          icon: Icon(
            Icons.skip_next_rounded,
            size: 36,
            color: AppColors.getTextPrimary(context),
          ),
        ),
        IconButton(
          onPressed: () {
            c.cycleRepeat();
            showSnack(context, switch (c.repeatMode) {
              RepeatMode.off => 'Repeat off',
              RepeatMode.all => 'Repeat all',
              RepeatMode.one => 'Repeat one',
            });
          },
          icon: Icon(
            c.repeatMode == RepeatMode.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
            size: 22,
            color: c.repeatMode == RepeatMode.off
                ? AppColors.textSecondary
                : AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _volumeAndSpeed(BuildContext context, AppController c) {
    return Row(
      children: [
        const Icon(Icons.volume_down_rounded,
            color: AppColors.textMuted, size: 18),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 12),
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.getDivider(context),
              thumbColor: AppColors.primarySoft,
            ),
            child: Slider(value: c.volume, onChanged: (v) => c.setVolume(v)),
          ),
        ),
        const Icon(Icons.volume_up_rounded,
            color: AppColors.textMuted, size: 18),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: () => _showSpeedSheet(context, c),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.getSurfaceAlt(context).withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: AppColors.getDivider(context).withValues(alpha: 0.5)),
            ),
            child: Text(
              '${_fmtSpeed(c.playbackSpeed)}×',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }

  static String _fmtSpeed(double s) {
    // 1.0 -> "1", 1.25 -> "1.25", 0.5 -> "0.5"
    return s == s.roundToDouble() ? s.toInt().toString() : '$s';
  }

  void _showSpeedSheet(BuildContext context, AppController c) {
    const speeds = <double>[0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
    showActionSheet(
      context,
      title: 'Playback speed',
      actions: [
        for (final s in speeds)
          SheetAction(
            icon: c.playbackSpeed == s
                ? Icons.check_rounded
                : Icons.speed_rounded,
            label: '${_fmtSpeed(s)}×',
            onTap: () {
              c.setSpeed(s);
              showSnack(context, 'Speed: ${_fmtSpeed(s)}×',
                  icon: Icons.speed_rounded);
            },
          ),
      ],
    );
  }

  Widget _bottomBar(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          onPressed: () => showActionSheet(
            context,
            title: 'Connect a device',
            actions: [
              SheetAction(
                icon: Icons.phone_iphone_rounded,
                label: 'This device',
                onTap: () => showSnack(context, 'Playing on this device'),
              ),
              SheetAction(
                icon: Icons.speaker_rounded,
                label: 'Living Room Speaker',
                onTap: () => showSnack(context, 'Playing on Living Room'),
              ),
              SheetAction(
                icon: Icons.tv_rounded,
                label: 'Bedroom TV',
                onTap: () => showSnack(context, 'Playing on Bedroom TV'),
              ),
            ],
          ),
          icon: const Icon(
            Icons.devices_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
        ),
        IconButton(
          onPressed: () => showSnack(
            context,
            'Share link copied',
            icon: Icons.share_rounded,
          ),
          icon: const Icon(
            Icons.share_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
        ),
        IconButton(
          onPressed: () {
            // Get controller before navigation
            final controller = AppScope.of(context, listen: false);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (newContext) => AppScope(
                  controller: controller,
                  child: const QueueScreen(),
                ),
              ),
            );
          },
          icon: const Icon(
            Icons.queue_music_rounded,
            color: AppColors.textMuted,
            size: 18,
          ),
        ),
      ],
    );
  }

  void _showSheet(BuildContext context) {
    final c = AppScope.of(context, listen: false);
    final liked = c.isLiked(c.currentTrack.title);
    showActionSheet(
      context,
      title: c.currentTrack.title,
      actions: [
        SheetAction(
          icon: liked ? Icons.favorite_rounded : Icons.favorite_outline,
          label: liked ? 'Remove from liked' : 'Add to liked',
          onTap: () {
            c.toggleLike();
            showSnack(context, liked ? 'Removed from liked' : 'Added to liked');
          },
        ),
        SheetAction(
          icon: Icons.lyrics_rounded,
          label: 'Lyrics',
          onTap: () => _showLyrics(context, c.currentTrack.artist, c.currentTrack.title),
        ),
        SheetAction(
          icon: Icons.add_rounded,
          label: 'Add to queue',
          onTap: () async {
            await c.addTrackToQueue(c.currentTrack);
            if (!context.mounted) return;
            showSnack(context, 'Added to queue');
          },
        ),
        SheetAction(
          icon: Icons.library_add_rounded,
          label: 'Add to album',
          onTap: () => _showAddToAlbumDialog(context, c),
        ),
        SheetAction(
          icon: c.isDownloaded(c.currentTrack.audioUrl)
              ? Icons.download_done_rounded
              : Icons.download_rounded,
          label: c.isDownloaded(c.currentTrack.audioUrl)
              ? 'Remove download'
              : 'Download for offline',
          onTap: () async {
            final track = c.currentTrack;
            final url = track.audioUrl;
            if (url == null) return;
            if (c.isDownloaded(url)) {
              await c.removeDownload(url);
              if (context.mounted) showSnack(context, 'Download removed');
              return;
            }
            showSnack(context, 'Downloading "${track.title}"…',
                icon: Icons.download_rounded);
            final ok = await c.downloadTrack(track);
            if (context.mounted) {
              showSnack(
                context,
                ok ? 'Available offline' : 'Download failed',
                icon: ok ? Icons.download_done_rounded : Icons.error_outline_rounded,
              );
            }
          },
        ),
        SheetAction(
          icon: Icons.album_rounded,
          label: 'Go to album',
          onTap: () => showSnack(context, 'Opening album'),
        ),
        SheetAction(
          icon: Icons.share_rounded,
          label: 'Share',
          onTap: () => showSnack(context, 'Share link copied'),
        ),
        SheetAction(
          icon: Icons.timer_rounded,
          label: c.sleepTimerActive
              ? 'Sleep timer (${_remainingLabel(c.sleepTimerRemaining)})'
              : 'Sleep timer',
          onTap: () => _showSleepTimerSheet(context, c),
        ),
      ],
    );
  }

  static String _remainingLabel(Duration? d) {
    if (d == null) return '';
    final m = d.inMinutes;
    return m >= 1 ? '$m min left' : '<1 min left';
  }

  void _showSleepTimerSheet(BuildContext context, AppController c) {
    const options = <int>[5, 10, 15, 30, 45, 60];
    showActionSheet(
      context,
      title: 'Sleep timer',
      actions: [
        for (final mins in options)
          SheetAction(
            icon: Icons.bedtime_rounded,
            label: '$mins minutes',
            onTap: () {
              c.setSleepTimer(Duration(minutes: mins));
              showSnack(context, 'Playback will stop in $mins min',
                  icon: Icons.timer_rounded);
            },
          ),
        if (c.sleepTimerActive)
          SheetAction(
            icon: Icons.timer_off_rounded,
            label: 'Turn off timer',
            onTap: () {
              c.cancelSleepTimer();
              showSnack(context, 'Sleep timer cancelled');
            },
          ),
      ],
    );
  }

  void _showLyrics(BuildContext context, String artist, String title) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.95,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.textMuted,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                  child: Column(
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        artist,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(color: AppColors.divider, height: 1),
                Expanded(
                  child: FutureBuilder<String?>(
                    future: LyricsService.fetchLyrics(artist, title),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary),
                        );
                      }
                      final lyrics = snapshot.data;
                      if (lyrics == null) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(32),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.lyrics_outlined,
                                    size: 48,
                                    color: AppColors.textMuted
                                        .withValues(alpha: 0.6)),
                                const SizedBox(height: 16),
                                const Text(
                                  'No lyrics found for this track',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: AppColors.textMuted,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }
                      return ListView(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(24, 20, 24, 40),
                        children: [
                          Text(
                            lyrics,
                            style: const TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              height: 1.7,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddToAlbumDialog(BuildContext context, AppController controller) {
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
                  
                  final currentTrack = controller.currentTrack;
                  final success = await controller.addTrackToAlbum(album.id, currentTrack);
                  
                  if (success) {
                    showSnack(
                      // ignore: use_build_context_synchronously
                      context,
                      'Added "${currentTrack.title}" to "${album.name}"',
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
