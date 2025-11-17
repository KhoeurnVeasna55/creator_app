import 'dart:async';
import 'package:creator_shop_app/features/home_screen/services/category_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:creator_shop_app/features/home_screen/model/category_model.dart';

class CategoryProvider extends StateNotifier<CategoryState> {
  final CategoryService service;

  CategoryProvider(this.service) : super(CategoryState.initial()) {
    loadCategories(page: 1);
  }

  Future<void> loadCategories({int? page}) async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final response = await service.getAllCategories(
        page: page ?? state.page,
        limit: state.limit,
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
}

final categoryServiceProvider = Provider((ref) => CategoryService());
final categoryProvider = StateNotifierProvider<CategoryProvider, CategoryState>(
  (ref) {
    final service = ref.watch(categoryServiceProvider);
    return CategoryProvider(service);
  },
);
