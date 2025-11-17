import 'dart:developer';

import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/home_screen/model/banner_model.dart';
import 'package:creator_shop_app/services/api_clint.dart';
import 'package:dio/dio.dart';

class BannerService {
  final Dio _dio = ApiClient.instance;

  Future<List<BannerModel>> getBanners({
    int page = 1,
    int limit = 10,
    String? search,
    bool? isActive,
    String sortBy = "position",
    String order = "desc",
  }) async {
    try {
      final response = await _dio.get(
        "$baseURL/api/banners",
        queryParameters: {
          "page": page,
          "limit": limit,
          if (search != null && search.trim().isNotEmpty)
            "search": search.trim(),
          if (isActive != null) "isActive": isActive,

          "sortBy": sortBy,
          "order": order,
        },
      );

      // log("[BannerService] Response: ${response.statusCode}");
      // log("[BannerService] Data: ${response.data}");

      if (response.statusCode == 200) {
        final data = response.data;
        final List items = data["items"] ?? [];

        return items.map((json) => BannerModel.fromJson(json)).toList();
      }

      throw Exception("API Error: ${response.statusMessage}");
    } on DioException catch (e) {
      log(" Dio error: ${e.message}");
      throw Exception("Network error: ${e.message}");
    } catch (e) {
      log(" Unexpected error: $e");
      throw Exception("Unexpected error: $e");
    }
  }
}
