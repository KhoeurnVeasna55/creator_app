import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/product_model/product_model.dart';
import '../services/product_service.dart';

class ProductProvider extends StateNotifier<ProductState> {
  final ProductService service;

  ProductProvider(this.service) : super(ProductState.initial()) {
    loadProducts();
  }

  Future<void> loadProducts({
    int? page,
    String? search,
    String? brand,
    String? category,
    bool? inStock,
  }) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final response = await service.getProducts(
        page: page ?? state.page,
        limit: state.limit,
        search: search,
        brand: brand,
        category: category,
        inStock: inStock,
      );

      state = state.copyWith(
        items: response.items,
        page: response.page,
        limit: response.limit,
        total: response.total,
        pages: response.pages,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> fetchProductById(String id) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final product = await service.getProductById(id);

      final firstVariantId = product.variants.isNotEmpty
          ? product.variants.first.id
          : null;

      state = state.copyWith(
        productDetail: product,
        selectedVariantId: firstVariantId,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void selectVariant(String id) {
    state = state.copyWith(selectedVariantId: id);
  }

  Future<void> loadMoreProducts() async {
    if (state.isLoading) return;
    if (state.page >= state.pages) return;

    final nextPage = state.page + 1;

    try {
      state = state.copyWith(isLoading: true, error: null);

      final response = await service.getProducts(
        page: nextPage,
        limit: state.limit,
      );

      state = state.copyWith(
        items: [...state.items, ...response.items],
        page: response.page,
        total: response.total,
        pages: response.pages,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> refreshProducts() async {
    state = ProductState.initial();
    await loadProducts(page: 1);
  }
}

final productServiceProvider = Provider((ref) => ProductService());

final productProvider = StateNotifierProvider<ProductProvider, ProductState>((
  ref,
) {
  final service = ref.watch(productServiceProvider);
  return ProductProvider(service);
});
