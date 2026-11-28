
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../utils/app_colors.dart';
import '../utils/app_snackbar.dart';

class HomeProductDetails {
  static double _toPrice(dynamic value) {
    if (value == null) return 0;

    if (value is num) return value.toDouble();

    return double.tryParse(
      value
          .toString()
          .replaceAll(',', '')
          .replaceAll('₹', '')
          .trim(),
    ) ??
        0;
  }

  static String _formatPrice(double price) {
    if (price == price.roundToDouble()) {
      return price.toInt().toString();
    }

    return price.toStringAsFixed(2);
  }

  // PUBLIC METHOD
  static void show({
    required BuildContext context,
    required String productId,
    required Map<String, dynamic> product,
    required Future<void> Function(
        String productId,
        Map<String, dynamic> product,
        ) onAddToCart,
  }) {
    final imageUrl = product['imageUrl']?.toString() ?? '';
    final name = product['name']?.toString() ?? 'Product';

    final description =
        product['description']?.toString() ??
            'No description available.';

    final price = _toPrice(product['price']);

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

    // STOCK AVAILABILITY
    final int stock = _toPrice(product['stock']).toInt();
    final bool isInStock = stock > 0;

    // THEME
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final backgroundColor = theme.scaffoldBackgroundColor;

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

    final creamColor = isDark
        ? const Color(0xFF25221D)
        : AppColors.cream;

    final imageBackground = isDark
        ? const Color(0xFF242424)
        : AppColors.cream;

    final buttonColor =
    isDark ? AppColors.champagneGold : AppColors.black;

    final buttonTextColor =
    isDark ? AppColors.black : AppColors.white;

    final buttonIconColor =
    isDark ? AppColors.black : AppColors.gold;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: backgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // TOP HANDLE
                    Center(
                      child: Container(
                        height: 4,
                        width: 42,
                        decoration: BoxDecoration(
                          color: goldColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),

                    const SizedBox(height: 22),

                    // PRODUCT IMAGE
                    Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Container(
                            width: double.infinity,
                            color: imageBackground,
                            child: imageUrl.isNotEmpty
                                ? CachedNetworkImage(
                              imageUrl: imageUrl,
                              height: 270,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              memCacheWidth: 700,
                              placeholder: (context, url) {
                                return SizedBox(
                                  height: 270,
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: goldColor,
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                              errorWidget: (context, url, error) {
                                return SizedBox(
                                  height: 270,
                                  child: Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      color: goldColor,
                                      size: 42,
                                    ),
                                  ),
                                );
                              },
                            )
                                : SizedBox(
                              height: 270,
                              child: Center(
                                child: Icon(
                                  Icons.shopping_bag_outlined,
                                  color: goldColor,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                        ),

                        // UNAVAILABLE IMAGE OVERLAY
                        if (!isInStock)
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.black.withValues(
                                  alpha: 0.55,
                                ),
                                borderRadius: BorderRadius.circular(17),
                              ),
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 18,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.black,
                                    border: Border.all(
                                      color: goldColor,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(7),
                                  ),
                                  child: const Text(
                                    'PRODUCT UNAVAILABLE',
                                    style: TextStyle(
                                      color: AppColors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // DISCOUNT BADGE
                        if (showDiscount)
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.black,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                '$discount% OFF',
                                style: const TextStyle(
                                  color: AppColors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // STOCK STATUS
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 9,
                      ),
                      decoration: BoxDecoration(
                        color: isInStock
                            ? AppColors.success.withValues(alpha: 0.08)
                            : AppColors.error.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(7),
                        border: Border.all(
                          color: isInStock
                              ? AppColors.success.withValues(alpha: 0.3)
                              : AppColors.error.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isInStock
                                ? Icons.check_circle_outline_rounded
                                : Icons.remove_circle_outline_rounded,
                            size: 15,
                            color: isInStock
                                ? AppColors.success
                                : AppColors.error,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            isInStock
                                ? 'IN STOCK • $stock AVAILABLE'
                                : 'PRODUCT UNAVAILABLE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.8,
                              color: isInStock
                                  ? AppColors.success
                                  : AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 22),

                    // COLLECTION LABEL
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          color: accentColor,
                          size: 14,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'BASIKA EXCLUSIVE COLLECTION',
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    // PRODUCT NAME
                    Text(
                      name,
                      style: TextStyle(
                        fontFamily: 'serif',
                        fontSize: 24,
                        fontWeight: FontWeight.w600,
                        color: textColor,
                        height: 1.3,
                      ),
                    ),

                    const SizedBox(height: 12),

                    // PRODUCT PRICES
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 10,
                      runSpacing: 7,
                      children: [
                        Text(
                          '₹${_formatPrice(price)}',
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: accentColor,
                          ),
                        ),

                        if (showDiscount)
                          Text(
                            '₹${_formatPrice(originalPrice)}',
                            style: TextStyle(
                              fontSize: 14,
                              color: secondaryTextColor,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),

                        if (showDiscount)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: creamColor,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: goldColor,
                              ),
                            ),
                            child: Text(
                              'SAVE $discount%',
                              style: TextStyle(
                                fontSize: 9,
                                color: accentColor,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // DIVIDER
                    Container(
                      height: 1,
                      color: borderColor,
                    ),

                    const SizedBox(height: 18),

                    // DESCRIPTION HEADING
                    Text(
                      'PRODUCT DESCRIPTION',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: accentColor,
                      ),
                    ),

                    const SizedBox(height: 9),

                    // DESCRIPTION
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.7,
                        color: secondaryTextColor,
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ADD TO CART BUTTON
                    SizedBox(
                      width: double.infinity,
                      height: 53,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isInStock
                              ? buttonColor
                              : borderColor,
                          foregroundColor: isInStock
                              ? buttonTextColor
                              : secondaryTextColor,
                          disabledBackgroundColor: borderColor,
                          disabledForegroundColor: secondaryTextColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        // ADD TO CART
                        onPressed: isInStock
                            ? () async {
                          Navigator.pop(sheetContext);

                          try {
                            await onAddToCart(productId, product);

                            if (context.mounted) {
                              AppSnackbar.success(
                                context,
                                'Product added to cart successfully!',
                              );
                            }
                          } catch (e) {
                            debugPrint(
                              'ADD TO CART ERROR: $e',
                            );

                            if (context.mounted) {
                              AppSnackbar.error(
                                context,
                                'Unable to add product to cart. Please try again.',
                              );
                            }
                          }
                        }
                            : null,

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isInStock
                                  ? Icons.shopping_bag_outlined
                                  : Icons.remove_shopping_cart_outlined,
                              size: 19,
                              color: isInStock
                                  ? buttonIconColor
                                  : secondaryTextColor,
                            ),

                            const SizedBox(width: 10),

                            Text(
                              isInStock
                                  ? 'ADD TO CART'
                                  : 'PRODUCT UNAVAILABLE',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    // FOOTER
                    Center(
                      child: Text(
                        'TIMELESS ELEGANCE • BASIKA',
                        style: TextStyle(
                          fontSize: 8,
                          letterSpacing: 1.8,
                          color: secondaryTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
