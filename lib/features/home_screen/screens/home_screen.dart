import 'dart:developer';

import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/features/home_screen/provider/product_provider.dart';
import 'package:creator_shop_app/features/home_screen/widget/banner_sideder_widget.dart';
import 'package:creator_shop_app/features/home_screen/widget/category_widget.dart';
import 'package:creator_shop_app/features/home_screen/widget/product_card_widget.dart';
import 'package:creator_shop_app/features/home_screen/widget/product_shimmer.dart';
import 'package:creator_shop_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final tr = AppLocalizations.of(context)!;

    final productState = ref.watch(productProvider);
    final notifier = ref.read(productProvider.notifier);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        toolbarHeight: 70,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        surfaceTintColor: Colors.transparent,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  IconlyBold.location,
                  size: 14,
                  color: Colors.grey.shade600,
                ),
                const SizedBox(width: 4),
                textWidget(
                  tr.deliveryAddress,
                  Colors.grey.shade600,
                  12,
                  FontWeight.w500,
                ),
              ],
            ),
            const SizedBox(height: 4),
            textWidget(
              "Phnom Penh, Cambodia",
              const Color(0xFF1a1a1a),
              15,
              FontWeight.w600,
            ),
          ],
        ),
        actions: [
          iconBtn(IconlyLight.notification, () {}, badge: 5),
          iconBtn(IconlyLight.buy, () {
            goRouter.push('/cart');
          }, badge: 3),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => notifier.refreshProducts(),
        color: const Color(0xFF2563eb),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: modernSearchBar(tr),
              ),

              const SizedBox(height: 20),

              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: BannerSidederWidget(),
              ),

              const SizedBox(height: 24),

              const Padding(
                padding: EdgeInsets.only(top: 16, left: 16, bottom: 16),
                child: CategoryWidget(),
              ),

              const SizedBox(height: 28),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      tr.popularProducts,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a1a),
                      ),
                    ),
                    TextButton(
                      onPressed: () {},
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF2563eb),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Row(
                        children: [
                          Text(
                            tr.seeAll,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              if (productState.isLoading && productState.items.isEmpty)
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  itemCount: 6,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.73,
                  ),
                  itemBuilder: (context, index) {
                    return const ProductShimmer();
                  },
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: productState.items.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.68,
                  ),
                  itemBuilder: (context, index) {
                    final product = productState.items[index];

                    return ProductCard(
                      product: product,
                      onTap: () {
                        log("Tapped: ${product.title}");
                        goRouter.push('/product-details/${product.id}');
                      },
                    );
                  },
                ),

              if (productState.isLoading && productState.items.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: ProductShimmer(),
                ),

              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}

Widget textWidget(
  String text, [
  Color? color,
  double? size,
  FontWeight? weight,
]) {
  return Text(
    text,
    style: TextStyle(
      fontSize: size ?? 12,
      color: color ?? Colors.black,
      fontWeight: weight ?? FontWeight.normal,
    ),
  );
}

Widget iconBtn(IconData iconPath, VoidCallback onTap, {int? badge}) {
  return Stack(
    clipBehavior: Clip.none,
    children: [
      Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
        ),
        child: IconButton(
          onPressed: onTap,
          icon: Icon(iconPath, size: 22),
          color: const Color(0xFF1a1a1a),
        ),
      ),
      if (badge != null && badge > 0)
        Positioned(
          right: 6,
          top: 6,
          child: Container(
            padding: const EdgeInsets.all(4),
            constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
            decoration: BoxDecoration(
              color: const Color(0xFFef4444),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Text(
              badge > 9 ? '9+' : badge.toString(),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
    ],
  );
}

Widget modernSearchBar(AppLocalizations tr) {
  return Container(
    height: 54,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: Colors.grey.shade200),
      boxShadow: [
        BoxShadow(
          offset: const Offset(0, 2),
          blurRadius: 8,
          color: Colors.black.withValues(alpha: 0.04),
        ),
      ],
    ),
    child: Row(
      children: [
        Icon(IconlyLight.search, color: Colors.grey.shade400, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            decoration: InputDecoration(
              hintText: tr.searchPlaceholder,
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 15,
                fontWeight: FontWeight.w400,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: const Color(0xFF2563eb),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(IconlyLight.filter, color: Colors.white, size: 20),
        ),
      ],
    ),
  );
}
