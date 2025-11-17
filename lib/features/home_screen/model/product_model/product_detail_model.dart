  import 'package:creator_shop_app/features/home_screen/model/product_model/attribute_model.dart';
  import 'package:creator_shop_app/features/home_screen/model/product_model/main_option_model.dart';
  import 'package:creator_shop_app/features/home_screen/model/product_model/variant_model.dart';

  class ProductDetailModel {
    final String id;

    final String title;
    final String? description;
    final String slug;
    final String? brand;
    final String? imageUrl;
    final String? currency;
    final int totalStock;

    final AttributeModel? mainAttribute;
    final List<MainOptionModel> mainOptions;
    final List<AttributeModel> secondaryAttributes;
    final List<VariantModel> variants;

    ProductDetailModel({
      required this.id,
      required this.title,
      this.description,
      required this.slug,
      this.brand,
      this.imageUrl,
      this.currency,
      required this.totalStock,
      this.mainAttribute,
      required this.mainOptions,
      required this.secondaryAttributes,
      required this.variants,
    });

    factory ProductDetailModel.fromJson(Map<String, dynamic> json) {
      return ProductDetailModel(
        id: json["_id"] ?? "",
        title: json["title"] ?? "",
        description: json["description"],
        slug: json["slug"] ?? "",
        brand: json["brand"],
        imageUrl: json["imageUrl"],
        currency: json["currency"],
        totalStock: json["totalStock"] ?? 0,

        mainAttribute: json["mainAttribute"] != null
            ? AttributeModel.fromJson(json["mainAttribute"])
            : null,

        mainOptions: (json["mainOptions"] as List? ?? [])
            .map((e) => MainOptionModel.fromJson(e))
            .toList(),

        secondaryAttributes: (json["secondaryAttributes"] as List? ?? [])
            .map((e) => AttributeModel.fromJson(e))
            .toList(),

        variants: (json["variants"] as List? ?? [])
            .map((e) => VariantModel.fromJson(e))
            .toList(),
      );
    }
  }
