import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/enums/user_role.dart';
import '../../data/models/settings_model.dart';
import '../data/services/api_service.dart';

enum AuthMethod { email, card }

class AuthController extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isProfileLoading = false; // New state to indicate profile is being fetched
  bool get isProfileLoading => _isProfileLoading;

  AuthMethod _authMethod = AuthMethod.email;
  AuthMethod get authMethod => _authMethod;

  bool _rememberMe = false;
  bool get rememberMe => _rememberMe;

  UserSettingsModel? _currentUser;
  UserSettingsModel? get currentUser => _currentUser;

  final ApiService _apiService = ApiService();

  StreamSubscription<AuthState>? _authStateSubscription;

  AuthController() {
    // On app start, check if a user session exists from a previous login
    final currentSession = Supabase.instance.client.auth.currentSession;
    if (currentSession != null) {
      _fetchAndSetUser(currentSession.user);
    }

    // Listen for future auth changes (login, logout)
    _authStateSubscription =
        Supabase.instance.client.auth.onAuthStateChange.listen((data) {
      final session = data.session;
      if (session != null) {
        _fetchAndSetUser(session.user);
      } else {
        _currentUser = null;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _authStateSubscription?.cancel();
    super.dispose();
  }

  void setAuthMethod(AuthMethod method) {
    _authMethod = method;
    notifyListeners();
  }

  void toggleRememberMe(bool? value) {
    _rememberMe = value ?? false;
    notifyListeners();
  }

  Future<void> _fetchAndSetUser(User user) async {
    _isProfileLoading = true;
    notifyListeners();

    try {
      Map<String, dynamic>? profileResponse;
      const int maxRetries = 3;
      const Duration retryDelay = Duration(milliseconds: 500);

      for (int i = 0; i < maxRetries; i++) {
        profileResponse = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle(); // Use maybeSingle for robustness

        if (profileResponse != null) {
          break; // Profile found, exit retry loop
        }
        debugPrint("Profile not found for user ${user.id}, retrying... (Attempt ${i + 1})");
        await Future.delayed(retryDelay);
      }

      if (profileResponse != null) {
        _currentUser = UserSettingsModel(
          id: user.id,
          fullName: profileResponse['full_name'] ?? 'Étudiant',
          email: user.email!,
          role: _parseUserRole(profileResponse['role']),
          major: profileResponse['major'] ?? 'N/A',
          year: profileResponse['year'] ?? '',
          diploma: profileResponse['diploma'] ?? "N/A",
          apogee: profileResponse['apogee'] ?? "N/A",
          bio: profileResponse['bio'] ?? "No bio provided.",
          avatarUrl:
              profileResponse['avatar_url'] ?? "assets/images/profile.png",
          birthDate: profileResponse['birth_date'] ?? '',
          address: profileResponse['address'] ?? '',
          isFirstTime: profileResponse['is_first_time'] ?? true,
          gender: profileResponse['gender'] ?? 'Autre',
        );
      } else {
        // Profile not found after retries. Don't log out.
        // The UI (MainAppWrapper) will handle showing a loading/error state
        // because _currentUser will remain null while the auth session is still active.
        debugPrint("Error: Profile not found for user ${user.id} after multiple retries. _currentUser remains null.");
      }
    } catch (e) {
      debugPrint("Error fetching user profile: $e");
      // If profile is missing, something is wrong. Log them out to be safe.
      await logout();
    } finally {
      _isProfileLoading = false;
      notifyListeners();
    }
  }

  UserRole _parseUserRole(String? roleString) {
    if (roleString == null) {
      return UserRole.student;
    }
    // Case-insensitive matching
    return UserRole.values.firstWhere(
      (role) => role.name.toLowerCase() == roleString.toLowerCase(),
      orElse: () => UserRole.student,
    );
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      final res = await Supabase.instance.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      // The onAuthStateChange listener will also fire, but we await the fetch
      // here to ensure the user data is available before this method completes.
      await _fetchAndSetUser(res.user!);
      return _currentUser != null;
    } on AuthException catch (e) {
      debugPrint("Supabase Login Error: ${e.message}");
      return false;
    } catch (e) {
      debugPrint("An unexpected error occurred during login: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signup({
    required String firstName,
    required String lastName,
    required String email,
    required String diploma,
    required String major,
    required String year,
    required String cne, // Assuming CNE is the apogee number
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      // 1. Sign up the user, passing profile data to be handled by a backend trigger.
      // This is the standard and most secure way to handle profile creation with Supabase.
      final res = await Supabase.instance.client.auth.signUp(
        email: email,
        password: password,
        data: {
          'full_name': '$firstName $lastName',
          'diploma': diploma,
          'major': major,
          'year': year,
          'apogee': cne,
        },
      );

      if (res.user == null) {
        return false;
      }

      // 2. The explicit insert is removed. A backend trigger should now handle profile creation.
      // This solves the RLS issue where a non-authenticated user (pre-email-confirmation)
      // cannot write to the profiles table. The _fetchAndSetUser method below has a
      // built-in retry mechanism that will wait for the trigger to complete.
      await _fetchAndSetUser(res.user!);

      return _currentUser != null;
    } catch (e) {
      debugPrint("Supabase Signup Error: $e");
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await Supabase.instance.client.auth.signOut();
    // The onAuthStateChange listener will automatically set _currentUser to null.
  }

  Future<void> updateProfile(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();
    try {
      await _apiService.updateProfile(data);
      await _fetchAndSetUser(Supabase.instance.client.auth.currentUser!);
    } catch (e) {
      debugPrint("Error updating profile: $e");
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}