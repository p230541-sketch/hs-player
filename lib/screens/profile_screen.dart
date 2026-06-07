import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../theme.dart';
import '../controller.dart';
import '../services/supabase_service.dart';
import '../widgets/feedback.dart';

/// HS Player — Profile screen
///
/// A fully functional account screen: shows the user's avatar/name/email,
/// listening stats, and lets them edit their display name, change their
/// password, and log out.
class ProfileScreen extends StatefulWidget {
  final VoidCallback onLogout;
  const ProfileScreen({super.key, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late String _username;
  String _email = '';
  String? _avatarUrl;
  bool _saving = false;
  bool _uploadingAvatar = false;

  @override
  void initState() {
    super.initState();
    final user = SupabaseService.currentUser;
    _email = user?.email ?? 'Offline mode';
    _username = user?.userMetadata?['username'] as String? ??
        user?.userMetadata?['full_name'] as String? ??
        (_email.contains('@') ? _email.split('@')[0] : 'User');
    _avatarUrl = user?.userMetadata?['avatar_url'] as String?;
  }

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final initial = _username.isNotEmpty ? _username[0].toUpperCase() : 'U';
    final loggedIn = SupabaseService.isLoggedIn;

    return Scaffold(
      backgroundColor: AppColors.getBackground(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Profile',
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontWeight: FontWeight.w800,
            fontSize: 17,
          ),
        ),
        iconTheme: IconThemeData(color: AppColors.getTextPrimary(context)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // ── Avatar + name header ──────────────────────────────────────────
          Center(
            child: Column(
              children: [
                GestureDetector(
                  onTap: (loggedIn && !_uploadingAvatar) ? _pickAvatar : null,
                  child: Stack(
                    children: [
                      Container(
                        width: 96,
                        height: 96,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryDeep],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.4),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _uploadingAvatar
                            ? const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : (_avatarUrl != null && _avatarUrl!.isNotEmpty)
                                ? Image.network(
                                    _avatarUrl!,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) =>
                                        _initialAvatar(initial),
                                  )
                                : _initialAvatar(initial),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                                color: AppColors.getBackground(context),
                                width: 2),
                          ),
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Colors.white, size: 14),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _username,
                  style: TextStyle(
                    color: AppColors.getTextPrimary(context),
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _email,
                  style: TextStyle(
                    color: AppColors.getTextMuted(context),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),

          // ── Listening stats ───────────────────────────────────────────────
          Text(
            'Your library',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(context, Icons.favorite_rounded, c.likedTracks.length,
                  'Liked'),
              const SizedBox(width: 12),
              _statCard(
                  context, Icons.album_rounded, c.userAlbums.length, 'Albums'),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _statCard(context, Icons.download_done_rounded,
                  c.downloadedTracks.length, 'Downloads'),
              const SizedBox(width: 12),
              _statCard(context, Icons.person_rounded,
                  c.followedArtistNames.length, 'Following'),
            ],
          ),
          const SizedBox(height: 28),

          // ── Account actions ───────────────────────────────────────────────
          Text(
            'Account',
            style: TextStyle(
              color: AppColors.getTextPrimary(context),
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          _actionTile(
            context,
            icon: Icons.edit_rounded,
            label: 'Edit display name',
            enabled: loggedIn && !_saving,
            onTap: _editName,
          ),
          _actionTile(
            context,
            icon: Icons.lock_reset_rounded,
            label: 'Change password',
            enabled: loggedIn && !_saving,
            onTap: _changePassword,
          ),
          _actionTile(
            context,
            icon: Icons.logout_rounded,
            label: 'Log out',
            destructive: true,
            enabled: true,
            onTap: _logout,
          ),
        ],
      ),
    );
  }

  Widget _initialAvatar(String initial) {
    return Center(
      child: Text(
        initial,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 40,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Future<void> _pickAvatar() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return;
    final path = result.files.first.path;
    if (path == null) return;

    setState(() => _uploadingAvatar = true);
    final url = await SupabaseService.uploadAvatar(path);
    if (!mounted) return;
    setState(() {
      _uploadingAvatar = false;
      if (url != null) _avatarUrl = url;
    });
    showSnack(context, url != null ? 'Photo updated' : 'Upload failed',
        icon: url != null
            ? Icons.check_circle_rounded
            : Icons.error_outline_rounded);
  }

  Widget _statCard(
      BuildContext context, IconData icon, int value, String label) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: BoxDecoration(
          color: AppColors.getSurface(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: AppColors.getDivider(context).withValues(alpha: 0.4)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 26),
            const SizedBox(height: 8),
            Text(
              '$value',
              style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: AppColors.getTextMuted(context),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool enabled,
    required VoidCallback onTap,
    bool destructive = false,
  }) {
    final color = destructive
        ? const Color(0xFFE5484D)
        : AppColors.getTextPrimary(context);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (!destructive)
                Icon(Icons.chevron_right_rounded,
                    color: AppColors.getTextMuted(context), size: 20),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editName() async {
    final ctrl = TextEditingController(text: _username);
    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Edit display name',
            style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: TextStyle(color: AppColors.getTextPrimary(context)),
          decoration: InputDecoration(
            labelText: 'Display name',
            labelStyle: TextStyle(color: AppColors.getTextMuted(context)),
            filled: true,
            fillColor: AppColors.getSurfaceAlt(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel',
                style: TextStyle(color: AppColors.getTextMuted(context))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, ctrl.text.trim()),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Save', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty || newName == _username) return;

    setState(() => _saving = true);
    final ok = await SupabaseService.updateProfile(username: newName);
    if (!mounted) return;
    setState(() {
      _saving = false;
      if (ok) _username = newName;
    });
    showSnack(context, ok ? 'Name updated' : 'Could not update name',
        icon: ok ? Icons.check_circle_rounded : Icons.error_outline_rounded);
  }

  Future<void> _changePassword() async {
    final ctrl = TextEditingController();
    final newPass = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.getSurface(context),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Change password',
            style: TextStyle(
                color: AppColors.getTextPrimary(context),
                fontWeight: FontWeight.w800)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          obscureText: true,
          style: TextStyle(color: AppColors.getTextPrimary(context)),
          decoration: InputDecoration(
            labelText: 'New password (min 6 chars)',
            labelStyle: TextStyle(color: AppColors.getTextMuted(context)),
            filled: true,
            fillColor: AppColors.getSurfaceAlt(context),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text('Cancel',
                style: TextStyle(color: AppColors.getTextMuted(context))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, ctrl.text),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Update', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (newPass == null || newPass.length < 6) {
      if (newPass != null && mounted) {
        showSnack(context, 'Password must be at least 6 characters');
      }
      return;
    }

    setState(() => _saving = true);
    bool ok = true;
    try {
      await SupabaseService.updatePassword(newPass);
    } catch (_) {
      ok = false;
    }
    if (!mounted) return;
    setState(() => _saving = false);
    showSnack(context, ok ? 'Password updated' : 'Could not update password',
        icon: ok ? Icons.check_circle_rounded : Icons.error_outline_rounded);
  }

  Future<void> _logout() async {
    final ok = await showConfirmDialog(
      context,
      title: 'Log out?',
      message: 'You can sign in again anytime.',
      confirmLabel: 'Log out',
      destructive: true,
    );
    if (ok && mounted) {
      Navigator.of(context).pop(); // close profile screen
      widget.onLogout();
    }
  }
}
