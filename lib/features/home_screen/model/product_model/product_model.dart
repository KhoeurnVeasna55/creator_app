import 'package:creator_shop_app/features/home_screen/model/product_model/product_detail_model.dart';

class ProductModel {
  final String id;
  final String title;
  final String? brand;
  final String? imageUrl;
  final String currency;
  final bool isActive;
  final int totalStock;

  final bool hasVariants;
  final double lowestPrice;
  final double highestPrice;

  const ProductModel({
    required this.id,
    required this.title,
    this.brand,
    this.imageUrl,
    required this.currency,
    required this.isActive,
    required this.totalStock,
    required this.hasVariants,
    required this.lowestPrice,
    required this.highestPrice,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json["_id"] ?? "",
      title: json["title"] ?? "",
      brand: json["brand"],
      imageUrl: json["imageUrl"],
      currency: json["currency"] ?? "USD",
      isActive: json["isActive"] ?? true,
      totalStock: json["totalStock"] ?? 0,
      hasVariants: json["hasVariants"] ?? false,
      lowestPrice: (json["lowestPrice"] as num?)?.toDouble() ?? 0.0,
      highestPrice: (json["highestPrice"] as num?)?.toDouble() ?? 0.0,
    );
  }

  double get displayPrice => lowestPrice;

  bool get isPriceRange => lowestPrice != highestPrice;

  String get priceText {
    if (isPriceRange) {
      return "\$${lowestPrice.toStringAsFixed(2)}";
    }
    return "\$${lowestPrice.toStringAsFixed(2)}";
  }
}

class ProductState {
  final List<ProductModel> items;
  final ProductDetailModel? productDetail;
  final String? selectedVariantId;

  final bool isLoading;
  final String? error;
  final int page;
  final int limit;
  final int total;
  final int pages;

  const ProductState({
    required this.items,
    required this.productDetail,
    this.selectedVariantId,

    required this.isLoading,
    required this.error,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory ProductState.initial() {
    return const ProductState(
      items: [],
      productDetail: null,
      selectedVariantId: null,

      isLoading: true,
      error: null,
      page: 1,
      limit: 12,
      total: 0,
      pages: 1,
    );
  }

  ProductState copyWith({
    List<ProductModel>? items,
    ProductDetailModel? productDetail,
    bool? isLoading,
    String? error,
    int? page,
    int? limit,
    int? total,
    int? pages,
    String? selectedVariantId,
  }) {
    return ProductState(
      items: items ?? this.items,
      productDetail: productDetail ?? this.productDetail,
      selectedVariantId: selectedVariantId ?? selectedVariantId,

      isLoading: isLoading ?? this.isLoading,
      error: error,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      total: total ?? this.total,
      pages: pages ?? this.pages,
    );
  }
}

class PaginatedProduct {
  final List<ProductModel> items;
  final int page;
  final int limit;
  final int total;
  final int pages;

  PaginatedProduct({
    required this.items,
    required this.page,
    required this.limit,
    required this.total,
    required this.pages,
  });

  factory PaginatedProduct.fromJson(Map<String, dynamic> json) {
    return PaginatedProduct(
      items: (json["items"] as List<dynamic>)
          .map((e) => ProductModel.fromJson(e))
          .toList(),
      page: json["page"] ?? 1,
      limit: json["limit"] ?? 10,
      total: json["total"] ?? 0,
      pages: json["pages"] ?? 1,
    );
  }
}
