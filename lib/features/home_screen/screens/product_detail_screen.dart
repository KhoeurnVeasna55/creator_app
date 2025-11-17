import 'package:cached_network_image/cached_network_image.dart';
import 'package:creator_shop_app/core/routes/app_routes.dart';
import 'package:creator_shop_app/core/widgets/shimmer_box.dart';
import 'package:creator_shop_app/features/auth_screen/providers/auth_provider.dart';
import 'package:creator_shop_app/features/cart_screen/providers/cart_provider.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/product_detail_model.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/product_model.dart';
import 'package:creator_shop_app/features/home_screen/model/product_model/variant_model.dart';
import 'package:creator_shop_app/features/home_screen/provider/product_provider.dart';
import 'package:creator_shop_app/helper/safe_image.dart';
import 'package:creator_shop_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_iconly/flutter_iconly.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shimmer/shimmer.dart';

class ProductDetailScreen extends ConsumerStatefulWidget {
  const ProductDetailScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<ProductDetailScreen> createState() =>
      _ProductDetailScreenState();
}

class _ProductDetailScreenState extends ConsumerState<ProductDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productProvider.notifier).fetchProductById(widget.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productProvider);

    VariantModel? selectedVariant;
    ProductDetailModel? product;
    final tr = AppLocalizations.of(context)!;

    if (!state.isLoading &&
        state.error == null &&
        state.productDetail != null) {
      product = state.productDetail!;
      selectedVariant = product.variants.firstWhere(
        (v) => v.id == state.selectedVariantId,
        orElse: () => product!.variants.isNotEmpty
            ? product.variants.first
            : VariantModel(
                id: 'default',
                sku: 'N/A',
                price: 0.0,
                stock: 0,
                imageUrl: null,
                attributesResolved: [],
                salePrice: 0.0,
              ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: _buildSliverBody(state, tr),
      bottomNavigationBar: state.isLoading
          ? _buildBottomShimmer()
          : selectedVariant == null
          ? null
          : _buildBottomButton(context, ref, selectedVariant, product!, tr),
    );
  }

  Widget _buildSliverBody(ProductState state, AppLocalizations tr) {
    if (state.isLoading) {
      return CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 400,
            backgroundColor: Colors.white,
            flexibleSpace: Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                margin: const EdgeInsets.only(top: 50),
                color: Colors.grey.shade300,
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // BRAND
                  const ShimmerBox(height: 18, width: 80),

                  const SizedBox(height: 16),

                  // TITLE 1
                  const ShimmerBox(height: 22, width: double.infinity),
                  const SizedBox(height: 8),
                  const ShimmerBox(height: 22, width: 260),

                  const SizedBox(height: 20),

                  // PRICE
                  const ShimmerBox(height: 28, width: 140),
                  const SizedBox(height: 16),

                  // STOCK BOX
                  const ShimmerBox(height: 55, width: 110),

                  const SizedBox(height: 28),

                  const ShimmerBox(height: 20, width: 140),

                  const SizedBox(height: 16),

                  // ATTRIBUTE OPTIONS
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: const [
                      ShimmerBox(height: 40, width: 90),
                      ShimmerBox(height: 40, width: 90),
                      ShimmerBox(height: 40, width: 90),
                    ],
                  ),

                  const SizedBox(height: 32),

                  // VARIANT IMAGES
                  const ShimmerBox(height: 20, width: 140),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 120,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: const [
                        ShimmerBox(height: 120, width: 90),
                        SizedBox(width: 12),
                        ShimmerBox(height: 120, width: 90),
                        SizedBox(width: 12),
                        ShimmerBox(height: 120, width: 90),
                      ],
                    ),
                  ),

                  const SizedBox(height: 32),

                  // DESCRIPTION TITLE
                  const ShimmerBox(height: 20, width: 120),
                  const SizedBox(height: 12),

                  // PARAGRAPH SHIMMER
                  const ShimmerBox(height: 14, width: double.infinity),
                  const SizedBox(height: 6),
                  const ShimmerBox(height: 14, width: double.infinity),
                  const SizedBox(height: 6),
                  const ShimmerBox(height: 14, width: 260),

                  const SizedBox(height: 32),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      );
    }

    if (state.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade400),
            const SizedBox(height: 16),
            Text(
              "Error: ${state.error}",
              style: TextStyle(color: Colors.red.shade700, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    if (state.productDetail == null) {
      return const Center(child: Text("Product not found"));
    }

    final product = state.productDetail!;
    final notifier = ref.read(productProvider.notifier);

    final selectedVariant = product.variants.firstWhere(
      (v) => v.id == state.selectedVariantId,
      orElse: () => product.variants.first,
    );

    final productImage = selectedVariant.imageUrl ?? product.imageUrl;
    final double displayPrice = (selectedVariant.price);

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 400,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: IconButton(
              icon: const Icon(IconlyLight.arrowLeft2, color: Colors.black),
              onPressed: () => goRouter.pop(context),
            ),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(IconlyLight.heart, color: Colors.black),
                onPressed: () {},
              ),
            ),
            Container(
              margin: const EdgeInsets.only(right: 8, top: 8, bottom: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(IconlyLight.bag, color: Colors.black),
                onPressed: () {
                  goRouter.push('/cart');
                },
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Hero(
              tag: 'product-${product.id}',
              child: Container(
                color: Colors.grey.shade100,
                child: CachedNetworkImage(
                  imageUrl: SafeImage.url(productImage),
                  fit: BoxFit.contain,
                  placeholder: (_, __) => Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  errorWidget: (_, __, ___) => Container(
                    color: Colors.grey.shade200,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 80,
                      color: Colors.grey.shade400,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),

        // ================= CONTENT =================
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (product.brand != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        product.brand!.toUpperCase(),
                        style: TextStyle(
                          color: Colors.blue.shade700,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ),

                  const SizedBox(height: 12),

                  // ================= TITLE =================
                  Text(
                    product.title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a1a1a),
                      height: 1.3,
                    ),
                    textAlign: TextAlign.start,
                  ),

                  const SizedBox(height: 16),

                  // ================= PRICE & STOCK =================
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tr.price,
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "\$${displayPrice.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2563eb),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selectedVariant.stock > 0
                              ? Colors.green.shade50
                              : Colors.red.shade50,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selectedVariant.stock > 0
                                ? Colors.green.shade200
                                : Colors.red.shade200,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              selectedVariant.stock > 0
                                  ? tr.instock
                                  : "Out of Stock",
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: selectedVariant.stock > 0
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${selectedVariant.stock} units",
                              style: TextStyle(
                                fontSize: 11,
                                color: selectedVariant.stock > 0
                                    ? Colors.green.shade600
                                    : Colors.red.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 28),

                  // ================= MAIN ATTRIBUTE =================
                  if (product.mainAttribute != null) ...[
                    Text(
                      product.mainAttribute!.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a1a),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: product.mainOptions.map((opt) {
                        bool isSelected = selectedVariant.attributesResolved
                            .any(
                              (attr) =>
                                  attr.values.any((v) => v.id == opt.valueId),
                            );

                        return GestureDetector(
                          onTap: () {
                            final matchedVariant = product.variants.firstWhere(
                              (v) => v.attributesResolved.any(
                                (a) => a.values.any(
                                  (val) => val.id == opt.valueId,
                                ),
                              ),
                              orElse: () => product.variants.first,
                            );
                            notifier.selectVariant(matchedVariant.id);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF2563eb)
                                  : Colors.white,
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2563eb)
                                    : Colors.grey.shade300,
                                width: 2,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: const Color(
                                          0xFF2563eb,
                                        ).withValues(alpha: 0.3),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Text(
                              opt.label,
                              style: TextStyle(
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF1a1a1a),
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 28),
                  ],

                  // ================= VARIANT IMAGES =================
                  Text(
                    tr.availableOptions,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1a1a1a),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: product.variants.length,
                      itemBuilder: (_, index) {
                        final v = product.variants[index];
                        bool isSelected = v.id == selectedVariant.id;

                        return GestureDetector(
                          onTap: () => notifier.selectVariant(v.id),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 12),
                            padding: EdgeInsets.all(isSelected ? 3 : 0),
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF2563eb)
                                    : Colors.transparent,
                                width: 3,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Container(
                                width: 90,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                ),
                                child: Column(
                                  children: [
                                    CachedNetworkImage(
                                      imageUrl: SafeImage.url(v.imageUrl),
                                      width: 90,
                                      height: 80,
                                      fit: BoxFit.contain,

                                      // ---- SHIMMER PLACEHOLDER ----
                                      placeholder: (_, __) => Container(
                                        width: 90,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade300,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: Center(
                                          child: SizedBox(
                                            width: 22,
                                            height: 22,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.grey.shade400,
                                            ),
                                          ),
                                        ),
                                      ),

                                      errorWidget: (_, __, ___) => Container(
                                        width: 90,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade200,
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.image_not_supported_outlined,
                                          size: 28,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),

                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 6,
                                      ),
                                      color: isSelected
                                          ? const Color(0xFF2563eb)
                                          : Colors.white,
                                      child: Text(
                                        v.sku,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black87,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ================= DESCRIPTION =================
                  if (product.description != null) ...[
                    Text(
                      tr.description,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1a1a1a),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      product.description!,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade700,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 28),
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

Widget _buildBottomShimmer() {
  return Container(
    padding: const EdgeInsets.all(16),
    height: 90,
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      boxShadow: [
        BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
      ],
    ),
    child: Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    ),
  );
}

Widget _buildBottomButton(
  BuildContext context,
  WidgetRef ref,
  VariantModel selectedVariant,
  ProductDetailModel product,
  AppLocalizations tr,
) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      boxShadow: [
        BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, -2)),
      ],
    ),
    child: SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: selectedVariant.stock > 0
            ? () async {
                // --- CHECK LOGIN ---
                final auth = ref.watch(authProvider);

                if (!auth.isLoggedIn) {
                  _showLoginDialog(context);
                  return;
                }

                try {
                  // --- ADD TO CART (new API) ---
                  await ref
                      .read(cartProvider.notifier)
                      .addToCart(
                        productId: product.id,
                        variantId: selectedVariant.id,
                        quantity: 1,
                      );

                  // Optional: show success feedback
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(tr.addtoCart),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Failed to add to cart: $e")),
                    );
                  }
                }
              }
            : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563eb),
          disabledBackgroundColor: Colors.grey.shade300,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(IconlyBold.bag2, size: 22),
            SizedBox(width: 12),
            Text(
              "Add to Cart",
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    ),
  );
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
