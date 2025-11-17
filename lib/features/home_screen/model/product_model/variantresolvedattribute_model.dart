import 'package:creator_shop_app/features/home_screen/model/product_model/attribute_model.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/variant_value_model.dart';

class VariantResolvedAttribute {
  final AttributeModel attribute;
  final List<VariantValue> values;
  final int stock;
  final String? imageUrl;

  VariantResolvedAttribute({
    required this.attribute,
    required this.values,
    required this.stock,
    this.imageUrl,
  });

  factory VariantResolvedAttribute.fromJson(Map<String, dynamic> json) {
    return VariantResolvedAttribute(
      attribute: AttributeModel.fromJson(json["attribute"]),
      values: (json["values"] as List? ?? [])
          .map((e) => VariantValue.fromJson(e))
          .toList(),
      stock: json["stock"] ?? 0,
      imageUrl: json["imageUrl"],
    );
  }
}
