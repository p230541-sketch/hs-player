import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'theme.dart';
import 'widgets/sidebar.dart';
import 'widgets/bottom_player.dart';
import 'widgets/bottom_nav.dart';
import 'widgets/feedback.dart';
import 'screens/home_screen.dart';
import 'screens/search_screen.dart';
import 'screens/library_screen.dart';
import 'screens/artist_screen.dart';
import 'screens/now_playing_screen.dart';
import 'services/supabase_service.dart';

class AppShell extends StatefulWidget {
  final VoidCallback? onLogout;
  const AppShell({super.key, this.onLogout});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  bool _nowPlaying = false;
  bool _showArtist = false;
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    // Show welcome notification after login
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = SupabaseService.currentUser;
      final name = user?.userMetadata?['username'] as String? ??
          user?.email?.split('@')[0] ??
          'there';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            margin: const EdgeInsets.all(16),
            duration: const Duration(seconds: 3),
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline_rounded,
                    color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Text(
                  'Welcome back, $name! 🎵',
                  style: const TextStyle(color: Colors.white, fontSize: 13),
                ),
              ],
            ),
          ),
        );
      }
    });
  }

  String get _title {
    if (_showArtist) return 'Artist';
    switch (_index) {
      case 1:
        return 'Search';
      case 2:
        return 'Your Library';
      default:
        return 'Home';
    }
  }

  Widget _screen() {
    if (_showArtist) return ArtistScreen(onBack: () => setState(() => _showArtist = false));
    switch (_index) {
      case 1:
        return const SearchScreen();
      case 2:
        return const LibraryScreen();
      default:
        return const HomeScreen();
    }
  }

  void _selectTab(int i) {
    setState(() {
      _index = i;
      _showArtist = false;
    });
  }

  void _openArtist() {
    setState(() => _showArtist = true);
  }
  
  Future<void> _handleLogout() async {
    // Sign out from Supabase if available
    if (SupabaseService.isAvailable) {
      try {
        await SupabaseService.signOut();
      } catch (e) {
        debugPrint('Logout error: $e');
      }
    }
    
    // Call the logout callback
    widget.onLogout?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_nowPlaying) {
      return Scaffold(
        body: SafeArea(
          child: NowPlayingScreen(
            onClose: () => setState(() => _nowPlaying = false),
          ),
        ),
      );
    }

    return Scaffold(
      key: _scaffoldKey,
      extendBody: true,
      backgroundColor: AppColors.getBackground(context),
      drawer: AppDrawerPanel(
        onOpenArtist: _openArtist,
        onLogout: _handleLogout,
      ),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 12),
          child: IconButton(
            icon: _appBarChip(Icons.menu_rounded),
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
          ),
        ),
        leadingWidth: 60,
        title: Text(
          _title,
          style: TextStyle(
            color: AppColors.getTextPrimary(context),
            fontWeight: FontWeight.w800,
            fontSize: 17,
            letterSpacing: -0.3,
          ),
        ),
        actions: [
          if (_showArtist)
            IconButton(
              icon: _appBarChip(Icons.close_rounded),
              onPressed: () => setState(() => _showArtist = false),
            )
          else
            IconButton(
              icon: _appBarChip(Icons.notifications_none_rounded),
              onPressed: () => showSnack(
                context,
                'No new notifications',
                icon: Icons.notifications_none_rounded,
              ),
            ),
          const SizedBox(width: 12),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.getBgGradient(context)),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 280),
          child: KeyedSubtree(
            key: ValueKey('${_index}_$_showArtist'),
            child: _screen(),
          ),
        ),
      ),
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16.0, sigmaY: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MiniPlayer(onTap: () => setState(() => _nowPlaying = true)),
              AppBottomNav(index: _index, onSelect: _selectTab),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appBarChip(IconData icon) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.getSurfaceAlt(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.getDivider(context).withValues(alpha: 0.6)),
      ),
      child: Icon(icon, color: AppColors.getTextPrimary(context), size: 18),
    );
  }
}
