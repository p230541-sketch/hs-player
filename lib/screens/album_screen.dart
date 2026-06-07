import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../models.dart';
import '../widgets/track_artwork.dart';
import '../widgets/feedback.dart';

/// Preset cover gradients offered when editing an album.
const List<List<Color>> _coverPalette = [
  [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
  [Color(0xFFEC4899), Color(0xFFA855F7)],
  [Color(0xFF06B6D4), Color(0xFF3B82F6)],
  [Color(0xFF10B981), Color(0xFF059669)],
  [Color(0xFFF59E0B), Color(0xFFEF4444)],
  [Color(0xFF6366F1), Color(0xFF8B5CF6)],
];

class AlbumScreen extends StatelessWidget {
  final Album album;

  const AlbumScreen({super.key, required this.album});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context);
    // Use the live album from the controller so edits reflect immediately.
    final live = ctrl.getAlbum(album.id) ?? album;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.getBgGradient(context)),
        child: CustomScrollView(
          slivers: [
            _buildAppBar(context, ctrl, live),
            _buildAlbumHeader(context, ctrl, live),
            _buildTrackList(context, ctrl, live),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context, AppController ctrl, Album live) {
    return SliverAppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      pinned: true,
      leading: IconButton(
        icon: _chip(context, Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        PopupMenuButton<String>(
          icon: _chip(context, Icons.more_vert_rounded),
          color: AppColors.getSurface(context),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onSelected: (value) {
            switch (value) {
              case 'edit':
                _showEditDialog(context, ctrl, live);
              case 'visibility':
                ctrl.updateAlbum(live.id, isPublic: !live.isPublic);
                showSnack(
                    context,
                    !live.isPublic
                        ? 'Album is now public'
                        : 'Album is now private');
              case 'delete':
                _confirmDelete(context, ctrl, live);
            }
          },
          itemBuilder: (context) => [
            _menuItem('edit', Icons.edit_rounded, 'Edit details', context),
            _menuItem(
                'visibility',
                live.isPublic ? Icons.lock_outline : Icons.public,
                live.isPublic ? 'Make private' : 'Make public',
                context),
            _menuItem('delete', Icons.delete_outline_rounded, 'Delete album',
                context,
                destructive: true),
          ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  PopupMenuItem<String> _menuItem(
      String value, IconData icon, String label, BuildContext context,
      {bool destructive = false}) {
    final color = destructive
        ? const Color(0xFFE5484D)
        : AppColors.getTextPrimary(context);
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.getSurfaceAlt(context),
        borderRadius: BorderRadius.circular(12),
        border:
            Border.all(color: AppColors.getDivider(context).withValues(alpha: 0.6)),
      ),
      child: Icon(icon, color: AppColors.getTextPrimary(context), size: 18),
    );
  }

  Widget _buildAlbumHeader(
      BuildContext context, AppController ctrl, Album live) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: live.coverColors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: live.coverColors.first.withValues(alpha: 0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: const Icon(Icons.album_rounded,
                  size: 80, color: Colors.white70),
            ),
            const SizedBox(height: 24),
            Text(
              live.name,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
              textAlign: TextAlign.center,
            ),
            if (live.description != null && live.description!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                live.description!,
                style: const TextStyle(color: AppColors.textMuted, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(live.isPublic ? Icons.public : Icons.lock_outline,
                    size: 16, color: AppColors.textMuted),
                const SizedBox(width: 6),
                Text('${live.tracks.length} tracks',
                    style: const TextStyle(
                        color: AppColors.textMuted, fontSize: 13)),
              ],
            ),
            if (live.tracks.isNotEmpty) ...[
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _actionButton(
                    context,
                    icon: Icons.play_arrow_rounded,
                    label: 'Play',
                    filled: true,
                    onTap: () => ctrl.playList(live.tracks),
                  ),
                  const SizedBox(width: 12),
                  _actionButton(
                    context,
                    icon: Icons.shuffle_rounded,
                    label: 'Shuffle',
                    filled: false,
                    onTap: () {
                      if (!ctrl.shuffle) ctrl.toggleShuffle();
                      final shuffled = List<Track>.from(live.tracks)..shuffle();
                      ctrl.playList(shuffled);
                    },
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _actionButton(BuildContext context,
      {required IconData icon,
      required String label,
      required bool filled,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
        decoration: BoxDecoration(
          gradient: filled
              ? const LinearGradient(
                  colors: [AppColors.primarySoft, AppColors.primary])
              : null,
          color: filled ? null : AppColors.getSurfaceAlt(context),
          borderRadius: BorderRadius.circular(24),
          border: filled
              ? null
              : Border.all(
                  color:
                      AppColors.getDivider(context).withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                color: filled ? Colors.white : AppColors.getTextPrimary(context),
                size: 20),
            const SizedBox(width: 6),
            Text(label,
                style: TextStyle(
                    color: filled
                        ? Colors.white
                        : AppColors.getTextPrimary(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildTrackList(BuildContext context, AppController ctrl, Album live) {
    if (live.tracks.isEmpty) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.music_note_outlined,
                  size: 64, color: AppColors.textMuted),
              SizedBox(height: 16),
              Text('No tracks yet',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 16)),
              SizedBox(height: 8),
              Text('Add songs from search or library',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 13)),
            ],
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      sliver: SliverReorderableList(
        itemCount: live.tracks.length,
        onReorder: (oldIndex, newIndex) =>
            ctrl.reorderAlbumTracks(live.id, oldIndex, newIndex),
        itemBuilder: (context, index) {
          final track = live.tracks[index];
          return _buildTrackTile(
            context,
            ctrl,
            live,
            track,
            index,
            key: ValueKey('${track.audioUrl ?? track.title}_$index'),
          );
        },
      ),
    );
  }

  Widget _buildTrackTile(BuildContext context, AppController ctrl, Album live,
      Track track, int index,
      {required Key key}) {
    final isPlaying = ctrl.currentTrack.title == track.title && ctrl.isPlaying;

    return Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => ctrl.playTrack(track),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(10),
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
                TrackArtwork(
                  thumbnailUrl: track.thumbnailUrl,
                  colors: track.coverColors,
                  size: 48,
                  radius: 8,
                  icon: Icons.music_note_rounded,
                  seed: track.title.hashCode,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        track.title,
                        style: TextStyle(
                          color: isPlaying
                              ? AppColors.primary
                              : AppColors.getTextPrimary(context),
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
                            color: AppColors.textMuted, fontSize: 12),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline_rounded,
                      color: AppColors.textMuted, size: 20),
                  tooltip: 'Remove from album',
                  onPressed: () async {
                    await ctrl.removeTrackFromAlbum(live.id, index);
                    if (context.mounted) {
                      showSnack(context, 'Removed "${track.title}"');
                    }
                  },
                ),
                ReorderableDragStartListener(
                  index: index,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(Icons.drag_handle_rounded,
                        color: AppColors.textMuted, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Edit / delete ───────────────────────────────────────────────────────────

  void _showEditDialog(BuildContext context, AppController ctrl, Album live) {
    final nameCtrl = TextEditingController(text: live.name);
    final descCtrl = TextEditingController(text: live.description ?? '');
    bool isPublic = live.isPublic;
    List<Color> colors = live.coverColors;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Text('Edit album',
              style: TextStyle(
                  color: AppColors.getTextPrimary(context),
                  fontWeight: FontWeight.w800)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _field(context, nameCtrl, 'Album name'),
                const SizedBox(height: 12),
                _field(context, descCtrl, 'Description (optional)',
                    maxLines: 2),
                const SizedBox(height: 16),
                Text('Cover',
                    style: TextStyle(
                        color: AppColors.getTextMuted(context), fontSize: 12)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final pair in _coverPalette)
                      GestureDetector(
                        onTap: () => setDialogState(() => colors = pair),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(colors: pair),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: colors.first == pair.first
                                  ? AppColors.primary
                                  : Colors.transparent,
                              width: 2.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Checkbox(
                      value: isPublic,
                      activeColor: AppColors.primary,
                      onChanged: (v) =>
                          setDialogState(() => isPublic = v ?? false),
                    ),
                    const Text('Make public',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text('Cancel',
                  style: TextStyle(color: AppColors.getTextMuted(context))),
            ),
            ElevatedButton(
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () async {
                final name = nameCtrl.text.trim();
                if (name.isEmpty) {
                  showSnack(dialogContext, 'Album name cannot be empty');
                  return;
                }
                Navigator.pop(dialogContext);
                await ctrl.updateAlbum(
                  live.id,
                  name: name,
                  description: descCtrl.text.trim(),
                  isPublic: isPublic,
                  coverColors: colors,
                );
                if (context.mounted) showSnack(context, 'Album updated');
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(BuildContext context, TextEditingController controller,
      String label,
      {int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: AppColors.getTextPrimary(context)),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: AppColors.getTextMuted(context)),
        filled: true,
        fillColor: AppColors.getSurfaceAlt(context),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, AppController ctrl, Album live) async {
    final ok = await showConfirmDialog(
      context,
      title: 'Delete album?',
      message: '"${live.name}" will be permanently removed.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (ok && context.mounted) {
      await ctrl.deleteAlbum(live.id);
      if (context.mounted) {
        Navigator.pop(context);
        showSnack(context, 'Album deleted');
      }
    }
  }
}
