import 'package:equatable/equatable.dart';

class WishlistItemModel extends Equatable {
  final String productId;
  final String? variantId;
  final String title;
  final String imageUrl;
  final double? lowestPrice;
  final double? highestPrice;
  final bool hasVariants;

  const WishlistItemModel({
    required this.productId,
    this.variantId,
    required this.title,
    required this.imageUrl,
    required this.hasVariants,
    this.lowestPrice,
    this.highestPrice,
  });

  String get priceText {
    if (lowestPrice == null && highestPrice == null) return "";
    if (lowestPrice != null && highestPrice != null) {
      if (lowestPrice == highestPrice) {
        return "\$${lowestPrice!.toStringAsFixed(2)}";
      }
      return "\$${lowestPrice!.toStringAsFixed(2)} - \$${highestPrice!.toStringAsFixed(2)}";
    }
    if (lowestPrice != null) {
      return "\$${lowestPrice!.toStringAsFixed(2)}";
    }
    return "\$${highestPrice!.toStringAsFixed(2)}";
  }

  factory WishlistItemModel.fromJson(Map<String, dynamic> json) {
    // expect: { product: {...}, variantId? }
    final rawProduct = json['product'] ?? {};
    final product = Map<String, dynamic>.from(rawProduct as Map);

    return WishlistItemModel(
      productId: product['_id']?.toString() ?? '',
      variantId: json['variantId']?.toString(),
      title: product['title']?.toString() ?? '',
      imageUrl: product['imageUrl']?.toString() ?? '',
      hasVariants: (product['hasVariants'] ?? false) as bool,
      lowestPrice: (product['lowestPrice'] as num?)?.toDouble(),
      highestPrice: (product['highestPrice'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'title': title,
      'imageUrl': imageUrl,
      'hasVariants': hasVariants,
      'lowestPrice': lowestPrice,
      'highestPrice': highestPrice,
    };
  }

  @override
  List<Object?> get props => [
    productId,
    variantId,
    title,
    imageUrl,
    hasVariants,
    lowestPrice,
    highestPrice,
  ];
}
