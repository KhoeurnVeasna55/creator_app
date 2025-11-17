import 'package:cached_network_image/cached_network_image.dart';
import 'package:creator_shop_app/features/home_screen/provider/banner_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

class BannerSidederWidget extends ConsumerStatefulWidget {
  const BannerSidederWidget({super.key});

  @override
  ConsumerState<BannerSidederWidget> createState() => _BannerSliderState();
}

class _BannerSliderState extends ConsumerState<BannerSidederWidget> {
  @override
  Widget build(BuildContext context) {
    final bannerState = ref.watch(bannerProvider);
    final notifier = ref.read(bannerProvider.notifier);

    final banners = bannerState.banners;
    final currentIndex = bannerState.currentIndex;

    if (bannerState.isLoading) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.23,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey.shade300,
          ),
        ),
      );
    }

    if (bannerState.error != null) {
      return SizedBox(
        height: 180,
        child: Center(child: Text(bannerState.error!)),
      );
    }

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.23,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          PageView.builder(
            controller: notifier.pageController,
            onPageChanged: notifier.onManualSlide,
            itemCount: banners.length,
            itemBuilder: (context, index) {
              final banner = banners[index];

              return ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8),
                  bottomLeft: Radius.circular(8),
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl: banner.imageUrl ?? "",
                      fit: BoxFit.cover,
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      alignment: Alignment.bottomLeft,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.55),
                            Colors.transparent,
                          ],
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                        ),
                      ),
                      child: Text(
                        banner.title ?? '',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          /// DOTS
          Positioned(
            bottom: 8,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(banners.length, (index) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: currentIndex == index ? 12 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: currentIndex == index
                        ? Colors.amber.shade600
                        : Colors.white.withValues(alpha: 0.6),
                    borderRadius: BorderRadius.circular(8),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
