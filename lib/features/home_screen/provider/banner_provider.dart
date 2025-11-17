import 'dart:async';
import 'package:creator_shop_app/features/home_screen/services/banner_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:creator_shop_app/features/home_screen/model/banner_model.dart';

class BannerState {
  final List<BannerModel> banners;
  final int currentIndex;
  final bool isLoading;
  final String? error;

  const BannerState({
    required this.banners,
    required this.currentIndex,
    required this.isLoading,
    this.error,
  });

  BannerState copyWith({
    List<BannerModel>? banners,
    int? currentIndex,
    bool? isLoading,
    String? error,
  }) {
    return BannerState(
      banners: banners ?? this.banners,
      currentIndex: currentIndex ?? this.currentIndex,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class BannerNotifier extends StateNotifier<BannerState> {
  final BannerService service;
  final PageController pageController = PageController();

  Timer? _timer;

  BannerNotifier(this.service)
    : super(
        const BannerState(
          banners: [],
          currentIndex: 0,
          isLoading: true,
          error: null,
        ),
      ) {
    loadBanners();
  }

  Future<void> loadBanners() async {
    try {
      state = state.copyWith(isLoading: true, error: null);

      final banners = await service.getBanners(
        page: 1,
        limit: 10,
        sortBy: "position",
        order: "asc",
      );

      if (banners.isEmpty) {
        state = state.copyWith(
          isLoading: false,
          error: "No banners found",
          banners: [],
        );
        return;
      }

      state = state.copyWith(
        banners: banners,
        isLoading: false,
        currentIndex: 0,
      );

      _startAutoSlide();
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  void _startAutoSlide() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 6), (_) {
      if (state.banners.isEmpty) return;

      final nextIndex = (state.currentIndex + 1) % state.banners.length;

      state = state.copyWith(currentIndex: nextIndex);

      pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  void onManualSlide(int index) {
    state = state.copyWith(currentIndex: index);

    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    pageController.dispose();
    super.dispose();
  }
}

final bannerServiceProvider = Provider((ref) => BannerService());

final bannerProvider = StateNotifierProvider<BannerNotifier, BannerState>((
  ref,
) {
  final service = ref.watch(bannerServiceProvider);
  return BannerNotifier(service);
});
