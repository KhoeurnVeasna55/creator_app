import 'dart:developer';
import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/auth_screen/models/google_response.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleSignInService {
  final Dio _dio = ApiClient.instance;
  static final google = GoogleSignIn.instance;

  Future<GoogleResponse?> signInWithGoogle() async {
    google.initialize(
      clientId: dotenv.get("CLINET_ID"),
      serverClientId: dotenv.get("SERVER_CLIENT_ID"),
    );
    try {
      final url = Uri.parse('$baseURL/api/auth/oauth/google');

      final account = await google.authenticate();

      final GoogleSignInAuthentication auth = account.authentication;
      log('token is ${auth.idToken}');

      final response = await _dio.post('$url', data: {'token': auth.idToken});
      if (response.statusCode == 200) {
        final responseModel = GoogleResponse.fromJson(response.data);
        if (responseModel.token != null) {
          await StorageService.setString('api_token', responseModel.token!);
        }
        if (kDebugMode) {
          log('Successfully authenticated with backend.');
        }
        return responseModel;
      }
    } catch (e) {
      log("Google Sign-In Error: $e");
      return GoogleResponse();
    }
    return GoogleResponse();
  }

  Future<void> handleSignOut() async {
    await GoogleSignIn.instance.disconnect();
  }

  static Future<void> signOut() async {
    await google.disconnect();
  }
}
