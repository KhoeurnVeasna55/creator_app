import 'dart:developer';
import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/cart_screen/models/cart_model.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:dio/dio.dart';

class CartServices {
  final Dio _dio = ApiClient.instance;

  String? _getToken() => StorageService.getString("token");

  // ---------- GET MY CART ----------
  Future<List<CartItemModel>> fetchCart() async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.get(
        "$baseURL/api/cart",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      log("FETCH CART: ${response.data}");

      if (response.statusCode == 200) {
        final List items = response.data["items"] ?? [];
        return items
            .map(
              (e) =>
                  CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }

      throw Exception("Failed to fetch cart: ${response.statusCode}");
    } catch (e) {
      log("Cart Fetch Error: $e");
      rethrow;
    }
  }

  // ---------- ADD ITEM ----------
  Future<List<CartItemModel>> addItem({
    required String productId,
    String? variantId,
    int quantity = 1,
  }) async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/cart/add",
        data: {
          "productId": productId,
          if (variantId != null) "variantId": variantId,
          "quantity": quantity,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      log("ADD ITEM: ${response.data}");

      if (response.statusCode == 200) {
        final List items = response.data["items"] ?? [];
        return items
            .map(
              (e) =>
                  CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }

      throw Exception("Failed to add item: ${response.statusCode}");
    } catch (e) {
      log("Cart Add Error: $e");
      rethrow;
    }
  }

  // ---------- UPDATE ITEM ----------
  Future<List<CartItemModel>> updateItem({
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/cart/update", // <-- POST, not PUT
        data: {
          "productId": productId,
          if (variantId != null) "variantId": variantId,
          "quantity": quantity,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      log("UPDATE ITEM: ${response.data}");

      if (response.statusCode == 200) {
        final List items = response.data["items"] ?? [];
        return items
            .map(
              (e) =>
                  CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }

      throw Exception("Failed to update item: ${response.statusCode}");
    } catch (e) {
      log("Cart Update Error: $e");
      rethrow;
    }
  }

  // ---------- REMOVE ITEM ----------
  Future<List<CartItemModel>> removeItem({
    required String productId,
    String? variantId,
  }) async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/cart/remove", // <-- POST, not DELETE
        data: {
          "productId": productId,
          if (variantId != null) "variantId": variantId,
        },
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      log("REMOVE ITEM: ${response.data}");

      if (response.statusCode == 200) {
        final List items = response.data["items"] ?? [];
        return items
            .map(
              (e) =>
                  CartItemModel.fromJson(Map<String, dynamic>.from(e as Map)),
            )
            .toList();
      }

      throw Exception("Failed to remove item: ${response.statusCode}");
    } catch (e) {
      log("Cart Remove Error: $e");
      rethrow;
    }
  }

  // ---------- CLEAR CART ----------
  Future<void> clearCart() async {
    final token = _getToken();
    if (token == null) throw Exception("No token found. Please login.");

    try {
      final response = await _dio.post(
        "$baseURL/api/cart/clear",
        options: Options(headers: {"Authorization": "Bearer $token"}),
      );

      log("CLEAR CART: ${response.data}");

      if (response.statusCode != 200) {
        throw Exception("Failed to clear cart: ${response.statusCode}");
      }
    } catch (e) {
      log("Cart Clear Error: $e");
      rethrow;
    }
  }
}
