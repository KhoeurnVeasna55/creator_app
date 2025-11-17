import 'dart:convert';
import 'package:creator_shop_app/features/cart_screen/models/cart_state.dart';
import 'package:creator_shop_app/features/cart_screen/services/cart_services.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:creator_shop_app/features/cart_screen/models/cart_model.dart';

class CartNotifier extends StateNotifier<CartState> {
  final CartServices _services;

  CartNotifier(this._services) : super(CartState()) {
    loadCart();
  }

  // ------------ LOAD CART ------------
  Future<void> loadCart() async {
    try {
      state = state.copyWith(isLoading: true);

      final items = await _services.fetchCart();

      await _saveLocal(items);

      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      final local = StorageService.getString("cart_items");
      if (local != null) {
        final decoded = jsonDecode(local) as List;
        final localItems = decoded
            .map((e) => CartItemModel.fromJson(e))
            .toList();
        state = state.copyWith(items: localItems);
      }

      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ------------ SAVE LOCAL ------------
  Future<void> _saveLocal(List<CartItemModel> items) async {
    final jsonString = jsonEncode(items.map((e) => e.toJson()).toList());
    await StorageService.setString("cart_items", jsonString);
  }

  // ------------ ADD TO CART ------------
  Future<void> addToCart({
    required String productId,
    String? variantId,
    int quantity = 1,
  }) async {
    try {
      state = state.copyWith(isLoading: true);
      final items = await _services.addItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );

      await _saveLocal(items);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }

  // ------------ UPDATE QTY ------------
  Future<void> updateQty({
    required String productId,
    String? variantId,
    required int quantity,
  }) async {
    try {
      state = state.copyWith(isLoading: true);

      final items = await _services.updateItem(
        productId: productId,
        variantId: variantId,
        quantity: quantity,
      );

      await _saveLocal(items);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }

  // ------------ REMOVE ITEM ------------
  Future<void> removeItem({
    required String productId,
    String? variantId,
  }) async {
    try {
      state = state.copyWith(isLoading: true);

      final items = await _services.removeItem(
        productId: productId,
        variantId: variantId,
      );

      await _saveLocal(items);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }

  Future<void> clearCart() async {
    try {
      state = state.copyWith(isLoading: true);

      await _services.clearCart();
      await _saveLocal([]);

      state = state.copyWith(items: [], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: "$e");
    }
  }
}

extension _CartItemModelJson on CartItemModel {
}

final cartServiceProvider = Provider<CartServices>((ref) {
  return CartServices();
});

final cartProvider = StateNotifierProvider<CartNotifier, CartState>((ref) {
  final service = ref.watch(cartServiceProvider);
  return CartNotifier(service);
});
