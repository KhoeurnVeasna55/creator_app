import 'package:cached_network_image/cached_network_image.dart';
import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/features/auth_screen/providers/auth_provider.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/product_model.dart';
import 'package:creator_shop_app/features/wish_list_screen/providers/wishlist_provider.dart';
import 'package:creator_shop_app/helper/safe_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductCard extends ConsumerWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final size = MediaQuery.of(context).size;
    final isSmall = size.width < 380;
    final wishlistState = ref.watch(wishlistProvider);
    final isInWishlist = wishlistState.contains(product.id);
    return GestureDetector(
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                offset: const Offset(0, 4),
                blurRadius: 12,
                spreadRadius: -2,
                color: Colors.black.withValues(alpha: 0.08),
              ),
            ],
          ),
          child: IntrinsicHeight(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
                      child: CachedNetworkImage(
                        imageUrl: SafeImage.url(product.imageUrl),
                        height: 130,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (_, __) => Container(
                          color: Colors.grey.shade100,
                          child: Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.grey.shade400,
                            ),
                          ),
                        ),
                        errorWidget: (_, __, ___) => Container(
                          color: Colors.grey.shade100,
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            color: Colors.grey.shade400,
                            size: isSmall ? 35 : 40,
                          ),
                        ),
                      ),
                    ),

                    // ================= STOCK BADGE =================
                    // Positioned(
                    //   top: 10,
                    //   right: 10,
                    //   child: Container(
                    //     padding: const EdgeInsets.symmetric(
                    //       horizontal: 10,
                    //       vertical: 5,
                    //     ),
                    //     decoration: BoxDecoration(
                    //       color: product.totalStock > 0
                    //           ? Colors.green.withValues(alpha: 0.95)
                    //           : Colors.red.withValues(alpha: 0.95),
                    //       borderRadius: BorderRadius.circular(20),
                    //       boxShadow: [
                    //         BoxShadow(
                    //           color: Colors.black.withValues(alpha: 0.15),
                    //           blurRadius: 4,
                    //           offset: const Offset(0, 2),
                    //         ),
                    //       ],
                    //     ),
                    //     child: Text(
                    //       product.totalStock > 0 ? "In Stock" : "Out",
                    //       style: const TextStyle(
                    //         fontSize: 10,
                    //         fontWeight: FontWeight.w600,
                    //         color: Colors.white,
                    //       ),
                    //     ),
                    //   ),
                    // ),

                    // ================= FAVORITE BUTTON =================
                    Positioned(
                      top: 10,
                      right: 10,
                      child: Consumer(
                        builder: (context, ref, _) {
                          return GestureDetector(
                            onTap: () async {
                              if (!ref.read(authProvider).isLoggedIn) {
                                _showLoginDialog(context);
                                return;
                              }

                              if (isInWishlist) {
                                await ref
                                    .read(wishlistProvider.notifier)
                                    .removeFromWishlist(productId: product.id);
                              } else {
                                await ref
                                    .read(wishlistProvider.notifier)
                                    .addToWishlist(productId: product.id);
                              }
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.all(6),
                              height: 34,
                              width: 34,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.95),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                isInWishlist
                                    ? Icons.favorite_rounded
                                    : Icons.favorite_border_rounded,
                                size: 18,
                                color: isInWishlist
                                    ? Colors.red
                                    : Colors.grey.shade700,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                // ================= CONTENT SECTION =================
                Container(
                  padding: EdgeInsets.all(isSmall ? 10 : 12),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ================= BRAND =================
                      if (product.brand != null && product.brand!.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            product.brand!.toUpperCase(),
                            style: TextStyle(
                              color: Colors.blue.shade700,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),

                      // ================= TITLE =================
                      Text(
                        product.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: isSmall ? 12 : 13,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                          color: const Color(0xFF1a1a1a),
                        ),
                      ),

                      SizedBox(height: isSmall ? 8 : 12),

                      // ================= PRICE & CART BUTTON =================
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              product.priceText,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: isSmall ? 15 : 16,
                                fontWeight: FontWeight.bold,
                                color: const Color(0xFF2563eb),
                              ),
                            ),
                          ),

                          const SizedBox(width: 8),

                          // ================= ADD TO CART BUTTON =================
                          GestureDetector(
                            onTap: () {},
                            child: Container(
                              height: isSmall ? 30 : 32,
                              width: isSmall ? 30 : 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563eb),
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF2563eb,
                                    ).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Icon(
                                IconlyLight.buy,
                                size: isSmall ? 14 : 16,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

void _showLoginDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (_) {
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Login Required"),
        content: const Text("You must login before adding items to your cart."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              goRouter.push('/sign-in');
            },
            child: const Text("Login"),
          ),
        ],
      );
    },
  );
}
