import 'package:creator_shop_app/features/cart_screen/models/cart_model.dart';
import 'package:equatable/equatable.dart';

class CartState extends Equatable {
  final List<CartItemModel> items;
  final bool isLoading;
  final String? errorMessage;

  const CartState({
    this.items = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  double get totalPrice =>
      items.fold(0, (sum, item) => sum + item.price * item.quantity);

  int get totalQuantity => items.fold(0, (sum, item) => sum + item.quantity);

  // -----------------------------------------------------------------
  // COPY WITH
  // -----------------------------------------------------------------
  CartState copyWith({
    List<CartItemModel>? items,
    bool? isLoading,
    String? errorMessage,
  }) {
    return CartState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }

  // -----------------------------------------------------------------
  // EQUATABLE
  // -----------------------------------------------------------------
  @override
  List<Object?> get props => [items, isLoading, errorMessage];
}