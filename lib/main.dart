/// HS Player — App Entry Point with Proper Auth Redirection
///
/// Flow:
///   1. Supabase initializes and restores session
///   2. Splash screen shows for ~2 seconds
///   3. AuthGate listens to auth state and automatically redirects:
///      - Logged in → AppShell (main app)
///      - Logged out → LoginScreen
///      - Password recovery → ResetPasswordScreen
///   4. All auth state changes handled automatically via StreamBuilder
library;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:app_links/app_links.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'dart:async';
import 'dart:io' show Platform;
import 'theme.dart';
import 'app_shell.dart';
import 'controller.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/reset_password_screen.dart';
import 'services/supabase_service.dart';

void main() async {
  // Run inside a guarded zone so uncaught async errors (e.g. a Supabase auth
  // token refresh failing when offline or with a stale session) are logged
  // rather than surfacing as an unhandled-exception crash.
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();

    // Initialize background audio so playback shows lock-screen / notification
    // controls and responds to headset & Bluetooth media buttons.
    // Only supported on Android / iOS / macOS — skip on desktop & web.
    if (!kIsWeb && (Platform.isAndroid || Platform.isIOS || Platform.isMacOS)) {
      await JustAudioBackground.init(
        androidNotificationChannelId: 'com.hsplayer.audio',
        androidNotificationChannelName: 'HS Player playback',
        androidNotificationOngoing: true,
      );
    }

    // Initialize Supabase — restores session automatically via PKCE flow
    await SupabaseService.initialize();
    runApp(const HSPlayerApp());
  }, (error, stack) {
    debugPrint('⚠️ Uncaught (handled): $error');
  });
}

class HSPlayerApp extends StatefulWidget {
  const HSPlayerApp({super.key});

  @override
  State<HSPlayerApp> createState() => _HSPlayerAppState();
}

class _HSPlayerAppState extends State<HSPlayerApp> {
  bool _showSplash = true;
  ThemeMode _themeMode = ThemeMode.dark;

  // Single AppController instance shared across the entire widget tree
  late final AppController _controller = AppController();
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _controller.ensureTicker();
    // Set initial theme from controller
    _themeMode = _controller.themeMode;
    // Listen for theme changes
    _controller.addListener(_onThemeChanged);
    _initDeepLinks();

    // If a session was already restored on startup, load data immediately
    if (SupabaseService.isLoggedIn) {
      _controller.loadUserData();
    }
  }

  void _onThemeChanged() {
    // Only update if theme actually changed
    if (_controller.themeMode != _themeMode) {
      debugPrint('🎨 Theme changing from $_themeMode to ${_controller.themeMode}');
      setState(() {
        _themeMode = _controller.themeMode;
      });
      debugPrint('🎨 Theme changed successfully to $_themeMode');
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _controller.dispose();
    super.dispose();
  }

  /// Initialize deep link handling for password reset and email verification
  Future<void> _initDeepLinks() async {
    _appLinks = AppLinks();

    // Handle links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      debugPrint('🔗 Deep link received: $uri');
      _handleDeepLink(uri);
    }, onError: (err) {
      debugPrint('❌ Deep link error: $err');
    });

    // Handle initial link when app is opened from a link
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        debugPrint('🔗 Initial deep link: $initialUri');
        _handleDeepLink(initialUri);
      }
    } catch (e) {
      debugPrint('❌ Failed to get initial link: $e');
    }
  }

  /// Handle deep link URIs (password reset, email verification, etc.)
  void _handleDeepLink(Uri uri) {
    debugPrint('🔗 Handling deep link: $uri');
    
    // Extract the fragment (everything after #)
    final fragment = uri.fragment;
    if (fragment.isEmpty) return;

    // Parse fragment as query parameters
    final params = Uri.splitQueryString(fragment);
    debugPrint('🔗 Fragment params: $params');

    // Check if this is a password recovery link
    final type = params['type'];
    if (type == 'recovery') {
      debugPrint('🔐 Password recovery link detected');
      
      // Extract access token
      final accessToken = params['access_token'];
      if (accessToken != null && accessToken.isNotEmpty) {
        // Set the session with the recovery token
        SupabaseService.client?.auth.setSession(fragment).then((_) {
          debugPrint('✅ Recovery session set');
        }).catchError((e) {
          debugPrint('❌ Failed to set recovery session: $e');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'HS Player',
      debugShowCheckedModeBanner: false,
      theme: buildLightTheme(),
      darkTheme: buildAppTheme(),
      themeMode: _themeMode, // Use the state variable, not controller directly
      // AppScope makes AppController available to every widget in the tree
      home: AppScope(
        controller: _controller,
        child: _showSplash
            ? SplashScreen(
                onComplete: () => setState(() => _showSplash = false),
              )
            : AuthGate(controller: _controller),
      ),
    );
  }
}

/// AuthGate — Automatic Auth State Management
///
/// Listens to Supabase auth state changes and automatically redirects:
/// - No session → LoginScreen
/// - Valid session → AppShell (main app)
/// - Password recovery → ResetPasswordScreen
///
/// Uses StreamBuilder for reactive UI updates.
class AuthGate extends StatelessWidget {
  final AppController controller;

  const AuthGate({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    // If Supabase is not available, go straight to app (offline mode)
    if (!SupabaseService.isAvailable) {
      return AppShell(
        onLogout: () {
          // No-op in offline mode
        },
      );
    }

    // Listen to auth state changes and rebuild automatically
    return StreamBuilder<AuthState>(
      stream: SupabaseService.client!.auth.onAuthStateChange,
      builder: (context, snapshot) {
        // Show loading while waiting for initial auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
              ),
            ),
          );
        }

        // Get current auth state
        final authState = snapshot.data;
        final event = authState?.event;
        final session = authState?.session;

        debugPrint('🔐 AuthGate: event=$event, hasSession=${session != null}');

        // Handle different auth events
        switch (event) {
          case AuthChangeEvent.passwordRecovery:
            // User clicked password reset link in email
            debugPrint('🔐 Showing password reset screen');
            return const ResetPasswordScreen();

          case AuthChangeEvent.signedIn:
            // User just signed in — load their data
            debugPrint('✅ User signed in, loading data...');
            controller.loadUserData();
            return AppShell(
              onLogout: () async {
                await SupabaseService.signOut();
                controller.clearUserData();
              },
            );

          case AuthChangeEvent.signedOut:
            // User signed out — clear data
            debugPrint('👋 User signed out');
            controller.clearUserData();
            return LoginScreen(
              onLogin: () {
                // Auth state change will trigger rebuild automatically
              },
            );

          case AuthChangeEvent.tokenRefreshed:
            // Token refreshed — stay on current screen
            debugPrint('🔄 Token refreshed');
            if (session != null) {
              return AppShell(
                onLogout: () async {
                  await SupabaseService.signOut();
                  controller.clearUserData();
                },
              );
            }
            break;

          case AuthChangeEvent.userUpdated:
            // User data updated — stay on current screen
            debugPrint('📝 User updated');
            if (session != null) {
              return AppShell(
                onLogout: () async {
                  await SupabaseService.signOut();
                  controller.clearUserData();
                },
              );
            }
            break;

          default:
            // Check if we have a valid session
            if (session != null) {
              debugPrint('✅ Valid session found');
              return AppShell(
                onLogout: () async {
                  await SupabaseService.signOut();
                  controller.clearUserData();
                },
              );
            }
        }

        // No session — show login screen
        debugPrint('🔓 No session, showing login');
        return LoginScreen(
          onLogin: () {
            // Auth state change will trigger rebuild automatically
          },
        );
      },
    );
  }
}
