import 'package:creator_shop_app/features/home_screen/model/product_model/variantresolvedattribute_model.dart';

class VariantModel {
  final String id;
  final String sku;
  final double price;
  final double salePrice;
  final int stock;
  final String? imageUrl;
  final List<VariantResolvedAttribute> attributesResolved;

  VariantModel({
    required this.id,
    required this.sku,
    required this.price,
    required this.salePrice,
    required this.stock,
    this.imageUrl,
    required this.attributesResolved,
  });

  factory VariantModel.fromJson(Map<String, dynamic> json) {
    return VariantModel(
      id: json["_id"] ?? "",
      sku: json["sku"] ?? "",
      price: (json["price"] ?? 0).toDouble(),
      salePrice: (json["salePrice"] ?? 0).toDouble(),
      stock: json["stock"] ?? 0,
      imageUrl: json["imageUrl"],
      attributesResolved: (json["attributesResolved"] as List? ?? [])
          .map((e) => VariantResolvedAttribute.fromJson(e))
          .toList(),
    );
  }
}
