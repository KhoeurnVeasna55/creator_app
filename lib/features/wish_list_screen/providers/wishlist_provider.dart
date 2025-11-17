import 'dart:convert';
import 'package:creator_shop_app/features/wish_list_screen/models/wish_list_models.dart';
import 'package:creator_shop_app/features/wish_list_screen/models/withlist_state.dart';
import 'package:creator_shop_app/features/wish_list_screen/services/wishlist_services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:creator_shop_app/services/local_storage.dart/storage_service.dart';



class WishlistNotifier extends StateNotifier<WishlistState> {
  final WishlistServices _services;

  WishlistNotifier(this._services) : super(const WishlistState()) {
    loadWishlist();
  }

  Future<void> loadWishlist() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final items = await _services.fetchWishlist();
      await _saveLocal(items);

      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      // try local fallback
      final local = StorageService.getString("wishlist_items");
      if (local != null) {
        final decoded = jsonDecode(local) as List;
        final localItems = decoded
            .map((e) => WishlistItemModel.fromJson(e as Map<String, dynamic>))
            .toList();
        state = state.copyWith(items: localItems);
      }

      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> _saveLocal(List<WishlistItemModel> items) async {
    final jsonStr = jsonEncode(items.map((e) => e.toJson()).toList());
    await StorageService.setString("wishlist_items", jsonStr);
  }

  // Check if product is in wishlist (variant-aware)
  bool isInWishlist(String productId, {String? variantId}) {
    return state.items.any(
      (i) =>
          i.productId == productId &&
          (variantId == null || i.variantId == variantId),
    );
  }

  Future<void> addToWishlist({
    required String productId,
    String? variantId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final items = await _services.addItem(
        productId: productId,
        variantId: variantId,
      );

      await _saveLocal(items);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> removeFromWishlist({
    required String productId,
    String? variantId,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final items = await _services.removeItem(
        productId: productId,
        variantId: variantId,
      );

      await _saveLocal(items);
      state = state.copyWith(items: items, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> clearWishlist() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      await _services.clearWishlist();
      await _saveLocal(const []);
      state = state.copyWith(items: [], isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  /// Toggle behavior for UI: if exists → remove, else → add
  Future<void> toggleWishlist({
    required String productId,
    String? variantId,
  }) async {
    if (isInWishlist(productId, variantId: variantId)) {
      await removeFromWishlist(productId: productId, variantId: variantId);
    } else {
      await addToWishlist(productId: productId, variantId: variantId);
    }
  }
}

final wishlistServicesProvider = Provider<WishlistServices>((ref) {
  return WishlistServices();
});

final wishlistProvider = StateNotifierProvider<WishlistNotifier, WishlistState>(
  (ref) {
    final services = ref.watch(wishlistServicesProvider);
    return WishlistNotifier(services);
  },
);
