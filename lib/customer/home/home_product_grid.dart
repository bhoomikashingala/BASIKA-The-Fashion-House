
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class HomeProductGrid extends StatelessWidget {
  final List<QueryDocumentSnapshot<Map<String, dynamic>>> products;

  final CollectionReference<Map<String, dynamic>> wishlistRef;

  final Future<void> Function(String productId, bool isFavorite)
  onToggleWishlist;

  final Future<void> Function(
      String productId,
      Map<String, dynamic> product,
      ) onAddToCart;

  final void Function(
      String productId,
      Map<String, dynamic> product,
      ) onProductTap;

  const HomeProductGrid({
    super.key,
    required this.products,
    required this.wishlistRef,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.onProductTap,
  });

  // THEME COLORS
  bool _isDark(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark;
  }

  // TOGGLE WISHLIST WITH CUSTOM SNACKBAR
  Future<void> _handleWishlist(
      BuildContext context,
      String productId,
      bool isFavorite,
      ) async {
    try {
      await onToggleWishlist(productId, isFavorite);

      if (!context.mounted) return;

      AppSnackbar.success(
        context,
        isFavorite
            ? 'Product removed from wishlist.'
            : 'Product added to wishlist.',
      );
    } catch (e) {
      debugPrint('WISHLIST ERROR: $e');

      if (!context.mounted) return;

      AppSnackbar.error(
        context,
        'Unable to update wishlist. Please try again.',
      );
    }
  }

  // ADD TO CART WITH CUSTOM SNACKBAR
  Future<void> _handleAddToCart(
      BuildContext context,
      String productId,
      Map<String, dynamic> product,
      ) async {
    try {
      await onAddToCart(productId, product);

      if (!context.mounted) return;

      AppSnackbar.success(
        context,
        'Product added to cart successfully!',
      );
    } catch (e) {
      debugPrint('ADD TO CART ERROR: $e');

      if (!context.mounted) return;

      AppSnackbar.error(
        context,
        'Unable to add product to cart. Please try again.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: wishlistRef.snapshots(),
      builder: (context, wishlistSnapshot) {
        final wishlistIds = wishlistSnapshot.data?.docs
            .map((doc) => doc.id)
            .toSet() ??
            <String>{};

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // PRODUCT GRID
            MasonryGridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 13,
              mainAxisSpacing: 17,
              itemCount: products.length,
              itemBuilder: (context, index) {
                final productDoc = products[index];

                // GET ACTUAL FIRESTORE CATEGORY FOLDER ID
                final categoryId =
                    productDoc.reference.parent.parent?.id ?? '';

                // ADD CATEGORY ID TO PRODUCT DATA
                final product = {
                  ...productDoc.data(),
                  'categoryId': categoryId,
                };

                return _buildProductCard(
                  context,
                  productDoc.id,
                  product,
                  wishlistIds.contains(productDoc.id),
                );
              },
            ),

            const SizedBox(height: 30),

            // BASIKA PREMIUM BANNER BELOW GRID
            _buildCollectionBanner(context),
          ],
        );
      },
    );
  }

  // PREMIUM COLLECTION BANNER
  Widget _buildCollectionBanner(BuildContext context) {
    final isDark = _isDark(context);

    final bannerColor = isDark
        ? const Color(0xFF211F1B)
        : AppColors.cream;

    final textColor =
    isDark ? Colors.white : AppColors.black;

    final secondaryTextColor =
    isDark ? Colors.white70 : AppColors.textSecondary;

    final goldColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final borderColor =
    isDark ? Colors.white12 : AppColors.lightGold;

    final iconBackground = isDark
        ? const Color(0xFF302B23)
        : AppColors.white;

    return Container(
      margin: const EdgeInsets.only(top: 28, bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: bannerColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: borderColor,
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: iconBackground,
              shape: BoxShape.circle,
              border: Border.all(
                color: borderColor,
              ),
            ),
            child: Icon(
              Icons.auto_awesome_rounded,
              color: goldColor,
              size: 25,
            ),
          ),

          const SizedBox(width: 16),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'THE ART OF ELEGANCE',
                  style: TextStyle(
                    color: goldColor,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 2,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Style That Speaks.',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'serif',
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'Thoughtfully curated. Beautifully yours.',
                  style: TextStyle(
                    color: secondaryTextColor,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Container(
                      width: 22,
                      height: 1,
                      color: goldColor,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      'DISCOVER BASIKA',
                      style: TextStyle(
                        color: goldColor,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Icon(
            Icons.arrow_forward_ios_rounded,
            color: goldColor,
            size: 15,
          ),
        ],
      ),
    );
  }

  // PRODUCT CARD
  Widget _buildProductCard(
      BuildContext context,
      String productId,
      Map<String, dynamic> product,
      bool isFavorite,
      ) {
    final isDark = _isDark(context);

    final imageUrl = product['imageUrl']?.toString() ?? '';
    final name = product['name']?.toString() ?? 'Product';
    final price = _toPrice(product['price']);

    // ORIGINAL PRICE / MRP
    final originalPrice = _toPrice(
      product['originalPrice'] ??
          product['mrp'] ??
          product['oldPrice'] ??
          product['compareAtPrice'],
    );

    final showDiscount = originalPrice > price && price > 0;

    final discount = showDiscount
        ? (((originalPrice - price) / originalPrice) * 100).round()
        : 0;

    final category = product['categoryName']?.toString() ??
        product['category']?.toString() ??
        '';

    // STOCK AVAILABILITY
    final stock = _toPrice(product['stock']).toInt();
    final bool isAvailable = stock > 0;

    // THEME COLORS
    final cardColor =
    isDark ? const Color(0xFF1E1E1E) : AppColors.white;

    final imageBackground = isDark
        ? const Color(0xFF292929)
        : AppColors.cream;

    final textColor =
    isDark ? Colors.white : AppColors.black;

    final secondaryTextColor =
    isDark ? Colors.white70 : AppColors.textSecondary;

    final borderColor =
    isDark ? Colors.white12 : AppColors.border;

    final goldColor =
    isDark ? AppColors.champagneGold : AppColors.gold;

    final accentColor =
    isDark ? AppColors.champagneGold : AppColors.darkGold;

    final wishlistBackground =
    isDark ? const Color(0xFF33302B) : AppColors.white;

    final wishlistIconColor =
    isFavorite ? AppColors.error : textColor;

    final cartBackground = isAvailable
        ? goldColor
        : (isDark ? const Color(0xFF393939) : AppColors.border);

    final cartIconColor =
    isAvailable ? AppColors.black : secondaryTextColor;

    return GestureDetector(
      onTap: () => onProductTap(productId, product),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            children: [
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: borderColor,
                    width: 0.7,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: imageUrl.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: imageUrl,
                    width: double.infinity,
                    height: 210,
                    fit: BoxFit.cover,
                    memCacheWidth: 500,
                    fadeInDuration:
                    const Duration(milliseconds: 150),
                    placeholder: (context, url) {
                      return Container(
                        height: 210,
                        color: imageBackground,
                        child: Center(
                          child: SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: goldColor,
                            ),
                          ),
                        ),
                      );
                    },
                    errorWidget: (context, url, error) {
                      return SizedBox(
                        height: 210,
                        child: Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 40,
                            color: goldColor,
                          ),
                        ),
                      );
                    },
                  )
                      : SizedBox(
                    height: 210,
                    child: Center(
                      child: Icon(
                        Icons.shopping_bag_outlined,
                        size: 45,
                        color: goldColor,
                      ),
                    ),
                  ),
                ),
              ),

              // UNAVAILABLE IMAGE OVERLAY
              if (!isAvailable)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.black.withValues(alpha: 0.55),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.black,
                          border: Border.all(
                            color: goldColor,
                            width: 1,
                          ),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'PRODUCT UNAVAILABLE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // DISCOUNT BADGE
              if (showDiscount)
                Positioned(
                  top: 9,
                  left: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.black,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      '$discount% OFF',
                      style: const TextStyle(
                        color: AppColors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),

              // WISHLIST BUTTON
              Positioned(
                top: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 17,
                  backgroundColor: wishlistBackground.withValues(
                    alpha: 0.96,
                  ),
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 18,
                    onPressed: () {
                      _handleWishlist(
                        context,
                        productId,
                        isFavorite,
                      );
                    },
                    icon: Icon(
                      isFavorite
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: wishlistIconColor,
                    ),
                  ),
                ),
              ),

              // ADD TO CART BUTTON
              Positioned(
                bottom: 8,
                right: 8,
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: cartBackground,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    iconSize: 19,
                    onPressed: isAvailable
                        ? () {
                      _handleAddToCart(
                        context,
                        productId,
                        product,
                      );
                    }
                        : null,
                    icon: Icon(
                      isAvailable
                          ? Icons.shopping_bag_outlined
                          : Icons.remove_shopping_cart_outlined,
                      color: cartIconColor,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 9),

          // STOCK STATUS
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isAvailable
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.error.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isAvailable
                      ? Icons.check_circle_outline_rounded
                      : Icons.remove_circle_outline_rounded,
                  size: 12,
                  color: isAvailable
                      ? AppColors.success
                      : AppColors.error,
                ),

                const SizedBox(width: 5),

                Flexible(
                  child: Text(
                    isAvailable
                        ? 'IN STOCK • $stock AVAILABLE'
                        : 'PRODUCT UNAVAILABLE',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                      color: isAvailable
                          ? AppColors.success
                          : AppColors.error,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 9),

          // CATEGORY
          if (category.isNotEmpty)
            Text(
              category.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 1.5,
                color: accentColor,
                fontWeight: FontWeight.w700,
              ),
            ),

          const SizedBox(height: 4),

          // PRODUCT NAME
          Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 7),

          // ORIGINAL PRICE + SELLING PRICE
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 7,
            runSpacing: 4,
            children: [
              if (showDiscount)
                Text(
                  '₹${_formatPrice(originalPrice)}',
                  style: TextStyle(
                    fontSize: 11,
                    color: secondaryTextColor,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: secondaryTextColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),

              Text(
                '₹${_formatPrice(price)}',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // CONVERT FIRESTORE VALUES SAFELY
  double _toPrice(dynamic value) {
    if (value == null) return 0;

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(
      value
          .toString()
          .replaceAll(',', '')
          .replaceAll('₹', '')
          .trim(),
    ) ??
        0;
  }

  // FORMAT PRICE
  String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toInt().toString();
    }

    return price.toStringAsFixed(2);
  }
}
