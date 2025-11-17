import 'dart:developer';

import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/wish_list_screen/models/wish_list_models.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:dio/dio.dart';


class WishlistServices {
  final Dio _dio = ApiClient.instance;

  String? _getToken() {
    return StorageService.getString("token");
  }

  Future<List<WishlistItemModel>> fetchWishlist() async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.get(
        "$baseURL/api/wishlist",
        options: Options(headers: {
          "Authorization": "Bearer $token",
        }),
      );

      if (response.statusCode == 200) {
        final List list = response.data['items'] ?? [];
        return list
            .map((e) => WishlistItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw Exception("Failed to fetch wishlist: ${response.statusCode}");
    } catch (e) {
      log("Wishlist Fetch Error: $e");
      rethrow;
    }
  }

  Future<List<WishlistItemModel>> addItem({
    required String productId,
    String? variantId,
  }) async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/wishlist/add",
        data: {
          "productId": productId,
          if (variantId != null) "variantId": variantId,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      if (response.statusCode == 200) {
        final List list = response.data['items'] ?? [];
        return list
            .map((e) => WishlistItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      throw Exception("Failed to add wishlist item: ${response.statusCode}");
    } catch (e) {
      log("Wishlist Add Error: $e");
      rethrow;
    }
  }

  Future<List<WishlistItemModel>> removeItem({
    required String productId,
    String? variantId,
  }) async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/wishlist/remove",
        data: {
          "productId": productId,
          if (variantId != null) "variantId": variantId,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      final List list = response.data['items'] ?? [];
      return list
          .map((e) => WishlistItemModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      log("Wishlist Remove Error: $e");
      rethrow;
    }
  }

  Future<void> clearWishlist() async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      await _dio.post(
        "$baseURL/api/wishlist/clear",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );
    } catch (e) {
      log("Wishlist Clear Error: $e");
      rethrow;
    }
  }
}
