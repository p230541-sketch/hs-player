import 'package:flutter/material.dart';
import '../theme.dart';
import '../data.dart';
import '../controller.dart';
import '../screens/liked_songs_screen.dart';
import 'feedback.dart';

class AppDrawerPanel extends StatelessWidget {
  final VoidCallback onOpenArtist;
  final VoidCallback onLogout;
  const AppDrawerPanel({
    super.key,
    required this.onOpenArtist,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.sidebar,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            _brand(),
            const SizedBox(height: 24),
            _profile(context),
            const SizedBox(height: 24),
            const _SectionTitle('ACCOUNT'),
            _DrawerItem(
              icon: Icons.person_rounded,
              label: 'Artist Profile',
              onTap: () {
                Navigator.of(context).pop();
                _showArtistsList(context);
              },
            ),
            _DrawerItem(
              icon: Icons.workspace_premium_rounded,
              label: 'Upgrade to Premium',
              onTap: () {
                Navigator.of(context).pop();
                showSnack(
                  context,
                  'Premium upgrade coming soon',
                  icon: Icons.workspace_premium_rounded,
                );
              },
            ),
            _DrawerItem(
              icon: Icons.settings_rounded,
              label: 'Settings',
              onTap: () {
                Navigator.of(context).pop();
                _openSettings(context);
              },
            ),
            const SizedBox(height: 16),
            const _SectionTitle('YOUR MUSIC'),
            _DrawerItem(
              icon: Icons.favorite_rounded,
              label: 'Liked Songs',
              onTap: () {
                Navigator.of(context).pop();
                final controller = AppScope.of(context, listen: false);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AppScope(
                      controller: controller,
                      child: LikedSongsScreen(),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 16),
            const _SectionTitle('PLAYLISTS'),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: sidebarPlaylists
                    .map(
                      (p) => _DrawerItem(
                        icon: Icons.queue_music_rounded,
                        label: p,
                        onTap: () {
                          Navigator.of(context).pop();
                          AppScope.of(context).playList(playlistTracks);
                          showSnack(
                            context,
                            'Playing $p',
                            icon: Icons.play_arrow_rounded,
                          );
                        },
                      ),
                    )
                    .toList(),
              ),
            ),
            const Divider(color: AppColors.divider, height: 1),
            _DrawerItem(
              icon: Icons.logout_rounded,
              label: 'Log out',
              onTap: () async {
                final ok = await showConfirmDialog(
                  context,
                  title: 'Log out?',
                  message: 'You can sign in again anytime.',
                  confirmLabel: 'Log out',
                  destructive: true,
                );
                if (ok && context.mounted) {
                  Navigator.of(context).pop();
                  onLogout();
                }
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Widget _brand() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDeep],
              ),
              borderRadius: BorderRadius.circular(10),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.music_note_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            'VibeStream',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _profile(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.of(context).pop();
          showActionSheet(
            context,
            title: 'User Profile',
            actions: [
              SheetAction(
                icon: Icons.person_rounded,
                label: 'Edit Profile',
                onTap: () => showSnack(context, 'Edit profile coming soon'),
              ),
              SheetAction(
                icon: Icons.email_rounded,
                label: 'Email: haseeb@vibestream.com',
                onTap: () => showSnack(context, 'Email verified'),
              ),
              SheetAction(
                icon: Icons.workspace_premium_rounded,
                label: 'Premium Status: Free',
                onTap: () => showSnack(context, 'Upgrade to Premium for more features'),
              ),
              SheetAction(
                icon: Icons.settings_rounded,
                label: 'Account Settings',
                onTap: () => _openSettings(context),
              ),
            ],
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.primary.withValues(alpha: 0.15),
                AppColors.primaryDeep.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [Color(0xFFE8C9A8), Color(0xFFB8895C)],
                  ),
                ),
                child: const Center(
                  child: Text(
                    'H',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Haseeb',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(
                          Icons.workspace_premium_rounded,
                          size: 12,
                          color: AppColors.primarySoft,
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          'Premium Free',
                          style: TextStyle(
                            color: AppColors.primarySoft,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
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
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showArtistsList(BuildContext context) {
    final c = AppScope.of(context, listen: false);
    final followedArtists = c.followedArtists;
    
    if (followedArtists.isEmpty) {
      showSnack(
        context,
        'Follow artists to see them here',
        icon: Icons.person_add_rounded,
      );
      return;
    }
    
    showActionSheet(
      context,
      title: 'Your Artists',
      actions: followedArtists.map((artist) {
        return SheetAction(
          icon: Icons.person_rounded,
          label: artist.name,
          onTap: () {
            c.selectArtist(artist.name);
            onOpenArtist();
          },
        );
      }).toList(),
    );
  }

  // ignore: unused_element
  void _playLikedSongs(BuildContext context) {
    final c = AppScope.of(context, listen: false);
    
    // Get all tracks that are liked
    final allTracks = [
      ...popularTracks,
      ...playlistTracks,
      ...c.searchResults.map((r) => r.toTrack()),
    ];
    
    final likedTracks = allTracks.where((track) => c.isLiked(track.title)).toList();
    
    if (likedTracks.isEmpty) {
      showSnack(
        context,
        'No liked songs yet. Like some songs to see them here!',
        icon: Icons.favorite_border_rounded,
      );
      return;
    }
    
    // Play the liked songs
    c.playList(likedTracks);
    showSnack(
      context,
      'Playing ${likedTracks.length} liked songs',
      icon: Icons.favorite_rounded,
    );
  }

  void _openSettings(BuildContext context) {
    showActionSheet(
      context,
      title: 'Settings',
      actions: [
        SheetAction(
          icon: Icons.dark_mode_rounded,
          label: 'Theme: Dark',
          onTap: () => showSnack(context, 'Dark mode is the only mode'),
        ),
        SheetAction(
          icon: Icons.high_quality_rounded,
          label: 'Audio quality: High',
          onTap: () => showSnack(context, 'Streaming at High quality'),
        ),
        SheetAction(
          icon: Icons.download_rounded,
          label: 'Storage & downloads',
          onTap: () => showSnack(context, '0 MB used for downloads'),
        ),
        SheetAction(
          icon: Icons.privacy_tip_rounded,
          label: 'Privacy',
          onTap: () => showSnack(context, 'Privacy controls coming soon'),
        ),
        SheetAction(
          icon: Icons.info_rounded,
          label: 'About',
          onTap: () => showSnack(context, 'VibeStream demo v1.0.0'),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.textMuted,
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.4,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  const _DrawerItem({required this.icon, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap ?? () => Navigator.of(context).maybePop(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 19),
            const SizedBox(width: 16),
            Text(
              label,
              style: const TextStyle(
                color: AppColors.textSecondary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
