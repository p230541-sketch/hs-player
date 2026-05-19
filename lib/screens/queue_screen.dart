import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../widgets/feedback.dart';

class QueueScreen extends StatelessWidget {
  const QueueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final queue = c.queue;
    final currentIndex = c.currentQueueIndex;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close_rounded, color: AppColors.getTextPrimary(context)),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Queue',
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          if (queue.length > 1)
            TextButton(
              onPressed: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Clear queue?',
                  message: 'This will remove all tracks except the currently playing one.',
                  confirmLabel: 'Clear',
                  destructive: true,
                );
                if (!ok) return;
                if (!context.mounted) return;
                final controller = AppScope.of(context, listen: false);
                await controller.clearQueue();
                if (!context.mounted) return;
                showSnack(context, 'Queue cleared');
              },
              child: const Text(
                'Clear',
                style: TextStyle(
                  color: AppColors.primarySoft,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
      body: queue.isEmpty
          ? _emptyQueue(context)
          : Column(
              children: [
                // Now Playing section
                Container(
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.getSurfaceAlt(context),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          gradient: LinearGradient(
                            colors: queue[currentIndex].coverColors,
                          ),
                        ),
                        child: const Icon(
                          Icons.play_arrow_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'NOW PLAYING',
                              style: TextStyle(
                                color: AppColors.primary,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              queue[currentIndex].title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.getTextPrimary(context),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              queue[currentIndex].artist,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.getTextSecondary(context),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Queue header
                if (queue.length > 1)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: Row(
                      children: [
                        Text(
                          'Next in queue',
                          style: TextStyle(
                            color: AppColors.getTextSecondary(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${queue.length - 1} ${queue.length - 1 == 1 ? 'song' : 'songs'}',
                          style: TextStyle(
                            color: AppColors.getTextMuted(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                
                // Queue list
                Expanded(
                  child: queue.length == 1
                      ? _emptyUpNext(context)
                      : ReorderableListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: queue.length - currentIndex - 1,
                          onReorder: (oldIndex, newIndex) {
                            // Adjust indices to account for current track
                            final actualOldIndex = currentIndex + 1 + oldIndex;
                            final actualNewIndex = currentIndex + 1 + newIndex;
                            final controller = AppScope.of(context, listen: false);
                            controller.reorderQueue(actualOldIndex, actualNewIndex);
                          },
                          itemBuilder: (context, index) {
                            final queueIndex = currentIndex + 1 + index;
                            final track = queue[queueIndex];
                            return _queueItem(
                              context,
                              track,
                              queueIndex,
                              index + 1,
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _emptyQueue(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.getSurfaceAlt(context),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.queue_music_rounded,
              color: AppColors.getTextMuted(context),
              size: 36,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Queue is empty',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add songs to see them here',
            style: TextStyle(
              color: AppColors.getTextSecondary(context),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyUpNext(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.getSurfaceAlt(context),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.playlist_add_rounded,
                color: AppColors.getTextMuted(context),
                size: 28,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Nothing up next',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Add more songs to your queue',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _queueItem(
    BuildContext context,
    track,
    int queueIndex,
    int displayNumber,
  ) {
    return Dismissible(
      key: ValueKey('queue_$queueIndex'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(
          Icons.delete_rounded,
          color: Colors.white,
          size: 24,
        ),
      ),
      onDismissed: (direction) async {
        final controller = AppScope.of(context, listen: false);
        await controller.removeFromQueue(queueIndex);
        if (!context.mounted) return;
        showSnack(
          context,
          'Removed from queue',
          icon: Icons.remove_circle_outline_rounded,
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(12),
        ),
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              const Icon(
                Icons.drag_handle_rounded,
                color: AppColors.textMuted,
                size: 20,
              ),
              const SizedBox(width: 8),
              // Position number
              SizedBox(
                width: 24,
                child: Text(
                  '$displayNumber',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Album art
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(
                    colors: track.coverColors,
                  ),
                ),
                child: track.thumbnailUrl != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: Image.network(
                          track.thumbnailUrl!,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Icon(
                              Icons.music_note_rounded,
                              color: Colors.white,
                              size: 20,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        Icons.music_note_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
              ),
            ],
          ),
          title: Text(
            track.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          subtitle: Text(
            track.artist,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: AppColors.getTextSecondary(context),
              fontSize: 12,
            ),
          ),
          trailing: IconButton(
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
                    icon: Icons.remove_circle_outline_rounded,
                    label: 'Remove from queue',
                    onTap: () async {
                      final controller = AppScope.of(context, listen: false);
                      await controller.removeFromQueue(queueIndex);
                      if (!context.mounted) return;
                      showSnack(context, 'Removed from queue');
                    },
                  ),
                  SheetAction(
                    icon: Icons.favorite_border_rounded,
                    label: 'Like',
                    onTap: () {
                      final controller = AppScope.of(context, listen: false);
                      controller.toggleLike(track.title);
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
        ),
      ),
    );
  }
}
