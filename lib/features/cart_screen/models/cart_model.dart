import 'package:equatable/equatable.dart';

class CartItemModel extends Equatable {
  final String productId;
  final String? variantId;
  final String title;
  final String imageUrl;
  final double price;
  final int quantity;
  final int totalStock;
  final String? variantSku; // NEW: show e.g. "Body only"

  const CartItemModel({
    required this.productId,
    this.variantId,
    required this.title,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.totalStock,
    this.variantSku,
  });
  double get lineTotal => price * quantity;

  // -----------------------------------------------------------------
  // COPY WITH
  // -----------------------------------------------------------------
  CartItemModel copyWith({
    String? productId,
    String? variantId,
    String? title,
    String? imageUrl,
    double? price,
    int? quantity,
    int? totalStock,
    String? variantSku,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      variantId: variantId ?? this.variantId,
      title: title ?? this.title,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      totalStock: totalStock ?? this.totalStock,
      variantSku: variantSku ?? this.variantSku,
    );
  }

  // -----------------------------------------------------------------
  // FROM JSON (API response)
  // -----------------------------------------------------------------
  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct = json['product'] ?? {};
    final product = Map<String, dynamic>.from(rawProduct as Map);

    // Prefer backend unitPrice; fallback to product salePrice/price
    final num rawPrice =
        (json['unitPrice'] ?? product['salePrice'] ?? product['price'] ?? 0)
            as num;

    return CartItemModel(
      productId: product['_id']?.toString() ?? '',
      variantId: json['variantId']?.toString(),
      title: product['title']?.toString() ?? '',
      imageUrl: product['imageUrl']?.toString() ?? '',
      price: rawPrice.toDouble(),
      quantity: (json['quantity'] ?? 1) as int,
      totalStock: (product['totalStock'] ?? 0) as int,
      variantSku: json['variantSku']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'variantId': variantId,
      'title': title,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'totalStock': totalStock,
      'variantSku': variantSku,
    };
  }

  @override
  String toString() {
    return 'CartItem(productId: $productId, variantId: $variantId, '
        'title: $title, price: $price, qty: $quantity, '
        'variantSku: $variantSku, stock: $totalStock)';
  }

  @override
  List<Object?> get props => [
    productId,
    variantId,
    title,
    imageUrl,
    price,
    quantity,
    totalStock,
    variantSku,
  ];
}
