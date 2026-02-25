import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'providers/user_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'providers/post_provider.dart';
import 'providers/theme_provider.dart';
import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/account_creation_screen.dart';
import 'screens/home_screen.dart';
import 'screens/moderation_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // --- SUPABASE INITIALIZATION ---
  // You must add your own Supabase URL and Anon Key here.
  await Supabase.initialize(
    url: 'https://ikmvogduduwxicjfqilg.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlrbXZvZ2R1ZHV3eGljamZxaWxnIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzIwMzE3OTksImV4cCI6MjA4NzYwNzc5OX0.WCLpgEBTmfP_uQ_yBmkeMK1mV08tLH-1hAM8OcSd_R4',
  );

  runApp(const LostFoundApp());
}

class LostFoundApp extends StatelessWidget {
  const LostFoundApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => PostProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'LOST & FOUND – ESTSB',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            home: const AppNavigator(),
            routes: {
              ModerationScreen.routeName: (ctx) => const ModerationScreen(),
            },
          );
        },
      ),
    );
  }
}

/// Controls app-level navigation state:
/// splash → onboarding → account creation → home
class AppNavigator extends StatefulWidget {
  const AppNavigator({super.key});

  @override
  State<AppNavigator> createState() => _AppNavigatorState();
}

enum _AppState { splash, onboarding, accountCreation, home }

class _AppNavigatorState extends State<AppNavigator> {
  _AppState _state = _AppState.splash;

  void _advance() {
    setState(() {
      switch (_state) {
        case _AppState.splash:
          _state = _AppState.onboarding;
          break;
        case _AppState.onboarding:
          _state = _AppState.accountCreation;
          break;
        case _AppState.accountCreation:
          _state = _AppState.home;
          break;
        case _AppState.home:
          break;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLoggedIn = context.watch<UserProvider>().isLoggedIn;

    // If user logged in from account creation screen, go to home
    if (isLoggedIn && _state == _AppState.accountCreation) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _state = _AppState.home);
      });
    }

    // If user logs out from home, return to account creation
    if (!isLoggedIn && _state == _AppState.home) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => _state = _AppState.accountCreation);
      });
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 400),
      transitionBuilder: (child, animation) {
        return FadeTransition(
          opacity: animation,
          child: child,
        );
      },
      child: _buildScreen(),
    );
  }

  Widget _buildScreen() {
    switch (_state) {
      case _AppState.splash:
        return SplashScreen(key: const ValueKey('splash'), onComplete: _advance);
      case _AppState.onboarding:
        return OnboardingScreen(key: const ValueKey('onboarding'), onComplete: _advance);
      case _AppState.accountCreation:
        return const AccountCreationScreen(key: ValueKey('account'));
      case _AppState.home:
        return const HomeScreen(key: ValueKey('home'));
    }
  }
}
