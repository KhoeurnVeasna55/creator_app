import 'package:creator_shop_app/features/wish_list_screen/models/wish_list_models.dart';
import 'package:equatable/equatable.dart';

class WishlistState extends Equatable {
  final List<WishlistItemModel> items;
  final bool isLoading;
  final String? error;

  const WishlistState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  bool get isEmpty => !isLoading && items.isEmpty;
  bool contains(String productId, {String? variantId}) {
    return items.any((w) {
      final sameProduct = w.productId == productId;
      final sameVariant =
          variantId == null || w.variantId == null || w.variantId == variantId;
      return sameProduct && sameVariant;
    });
  }

  WishlistState copyWith({
    List<WishlistItemModel>? items,
    bool? isLoading,
    String? error,
  }) {
    return WishlistState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  @override
  List<Object?> get props => [items, isLoading, error];
}
