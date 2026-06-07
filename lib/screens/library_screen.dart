import 'package:flutter/material.dart';

import '../theme.dart';
import '../data.dart';
import '../models.dart';
import '../controller.dart';
import '../widgets/cover_art.dart';
import '../widgets/track_artwork.dart';
import '../widgets/feedback.dart';
import 'album_screen.dart';
import 'liked_songs_screen.dart';
import 'artist_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  int _filter = 0;
  static const _filters = ['Albums', 'Liked Songs', 'Downloads'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(0, 4, 0, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _filterChips(),
          const SizedBox(height: 16),
          if (_filter == 0) // Albums
            _albumsSection()
          else if (_filter == 1) // Liked Songs
            _likedSongsSection()
          else // Downloads
            _downloadsSection(),
        ],
      ),
    );
  }

  Widget _filterChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _filters.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final selected = _filter == i;
          return GestureDetector(
            onTap: () {
              setState(() => _filter = i);
              showSnack(context, 'Showing ${_filters[i]}');
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                gradient: selected
                    ? const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryDeep],
                      )
                    : null,
                color: selected ? null : AppColors.getSurfaceAlt(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: selected
                      ? Colors.transparent
                      : AppColors.getDivider(context).withValues(alpha: 0.6),
                ),
              ),
              child: Text(
                _filters[i],
                style: TextStyle(
                  color: selected ? Colors.white : AppColors.getTextSecondary(context),
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _albumsSection() {
    final ctrl = AppScope.of(context);
    final albums = ctrl.userAlbums;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Your Albums',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              GestureDetector(
                onTap: () => _showCreateAlbumDialog(),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDeep],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.add_rounded, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        'New Album',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (albums.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Icon(
                      Icons.album_outlined,
                      size: 64,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No albums yet',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Create your first album to organize your music',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...albums.map((album) => _albumTile(album)),
        ],
      ),
    );
  }
  
  Widget _albumTile(Album album) {
    final ctrl = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (newContext) => AppScope(
                  controller: ctrl,
                  child: AlbumScreen(album: album),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.divider.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                // Album cover
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: album.coverColors),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.album_rounded,
                    color: Colors.white70,
                    size: 32,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Album info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        album.name,
                        style: TextStyle(
                          color: AppColors.getTextPrimary(context),
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      if (album.description != null)
                        Text(
                          album.description!,
                          style: TextStyle(
                            color: AppColors.getTextMuted(context),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            album.isPublic ? Icons.public : Icons.lock_outline,
                            size: 12,
                            color: AppColors.getTextMuted(context),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${album.tracks.length} tracks',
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
                
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  void _showCreateAlbumDialog() {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    bool isPublic = false;
    
    // Get the controller before showing dialog
    final appController = AppScope.of(context, listen: false);
    
    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: AppColors.getSurface(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Create Album',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                style: TextStyle(color: AppColors.getTextPrimary(context)),
                decoration: InputDecoration(
                  labelText: 'Album Name',
                  labelStyle: TextStyle(color: AppColors.getTextMuted(context)),
                  filled: true,
                  fillColor: AppColors.getSurfaceAlt(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                style: TextStyle(color: AppColors.getTextPrimary(context)),
                decoration: InputDecoration(
                  labelText: 'Description (optional)',
                  labelStyle: TextStyle(color: AppColors.getTextMuted(context)),
                  filled: true,
                  fillColor: AppColors.getSurfaceAlt(context),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Checkbox(
                    value: isPublic,
                    onChanged: (value) {
                      setDialogState(() => isPublic = value ?? false);
                    },
                    activeColor: AppColors.primary,
                  ),
                  const Text(
                    'Make public',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppColors.getTextMuted(context)),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                debugPrint('🔥 CREATE BUTTON CLICKED!');
                
                if (nameCtrl.text.trim().isEmpty) {
                  debugPrint('❌ Empty name field');
                  showSnack(dialogContext, 'Please enter album name');
                  return;
                }
                
                debugPrint('✅ Name field has value: ${nameCtrl.text.trim()}');
                
                try {
                  debugPrint('🚀 Starting album creation...');
                  final success = await appController.createAlbum(
                    name: nameCtrl.text.trim(),
                    description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                    isPublic: isPublic,
                  );
                  
                  debugPrint('📊 Album creation result: $success');
                  debugPrint('📋 Current albums count: ${appController.userAlbums.length}');
                  
                        // ignore: use_build_context_synchronously
                  Navigator.pop(dialogContext);
                  
                  // Always show success message for testing
                  showSnack(
                        // ignore: use_build_context_synchronously
                    context,
                    success 
                      ? 'Album "${nameCtrl.text.trim()}" created successfully!' 
                      : 'Album creation failed, but trying anyway...',
                    icon: success ? Icons.check_circle_rounded : Icons.info_rounded,
                  );
                  
                } catch (e) {
                  debugPrint('💥 ERROR in create album: $e');
                        // ignore: use_build_context_synchronously
                  Navigator.pop(dialogContext);
                  showSnack(
                        // ignore: use_build_context_synchronously
                    context,
                    'Button clicked but error occurred: $e',
                    icon: Icons.error_outline_rounded,
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Create',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  // ignore: unused_element
  Widget _artistsSection() {
    final ctrl = AppScope.of(context);
    final followedArtists = ctrl.followedArtists;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Followed Artists',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 16),
          
          if (followedArtists.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Icon(
                      Icons.person_add_outlined,
                      size: 64,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No followed artists yet',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Follow artists to see them here',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ...followedArtists.map((artist) => _artistTile(artist, ctrl)),
        ],
      ),
    );
  }
  
  Widget _artistTile(Artist artist, AppController ctrl) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            ctrl.selectArtist(artist.name);
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AppScope(
                  controller: ctrl,
                  child: ArtistScreen(onBack: () => Navigator.pop(context)),
                ),
              ),
            );
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceAlt.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.divider.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                // Artist avatar
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: artist.coverColors),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white70,
                    size: 32,
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Artist info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              artist.name,
                              style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (artist.verified)
                            const Icon(
                              Icons.verified_rounded,
                              color: AppColors.primary,
                              size: 16,
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${artist.monthlyListeners} monthly listeners',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${artist.popularTracks.length} popular tracks',
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Follow button
                GestureDetector(
                  onTap: () {
                    ctrl.toggleFollow(artist.name);
                    showSnack(
                      context,
                      ctrl.isFollowing(artist.name) 
                        ? 'Following ${artist.name}' 
                        : 'Unfollowed ${artist.name}',
                      icon: Icons.person_rounded,
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: ctrl.isFollowing(artist.name) 
                        ? AppColors.primary.withValues(alpha: 0.2)
                        : AppColors.surfaceAlt,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: ctrl.isFollowing(artist.name)
                          ? AppColors.primary
                          : AppColors.divider,
                      ),
                    ),
                    child: Text(
                      ctrl.isFollowing(artist.name) ? 'Following' : 'Follow',
                      style: TextStyle(
                        color: ctrl.isFollowing(artist.name)
                          ? AppColors.primary
                          : AppColors.textSecondary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 8),
                
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
  
  Widget _downloadsSection() {
    final ctrl = AppScope.of(context);
    final downloads = ctrl.downloadedTracks;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Downloaded',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Available offline — no internet needed',
            style: TextStyle(
              color: AppColors.getTextMuted(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          if (downloads.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Icon(
                      Icons.download_done_rounded,
                      size: 64,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No downloads yet',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap the ⋯ menu on any track and choose\n"Download for offline"',
                      style: TextStyle(color: AppColors.textMuted, fontSize: 13),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: downloads.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, i) {
                final track = downloads[i];
                return Container(
                  decoration: BoxDecoration(
                    color: AppColors.getSurface(context),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    onTap: () => ctrl.playTrack(track),
                    leading: TrackArtwork(
                      thumbnailUrl: track.thumbnailUrl,
                      colors: track.coverColors,
                      size: 48,
                      radius: 8,
                      icon: Icons.music_note_rounded,
                      seed: track.title.hashCode,
                    ),
                    title: Text(
                      track.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    subtitle: Text(
                      track.artist,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 12,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppColors.textMuted),
                      onPressed: () async {
                        await ctrl.removeDownload(
                            ctrl.sourceUrlForLocalTrack(track));
                        if (context.mounted) {
                          showSnack(context, 'Removed "${track.title}"');
                        }
                      },
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _likedSongsSection() {
    final ctrl = AppScope.of(context);
    
    // Get liked tracks from controller
    final likedTracks = ctrl.likedTracks;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Liked Songs',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
              if (likedTracks.isNotEmpty)
                GestureDetector(
                  onTap: () {
                    final controller = AppScope.of(context, listen: false);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AppScope(
                          controller: controller,
                          child: const LikedSongsScreen(),
                        ),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE91E63), Color(0xFFAD1457)],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.favorite_rounded, color: Colors.white, size: 16),
                        SizedBox(width: 4),
                        Text(
                          'View All',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (likedTracks.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(48),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_border_rounded,
                      size: 64,
                      color: AppColors.textMuted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No liked songs yet',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Songs you like will appear here',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            )
          else ...[
            // Liked songs header card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFE91E63), Color(0xFFAD1457)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFE91E63).withValues(alpha: 0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Liked Songs',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${likedTracks.length} songs',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      ctrl.playList(likedTracks);
                      showSnack(
                        context,
                        'Playing ${likedTracks.length} liked songs',
                        icon: Icons.play_arrow_rounded,
                      );
                    },
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: const Icon(
                        Icons.play_arrow_rounded,
                        color: Color(0xFFE91E63),
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            
            // Show first few liked songs
            ...likedTracks.take(5).map((track) => _likedSongTile(track, ctrl)),
            
            if (likedTracks.length > 5)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      final controller = AppScope.of(context, listen: false);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AppScope(
                            controller: controller,
                            child: const LikedSongsScreen(),
                          ),
                        ),
                      );
                    },
                    child: Text(
                      'View all ${likedTracks.length} liked songs',
                      style: const TextStyle(
                        color: AppColors.primarySoft,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }
  
  Widget _likedSongTile(Track track, AppController ctrl) {
    final isCurrent = ctrl.currentTrack.title == track.title;
    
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
              color: isCurrent 
                ? AppColors.primary.withValues(alpha: 0.12)
                : AppColors.surfaceAlt.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isCurrent
                  ? AppColors.primary.withValues(alpha: 0.3)
                  : AppColors.divider.withValues(alpha: 0.3),
              ),
            ),
            child: Row(
              children: [
                CoverArt(
                  colors: track.coverColors,
                  size: 40,
                  radius: 6,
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
                          color: isCurrent ? AppColors.primarySoft : AppColors.textPrimary,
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
                Text(
                  track.duration,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.favorite,
                  color: Color(0xFFE91E63),
                  size: 16,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _featuredPlaylist() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.25),
            AppColors.primaryDeep.withValues(alpha: 0.15),
            AppColors.surfaceAlt,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const CoverArt(
                colors: [Color(0xFF5EEAD4), Color(0xFF0F766E)],
                size: 96,
                radius: 14,
                icon: Icons.queue_music_rounded,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'PUBLIC PLAYLIST',
                        style: TextStyle(
                          color: AppColors.primarySoft,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Midnight Melancholy',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.5,
                        height: 1.1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Alex Rivera',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      '42 songs • 2 hr 15 min',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    AppScope.of(context, listen: false)
                        .playList(playlistTracks);
                    showSnack(
                      context,
                      'Playing Midnight Melancholy',
                      icon: Icons.play_arrow_rounded,
                    );
                  },
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primarySoft, AppColors.primary],
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 14,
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
                          size: 22,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Play',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              _shuffleButton(),
              const SizedBox(width: 8),
              _moreButton(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _shuffleButton() {
    final c = AppScope.of(context);
    return GestureDetector(
      onTap: () {
        c.toggleShuffle();
        if (c.shuffle) {
          final shuffled = List<Track>.from(playlistTracks)..shuffle();
          c.playList(shuffled);
          showSnack(
            context,
            'Shuffle on',
            icon: Icons.shuffle_rounded,
          );
        } else {
          showSnack(context, 'Shuffle off');
        }
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: c.shuffle
              ? AppColors.primary.withValues(alpha: 0.25)
              : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: c.shuffle
                ? AppColors.primary
                : AppColors.divider,
          ),
        ),
        child: Icon(
          Icons.shuffle_rounded,
          color: c.shuffle ? AppColors.primary : AppColors.textSecondary,
          size: 18,
        ),
      ),
    );
  }

  Widget _moreButton() {
    return GestureDetector(
      onTap: () => showActionSheet(
        context,
        title: 'Midnight Melancholy',
        actions: [
          SheetAction(
            icon: Icons.add_rounded,
            label: 'Add to queue',
            onTap: () => showSnack(context, 'Added 42 songs to queue'),
          ),
          SheetAction(
            icon: Icons.download_rounded,
            label: 'Download',
            onTap: () => showSnack(context, 'Download started'),
          ),
          SheetAction(
            icon: Icons.share_rounded,
            label: 'Share playlist',
            onTap: () => showSnack(context, 'Share link copied'),
          ),
          SheetAction(
            icon: Icons.edit_rounded,
            label: 'Edit playlist',
            onTap: () => showSnack(context, 'Edit mode coming soon'),
          ),
        ],
      ),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider),
        ),
        child: const Icon(
          Icons.more_horiz_rounded,
          color: AppColors.textSecondary,
          size: 18,
        ),
      ),
    );
  }

  // ignore: unused_element
  Widget _trackList() {
    final c = AppScope.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(4, 0, 4, 12),
            child: Text(
              'Tracks',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
          ),
          ...playlistTracks.asMap().entries.map((entry) {
            final i = entry.key;
            final t = entry.value;
            final isCurrent = c.currentTrack.title == t.title;
            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                c.playList(playlistTracks, startAt: i);
                showSnack(
                  context,
                  'Playing ${t.title}',
                  icon: Icons.play_arrow_rounded,
                );
              },
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppColors.primary.withValues(alpha: 0.12)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  border: isCurrent
                      ? Border.all(
                          color: AppColors.primary.withValues(alpha: 0.3),
                        )
                      : null,
                ),
                child: Row(
                  children: [
                    CoverArt(
                      colors: t.coverColors,
                      size: 48,
                      radius: 8,
                      seed: i + 30,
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
                          Text(
                            t.artist,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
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
                    const SizedBox(width: 4),
                    GestureDetector(
                      onTap: () => _showTrackSheet(t),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.more_vert_rounded,
                          color: AppColors.textMuted,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  void _showTrackSheet(Track t) {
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
          onTap: () => showSnack(context, '${t.title} added to queue'),
        ),
        SheetAction(
          icon: Icons.library_add_rounded,
          label: 'Add to album',
          onTap: () => _showAddToAlbumDialog(context, c, t),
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
