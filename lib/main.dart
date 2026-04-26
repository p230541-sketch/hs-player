import 'package:flutter/material.dart';
import 'theme.dart';
import 'app_shell.dart';
import 'controller.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'services/supabase_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await SupabaseService.initialize();
  
  runApp(const VibeStreamApp());
}

class VibeStreamApp extends StatefulWidget {
  const VibeStreamApp({super.key});

  @override
  State<VibeStreamApp> createState() => _VibeStreamAppState();
}

class _VibeStreamAppState extends State<VibeStreamApp> {
  bool _showSplash = true;
  bool _loggedIn = false;
  late final AppController _controller = AppController();

  @override
  void initState() {
    super.initState();
    // Start the playback ticker when app starts
    _controller.ensureTicker();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _getCurrentScreen() {
    if (_showSplash) {
      return SplashScreen(
        onComplete: () => setState(() => _showSplash = false),
      );
    }
    
    if (!_loggedIn) {
      return LoginScreen(
        onLogin: () => setState(() => _loggedIn = true),
      );
    }
    
    return AppShell(
      onLogout: () => setState(() => _loggedIn = false),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VibeStream',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: AppScope(
        controller: _controller,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 350),
          child: _getCurrentScreen(),
        ),
      ),
    );
  }
}
