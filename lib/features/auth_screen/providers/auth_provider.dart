import 'dart:developer';
import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/features/auth_screen/models/user_model.dart';
import 'package:creator_shop_app/features/auth_screen/services/auth_servies.dart';
import 'package:creator_shop_app/features/auth_screen/services/google_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthService authService;
  final GoogleSignInService googleService;

  AuthNotifier(this.authService, this.googleService) : super(AuthState()) {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = StorageService.getString("api_token");
    if (token != null && token.isNotEmpty) {
      state = state.copyWith(isLoggedIn: true, token: token);
    }
  }

  // -------- LOGIN --------
  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await authService.signIn(email, password);

      if (response == null) {
        state = state.copyWith(
          isLoading: false,
          error: "Invalid email or password",
        );
        return;
      }

      if (response.token != null) {
        await StorageService.setString("api_token", response.token!);
        log("Stored token: ${response.token}");
        goRouter.pop('/main');
      }

      state = state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        token: response.token,
        user: response.user,
      );
    } catch (e) {
      log("Sign-in error: $e");
      state = state.copyWith(isLoading: false, error: "Something went wrong");
    }
  }

  // -------- SIGNUP --------
  Future<void> signUp(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final response = await authService.signUp(name, email, password, phone);

      if (response == null) {
        state = state.copyWith(isLoading: false, error: "Registration failed");
        return;
      }

      if (response.token != null) {
        await StorageService.setString("api_token", response.token!);
        log("Stored token: ${response.token}");
      }

      state = state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        token: response.token,
        user: response.user,
      );
      goRouter.push('/phone-number');
    } catch (e) {
      log("Signup error: $e");
      state = state.copyWith(isLoading: false, error: "Something went wrong");
    }
  }

  // -------- GOOGLE LOGIN --------
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await googleService.signInWithGoogle();

      if (result == null) {
        state = state.copyWith(
          isLoading: false,
          error: "Google Sign-In failed",
        );
        return;
      }

      if (result.token != null) {
        await StorageService.setString("api_token", result.token!);
      }

      state = state.copyWith(
        isLoading: false,
        isLoggedIn: true,
        token: result.token,
        user: result.user,
      );
    } catch (e) {
      log("Google sign-in failed: $e");
      state = state.copyWith(isLoading: false, error: "Google login failed");
    }
  }

  Future<bool> requestOtp(String phoneNumber) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      await authService.phoneNumberRequest(phoneNumber);

      return true;
    } catch (e) {
      log("Request OTP error: $e");
      state = state.copyWith(isLoading: false, error: "Something went wrong");
      return false;
    }
  }

  // -------- LOGOUT --------
  Future<void> logout() async {
    await StorageService.remove("api_token");
    state = AuthState(isLoggedIn: false);
  }
}

/// GLOBAL PROVIDER
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(AuthService(), GoogleSignInService());
});
