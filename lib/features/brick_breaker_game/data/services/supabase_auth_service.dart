// supabase_auth_service.dart
// This file provides a service for user authentication using Supabase.

import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseAuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Returns the currently logged-in user.
  User? getCurrentUser() {
    return _supabase.auth.currentUser;
  }

  // Registers a new user with email and password.
  Future<AuthResponse> signUp(String email, String password) async {
    // Extract a username from the email to store in the user's profile.
    final username = email.split('@').first;

    return _supabase.auth.signUp(
      email: email,
      password: password,
      data: {'username': username}, // This data is used by the trigger in Supabase.
    );
  }

  // Signs in an existing user with email and password.
  Future<AuthResponse> signIn(String email, String password) async {
    return _supabase.auth.signInWithPassword(email: email, password: password);
  }

  // Signs out the current user.
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Optional: OAuth sign in methods (e.g., Google).
  Future<AuthResponse> signInWithGoogle() async {
    // Implement Google OAuth here.
    throw UnimplementedError();
  }
}