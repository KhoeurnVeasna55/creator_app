import 'dart:developer';

import 'package:creator_shop_app/core/connecting/ip_connect.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/product_detail_model.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/product_model.dart';
import 'package:dio/dio.dart';
import 'package:creator_shop_app/services/api_clint.dart';

class ProductService {
  final Dio _dio = ApiClient.instance;

  Future<PaginatedProduct> getProducts({
    int page = 1,
    int limit = 12,
    String? search,
    String? brand,
    String? category,
    bool? inStock,
    String sort = "-createdAt",
  }) async {
    try {
      final response = await _dio.get(
        "$baseURL/api/mobile/products",
        queryParameters: {
          "page": page,
          "limit": limit,
          if (search != null && search.isNotEmpty) "search": search,
          if (brand != null && brand.isNotEmpty) "brand": brand,
          if (category != null && category.isNotEmpty) "category": category,
          if (inStock != null) "inStock": inStock,
          "sort": sort,
        },
      );
      log('Response Data: ${response.data}');
      if (response.statusCode == 200) {
        return PaginatedProduct.fromJson(response.data);
      } else {
        throw Exception("API Error: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("Network/Product Error: $e");
    }
  }

  Future<ProductDetailModel> getProductById(String id) async {
    try {
      final response = await _dio.get("$baseURL/api/mobile/products/$id");

      if (response.statusCode == 200) {
        return ProductDetailModel.fromJson(response.data);
      } else {
        throw Exception("API Error: ${response.statusMessage}");
      }
    } catch (e) {
      throw Exception("Network/Product Error: $e");
    }
  }
}
