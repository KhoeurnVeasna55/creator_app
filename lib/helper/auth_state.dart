import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';

class AuthState {
  final String? token;
  final bool isLoggedIn;

  AuthState({required this.token}) : isLoggedIn = token != null;
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(AuthState(token: null)) {
    _loadToken();
  }

  Future<void> _loadToken() async {
    final token = StorageService.getString("api_token");
    state = AuthState(token: token);
  }

  Future<void> login(String token) async {
    await StorageService.setString("api_token", token);
    state = AuthState(token: token);
  }

  Future<void> logout() async {
    await StorageService.remove("api_token");
    state = AuthState(token: null);
  }
}

final authProviderhelper = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
