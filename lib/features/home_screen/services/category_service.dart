import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/home_screen/model/category_model.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class CategoryService {
  final Dio _dio = ApiClient.instance;
  Future<PaginatedCategory> getAllCategories({
    required int page,
    required int limit,
    String? search,
    bool? isActive,
    String sortBy = 'createdAt',
    bool ascending = false,
  }) async {
    try {
      final response = await _dio.get(
        "$baseURL/api/categories",
        queryParameters: {
          "page": page,
          "limit": limit,
          if (search != null && search.trim().isNotEmpty)
            "search": search.trim(),
          if (isActive != null) "isActive": isActive,
          "sortBy": sortBy,
          "order": ascending ? "asc" : "desc",
        },
      );

      if (response.statusCode == 200) {
        return PaginatedCategory.fromJson(response.data);
      } else {
        throw Exception("API Error: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("Unexpected error: $e");
    }
  }

  Future<List<CategoryModel>> getCategoryById(String id) async {
    try {
      final response = await _dio.get("$baseURL/api/categories/$id");

      if (response.statusCode == 200) {
        final data = response.data;
        return [CategoryModel.fromJson(data)];
      } else {
        if (kDebugMode) {
          print("[CategoryService] Error: ${response.statusMessage}");
        }
        throw Exception("API Error: ${response.statusMessage}");
      }
    } on DioException catch (e) {
      if (kDebugMode) {
        print("[CategoryService] Dio error: ${e.message}");
      }
      throw Exception("Network error: ${e.message}");
    } catch (e) {
      if (kDebugMode) {
        print("[CategoryService] Error fetching category by ID: $e");
      }
      throw Exception("Error fetching category by ID: $e");
    }
  }
}
