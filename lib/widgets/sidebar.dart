import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../screens/liked_songs_screen.dart';
import '../screens/profile_screen.dart';
import '../services/supabase_service.dart';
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
      backgroundColor: AppColors.getSidebar(context),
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
            _brand(context),
            const SizedBox(height: 24),
            _profile(context),
            const SizedBox(height: 24),
            const _SectionTitle('ACCOUNT'),
            _DrawerItem(
              icon: Icons.workspace_premium_rounded,
              label: 'Upgrade to Premium',
              onTap: () {
                Navigator.of(context).pop();
                showSnack(context, 'Premium upgrade coming soon',
                    icon: Icons.workspace_premium_rounded);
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
                    builder: (ctx) => AppScope(
                      controller: controller,
                      child: const LikedSongsScreen(),
                    ),
                  ),
                );
              },
            ),
            // Spacer pushes logout to the bottom
            const Spacer(),
            Divider(color: AppColors.getDivider(context), height: 1),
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

  // ── Brand logo ──────────────────────────────────────────────────────────────

  Widget _brand(BuildContext context) {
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
            child: const Icon(Icons.music_note_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            'HS Player',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: -0.3,
            ),
          ),
        ],
      ),
    );
  }

  // ── Profile card — reads from Supabase session ──────────────────────────────

  Widget _profile(BuildContext context) {
    // Pull real user data from Supabase session
    final user = SupabaseService.currentUser;
    final email = user?.email ?? 'Offline mode';
    final username = user?.userMetadata?['username'] as String? ??
        user?.userMetadata?['full_name'] as String? ??
        (email.contains('@') ? email.split('@')[0] : 'User');
    final initial = username.isNotEmpty ? username[0].toUpperCase() : 'U';
    final avatarUrl = user?.userMetadata?['avatar_url'] as String?;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          final controller = AppScope.of(context, listen: false);
          Navigator.of(context).pop(); // close the drawer
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (ctx) => AppScope(
                controller: controller,
                child: ProfileScreen(onLogout: onLogout),
              ),
            ),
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
          border:
              Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            // Avatar circle with user initial
            Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDeep],
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: (avatarUrl != null && avatarUrl.isNotEmpty)
                  ? Image.network(
                      avatarUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _avatarInitial(initial),
                    )
                  : _avatarInitial(initial),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    username,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.getTextPrimary(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    email,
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
          ],
        ),
        ),
      ),
    );
  }

  Widget _avatarInitial(String initial) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ── Settings sheet ──────────────────────────────────────────────────────────

  void _openSettings(BuildContext context) {
    showActionSheet(
      context,
      title: 'Settings',
      actions: [
        SheetAction(
          icon: Icons.dark_mode_rounded,
          label: 'Theme: Dark',
          onTap: () => _showThemeDialog(context),
        ),
        SheetAction(
          icon: Icons.high_quality_rounded,
          label: 'Audio quality: High',
          onTap: () => _showAudioQualityDialog(context),
        ),
        SheetAction(
          icon: Icons.info_rounded,
          label: 'About HS Player',
          onTap: () => _showAboutDialog(context),
        ),
      ],
    );
  }

  void _showThemeDialog(BuildContext context) {
    final controller = AppScope.of(context, listen: false);
    final currentMode = controller.themeMode;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Theme',
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _themeOption(context, 'Dark', Icons.dark_mode_rounded, ThemeMode.dark, currentMode),
            const SizedBox(height: 8),
            _themeOption(context, 'Light', Icons.light_mode_rounded, ThemeMode.light, currentMode),
            const SizedBox(height: 8),
            _themeOption(context, 'System', Icons.brightness_auto_rounded, ThemeMode.system, currentMode),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _themeOption(BuildContext context, String label, IconData icon, ThemeMode mode, ThemeMode currentMode) {
    final isSelected = mode == currentMode;
    return InkWell(
      onTap: () {
        final controller = AppScope.of(context, listen: false);
        controller.setThemeMode(mode);
        Navigator.pop(context);
        showSnack(
          context,
          'Theme changed to $label',
          icon: icon,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.surfaceAlt,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.divider.withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppColors.primary : AppColors.getTextSecondary(context),
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? AppColors.primary : AppColors.getTextPrimary(context),
                  fontSize: 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  void _showAudioQualityDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Text(
          'Audio Quality',
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontWeight: FontWeight.w800,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _qualityOption(context, 'High', '320 kbps', true),
            const SizedBox(height: 8),
            _qualityOption(context, 'Normal', '160 kbps', false),
            const SizedBox(height: 8),
            _qualityOption(context, 'Low', '96 kbps', false),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qualityOption(BuildContext context, String label, String bitrate, bool isSelected) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        showSnack(
          context,
          isSelected ? 'Already streaming at $label quality' : '$label quality coming soon!',
          icon: Icons.high_quality_rounded,
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary.withValues(alpha: 0.15) : AppColors.getSurfaceAlt(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.getDivider(context).withValues(alpha: 0.3),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: isSelected ? AppColors.primary : AppColors.getTextPrimary(context),
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    bitrate,
                    style: TextStyle(
                      color: isSelected ? AppColors.primary.withValues(alpha: 0.7) : AppColors.getTextMuted(context),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppColors.primary, AppColors.primaryDeep],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.music_note_rounded,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'HS Player',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Version 1.0.0',
              style: TextStyle(
                color: AppColors.getTextSecondary(context),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'A modern music streaming app built with Flutter.',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: AppColors.getDivider(context)),
            const SizedBox(height: 16),
            _aboutRow(Icons.music_note_rounded, 'Music powered by Jamendo', context),
            const SizedBox(height: 12),
            _aboutRow(Icons.cloud_rounded, 'Cloud sync with Supabase', context),
            const SizedBox(height: 12),
            _aboutRow(Icons.code_rounded, 'Built with Flutter', context),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Close',
              style: TextStyle(color: AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(IconData icon, String text, BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 18,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: AppColors.getTextSecondary(context),
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }
}

// ── Reusable widgets ──────────────────────────────────────────────────────────

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 6, 22, 8),
      child: Text(
        text,
        style: TextStyle(
          color: AppColors.getTextMuted(context),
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
            Icon(icon, color: AppColors.getTextSecondary(context), size: 19),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                color: AppColors.getTextSecondary(context),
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
