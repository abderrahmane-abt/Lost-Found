import 'package:estsb_connect/core/constants/colors.dart';
import 'package:estsb_connect/data/services/app_config.dart';
import 'package:estsb_connect/ui/screens/auth/login_page.dart';
import 'package:estsb_connect/ui/screens/auth/onboarding_page.dart';
import 'package:estsb_connect/ui/screens/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:estsb_connect/state/auth_controller.dart';
import 'package:estsb_connect/main_app_wrapper.dart'; // Import MainAppWrapper
 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
 
  // Load environment variables
  await AppConfig.load();
 
  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    anonKey: AppConfig.supabaseAnonKey,
  );
 
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthController(),
      child: MaterialApp(
        title: 'ESTSB Connect',
        theme: ThemeData(
          primarySwatch: AppColors.primary,
          fontFamily: 'Inter',
        ),
        routes: {
          '/home': (context) => HomePage(),
        },
        home: const MainAppWrapper(), // Use MainAppWrapper as the home widget
      ),
    );
  }
}