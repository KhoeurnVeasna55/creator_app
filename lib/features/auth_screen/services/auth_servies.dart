import 'package:creator_shop_app/features/auth_screen/models/user_reponse.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:dio/dio.dart';

class AuthService {
  final Dio _dio = ApiClient.instance;
  final String baseUrl = dotenv.get("BASE_URL");

  Future<UserResponse?> signIn(String email, String password) async {
    try {
      final response = await _dio.post(
        "$baseUrl/api/auth/login",
        data: {"email": email, "password": password},
      );

      final data = UserResponse.fromJson(response.data);

      if (data.token != null) {
        await StorageService.setString("token", data.token!);
      }

      return data;
    } catch (e) {
      if (kDebugMode) {
        print("Login Error → $e");
      }
      return null;
    }
  }

  Future<UserResponse?> signUp(
    String name,
    String email,
    String password,
    String phone,
  ) async {
    try {
      final response = await _dio.post(
        "$baseUrl/api/auth/register",
        data: {
          "name": name,
          "email": email,
          "password": password,
          "phone": phone,
        },
      );

      return UserResponse.fromJson(response.data);
    } catch (e) {
      print("Register Error → $e");
      return null;
    }
  }

  Future<UserResponse> phoneNumberRequest(String phone) async {
    try {
      final response = await _dio.post(
        "$baseUrl/api/auth/otp/request",
        data: {"phone": phone},
      );

      return UserResponse.fromJson(response.data);
    } catch (e) {
      if (kDebugMode) {
        print("Phone Number Request Error → $e");
      }
      rethrow;
    }
  }

  Future<UserResponse> verifyOtp(String phone, String otp) async {
    try {
      final response = await _dio.post(
        "$baseUrl/api/auth/otp/verify",
        data: {"phone": phone, "otp": otp},
      );

      return UserResponse.fromJson(response.data);
    } catch (e) {
      if (kDebugMode) {
        print("OTP Verification Error → $e");
      }
      rethrow;
    }
  }
}
