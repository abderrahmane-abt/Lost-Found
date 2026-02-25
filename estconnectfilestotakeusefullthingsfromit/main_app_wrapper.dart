import 'package:estsb_connect/ui/screens/auth/login_page.dart';
import 'package:estsb_connect/ui/screens/auth/onboarding_page.dart';
import 'package:estsb_connect/ui/screens/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'state/auth_controller.dart';

class MainAppWrapper extends StatelessWidget {
  const MainAppWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthController>(
      builder: (context, auth, _) {
        final supabaseSession = Supabase.instance.client.auth.currentSession;

        // Case 1: Auth session exists, but app profile is not ready yet.
        // This covers initial loading, retries, or a failed profile fetch.
        if (supabaseSession != null && auth.currentUser == null) {
          return const Scaffold(
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 20),
                  Text('Préparation de votre espace étudiant...'),
                ],
              ),
            ),
          );
        }

        // Case 2: App profile is loaded.
        if (auth.currentUser != null) {
          // User is logged in
          if (auth.currentUser!.isFirstTime) {
            // First time user → show onboarding
            return const OnboardingPage();
          } else {
            // User completed onboarding → show home
            return HomePage();
          }
        } else {
          // Case 3: No auth session, show login page.
          return const LoginPage();
        }
      },
    );
  }
}